#include "tasks.h"

#include <algorithm>
#include <chrono>
#include <cstdio>
#include <cstring>
#include <new>

#if defined(_WIN32)
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#endif

namespace gmcompress
{

namespace
{

using Clock = std::chrono::steady_clock;
double since(Clock::time_point t) { return std::chrono::duration<double, std::milli>(Clock::now() - t).count(); }

constexpr std::size_t kPiece = 256 * 1024; // bytes of one step
constexpr std::size_t kOneStep = 1024 * 1024; // up to this size unpacking is one step

float part(double a, double b) { return b > 0 ? static_cast<float>(std::min(a / b, 1.0)) : 1.0f; }

// ---------------------------------------------------------------------------------------------------------------------
// Files, with names in UTF-8
// ---------------------------------------------------------------------------------------------------------------------

#if defined(__EMSCRIPTEN__)
// none
#elif defined(_WIN32)
std::wstring wide(const std::string& s)
{
    const int n = MultiByteToWideChar(CP_UTF8, 0, s.data(), static_cast<int>(s.size()), nullptr, 0);
    std::wstring w(static_cast<std::size_t>(std::max(n, 0)), L'\0');
    if (n > 0)
        MultiByteToWideChar(CP_UTF8, 0, s.data(), static_cast<int>(s.size()), &w[0], n);
    return w;
}
std::FILE* openFile(const std::string& name, bool write) { return _wfopen(wide(name).c_str(), write ? L"wb" : L"rb"); }
bool moveFile(const std::string& a, const std::string& b) { return MoveFileExW(wide(a).c_str(), wide(b).c_str(), MOVEFILE_REPLACE_EXISTING) != 0; }
void removeFile(const std::string& a) { DeleteFileW(wide(a).c_str()); }
std::int64_t sizeOf(std::FILE* f)
{
    if (_fseeki64(f, 0, SEEK_END) != 0)
        return -1;
    const std::int64_t n = _ftelli64(f);
    return _fseeki64(f, 0, SEEK_SET) == 0 ? n : -1;
}
#else
std::FILE* openFile(const std::string& name, bool write) { return std::fopen(name.c_str(), write ? "wb" : "rb"); }
bool moveFile(const std::string& a, const std::string& b) { return std::rename(a.c_str(), b.c_str()) == 0; }
void removeFile(const std::string& a) { std::remove(a.c_str()); }
std::int64_t sizeOf(std::FILE* f)
{
    if (fseeko(f, 0, SEEK_END) != 0)
        return -1;
    const std::int64_t n = static_cast<std::int64_t>(ftello(f));
    return fseeko(f, 0, SEEK_SET) == 0 ? n : -1;
}
#endif

std::atomic<std::uint64_t> gId{0};

// ---------------------------------------------------------------------------------------------------------------------
// Work in memory
// ---------------------------------------------------------------------------------------------------------------------

class PackWork : public Work
{
public:
    explicit PackWork(Spec& s) : s_(s) {}
    bool step(Result& r, float& progress) override
    {
        const Out& in = s_.input;
        if (!begun_)
        {
            begun_ = true;
            if (!p_.begin(s_.pack, static_cast<std::int64_t>(in.size), r.fail))
                return true;
        }
        const std::size_t n = std::min(kPiece, in.size - at_);
        if (!p_.write(in.p + at_, n, r.data, r.fail))
            return true;
        at_ += n;
        progress = part(static_cast<double>(at_), static_cast<double>(in.size));
        if (at_ < in.size)
            return false;
        if (p_.finish(r.data, r.fail))
            r.data.trim();
        r.bytesIn = static_cast<double>(in.size);
        r.bytesOut = static_cast<double>(r.data.size);
        return true;
    }

private:
    Spec& s_;
    Packer p_;
    std::size_t at_ = 0;
    bool begun_ = false;
};

class UnpackWork : public Work
{
public:
    explicit UnpackWork(Spec& s) : s_(s) {}
    bool step(Result& r, float& progress) override
    {
        const Out& in = s_.input;
        Out& out = r.data;
        if (!begun_)
        {
            begun_ = true;
            FrameInfo info;
            if (!inspect(in.p, in.size, info, r.fail))
                return true;
            r.bytesIn = static_cast<double>(in.size);
            if (info.known && info.unpacked <= kOneStep)
            {
                Codec c;
                c.unpack(in.p, in.size, s_.unpack, out, r.fail);
                r.bytesOut = static_cast<double>(out.size);
                return true;
            }
            u_.begin(s_.unpack);
            // The size may be a lie: believe it only as far as the data could fill it
            if (info.known && info.unpacked <= s_.unpack.limit)
                out.reserve(static_cast<std::size_t>(std::min<std::uint64_t>(info.unpacked, std::max<std::uint64_t>(16u << 20, std::uint64_t(in.size) * 64))) + 64); // 64: room to see the end
        }
        for (std::size_t done = 0; done < kOneStep;)
        {
            if (out.room() == 0 && !out.reserve(out.size + std::max<std::size_t>(kPiece, out.size / 2)) && !out.reserve(out.size + kPiece))
            {
                r.fail.set(OutOfMemory, "not enough memory");
                return true;
            }
            std::size_t used, made;
            if (!u_.run(in.p + at_, in.size - at_, used, out.p + out.size, std::min(out.room(), kPiece), made, r.fail))
                return true;
            at_ += used;
            out.size += made;
            done += made;
            if (used == 0 && made == 0)
            {
                if (u_.ended(r.fail))
                    out.trim();
                r.bytesOut = static_cast<double>(out.size);
                return true;
            }
            done += used;
        }
        progress = part(static_cast<double>(at_), static_cast<double>(in.size));
        return false;
    }

private:
    Spec& s_;
    Unpacker u_;
    std::size_t at_ = 0;
    bool begun_ = false;
};

class TrainWork : public Work
{
public:
    explicit TrainWork(Spec& s) : s_(s) {}
    bool step(Result& r, float&) override
    {
        if (train(s_.input.p, s_.sizes.data(), s_.sizes.size(), s_.capacity, s_.pack.level, r.data, r.fail))
            r.data.trim();
        r.bytesIn = static_cast<double>(s_.input.size);
        r.bytesOut = static_cast<double>(r.data.size);
        return true;
    }

private:
    Spec& s_;
};

// ---------------------------------------------------------------------------------------------------------------------
// Work on files. The result is written beside its place and moved there when it is complete
// ---------------------------------------------------------------------------------------------------------------------

#if !defined(__EMSCRIPTEN__)
class FileWork : public Work
{
public:
    explicit FileWork(Spec& s) : s_(s) {}
    ~FileWork() override
    {
        if (in_)
            std::fclose(in_);
        if (out_)
        {
            std::fclose(out_);
            removeFile(part_);
        }
    }
    bool step(Result& r, float& progress) override
    {
        if (!in_ && !begin(r))
            return true;
        const std::size_t n = std::fread(piece_.p, 1, kPiece, in_);
        if (n < kPiece && std::ferror(in_))
            return stop(r, "can't read " + s_.from);
        read_ += static_cast<double>(n);
        const bool last = n < kPiece;
        result_.size = 0;
        if (s_.kind == Kind::FilePack)
        {
            if (!p_.write(piece_.p, n, result_, r.fail) || (last && !p_.finish(result_, r.fail)))
            {
                if (r.fail.code == InvalidArgument)
                    r.fail.set(FileFailed, "another program changed the file meanwhile: " + s_.from);
                return true;
            }
            if (!save(r))
                return true;
        }
        else
        {
            for (std::size_t at = 0;;)
            {
                std::size_t used, made;
                if (!u_.run(piece_.p + at, n - at, used, result_.p, result_.capacity, made, r.fail))
                    return true;
                at += used;
                result_.size = made;
                if (!save(r))
                    return true;
                if (used == 0 && made == 0)
                    break;
            }
            if (last && !u_.ended(r.fail))
                return true;
        }
        progress = part(read_, total_);
        if (!last)
            return false;
        const bool closed = std::fclose(out_) == 0;
        out_ = nullptr;
        std::fclose(in_);
        in_ = nullptr;
        if (!closed || !moveFile(part_, s_.to))
        {
            removeFile(part_);
            return stop(r, "can't write " + s_.to);
        }
        r.bytesIn = read_;
        r.bytesOut = written_;
        return true;
    }

private:
    static bool stop(Result& r, const std::string& message)
    {
        r.fail.set(FileFailed, message);
        return true;
    }
    bool begin(Result& r)
    {
        in_ = openFile(s_.from, false);
        if (!in_)
            return r.fail.set(FileNotFound, "can't open " + s_.from);
        const std::int64_t size = sizeOf(in_);
        if (size < 0)
            return r.fail.set(FileFailed, "can't read " + s_.from);
        total_ = static_cast<double>(size);
        if (!piece_.reserve(kPiece) || !result_.reserve(kPiece))
            return r.fail.set(OutOfMemory, "not enough memory");
        if (s_.kind == Kind::FileUnpack)
            u_.begin(s_.unpack);
        else if (!p_.begin(s_.pack, size, r.fail))
            return false;
        part_ = s_.to + "." + std::to_string(newId()) + ".part";
        out_ = openFile(part_, true);
        return out_ || r.fail.set(FileFailed, "can't write " + s_.to + " (is there such a folder?)");
    }
    bool save(Result& r)
    {
        if (result_.size && std::fwrite(result_.p, 1, result_.size, out_) != result_.size)
            return r.fail.set(FileFailed, "can't write " + s_.to + " (is the disk full?)");
        written_ += static_cast<double>(result_.size);
        return true;
    }
    Spec& s_;
    Packer p_;
    Unpacker u_;
    Out piece_, result_;
    std::FILE *in_ = nullptr, *out_ = nullptr;
    std::string part_;
    double read_ = 0, written_ = 0, total_ = 0;
};
#endif

// Files are compared by name
std::string fileKey(std::string path)
{
#if defined(_WIN32)
    for (char& c : path)
        c = c == '/' ? '\\' : c >= 'A' && c <= 'Z' ? static_cast<char>(c + 32) : c;
#endif
    return path;
}
bool onFiles(const Spec& s) { return s.kind == Kind::FilePack || s.kind == Kind::FileUnpack; }

} // namespace

std::uint64_t newId() { return ++gId; }
int processors() { return std::max(1, static_cast<int>(std::thread::hardware_concurrency())); }

std::unique_ptr<Work> makeWork(Spec& s)
{
    switch (s.kind)
    {
    case Kind::Pack: return std::unique_ptr<Work>(new (std::nothrow) PackWork(s));
    case Kind::Unpack: return std::unique_ptr<Work>(new (std::nothrow) UnpackWork(s));
    case Kind::Train: return std::unique_ptr<Work>(new (std::nothrow) TrainWork(s));
#if defined(__EMSCRIPTEN__)
    default: return nullptr;
#else
    default: return std::unique_ptr<Work>(new (std::nothrow) FileWork(s));
#endif
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// Tasks
// ---------------------------------------------------------------------------------------------------------------------

Tasks& tasks()
{
    static Tasks t;
    return t;
}

Tasks::~Tasks()
{
#if defined(_WIN32)
    // The process is ending and Windows has stopped the threads already: waiting for them would hang
    for (auto& t : threads_)
        if (t.joinable())
            t.detach();
#else
    shutdown(0);
#endif
}

TaskPtr Tasks::submit(Spec&& s, FinishFn f)
{
    TaskPtr t(new (std::nothrow) Task());
    if (!t)
        return nullptr;
    t->id = newId();
    t->spec = std::move(s);
    t->onFinish = std::move(f);
    if (onFiles(t->spec))
    {
        const std::string from = fileKey(t->spec.from), to = fileKey(t->spec.to);
        const auto look = [&](const TaskPtr& a) {
            if (!a || !onFiles(a->spec) || a->ended())
                return;
            const std::string itsFrom = fileKey(a->spec.from), itsTo = fileKey(a->spec.to);
            if (itsTo == from || itsTo == to || itsFrom == to)
                t->after.push_back(a);
        };
        for (auto& a : all_)
            look(a.second);
        for (auto& a : leaving_)
            look(a.lock());
    }
    all_[t->id] = t;
    {
        std::lock_guard<std::mutex> l(lock_);
        queue_.push_back(t);
    }
    if (remote_ && slots_ > 0)
        feedRemote();
    else if (wanted_ != 0)
    {
        startThreads();
        work_.notify_one();
    }
    return t;
}

TaskPtr Tasks::find(std::uint64_t id)
{
    const auto it = all_.find(id);
    return it == all_.end() ? nullptr : it->second;
}

bool Tasks::willWrite(const std::string& file)
{
    const std::string key = fileKey(file);
    const auto same = [&](const TaskPtr& a) { return a && onFiles(a->spec) && !a->ended() && fileKey(a->spec.to) == key; };
    for (auto& a : all_)
        if (same(a.second))
            return true;
    for (auto& a : leaving_)
        if (same(a.lock()))
            return true;
    return false;
}

int Tasks::running() const
{
    int n = 0;
    for (auto& a : all_)
        n += a.second->state() == Status::Running;
    return n;
}

void Tasks::cancel(const TaskPtr& t)
{
    if (t->ended())
        return;
    t->cancel = true;
    if (t->remote)
    {
        remote_->cancel(*t);
        busy_--;
        t->remote = false;
        end(*t, Status::Cancelled);
        feedRemote();
        return;
    }
    bool mine = false;
    {
        std::lock_guard<std::mutex> l(lock_);
        const auto it = std::find(queue_.begin(), queue_.end(), t);
        if (it != queue_.end())
        {
            queue_.erase(it);
            mine = true;
        }
    }
    if (current_ == t)
    {
        current_ = nullptr;
        mine = true;
    }
    if (mine)
        end(*t, Status::Cancelled);
    work_.notify_all(); // tasks on the same file may start now
}

void Tasks::destroy(const TaskPtr& t)
{
    t->onFinish = nullptr;
    cancel(t);
    all_.erase(t->id);
    leaving_.erase(std::remove_if(leaving_.begin(), leaving_.end(), [](const std::weak_ptr<Task>& w) { return w.expired(); }), leaving_.end());
    if (onFiles(t->spec) && !t->ended())
        leaving_.push_back(t);
}

// Frees what isn't needed any more and says so to everyone. Not with lock_ held
void Tasks::end(Task& t, Status s)
{
    t.work.reset(); // closes and removes files
    t.spec.input.reset();
    t.spec.pack.dictionary = t.spec.unpack.dictionary = nullptr;
    if (s == Status::Cancelled)
        t.result.fail.set(Cancelled, "cancelled");
    if (s != Status::Done)
        t.result.data.reset();
    else
        t.progress = 1;
    {
        std::lock_guard<std::mutex> l(lock_);
        t.status.store(static_cast<int>(s), std::memory_order_release);
        ended_++;
    }
    done_.notify_all();
}

// The first task that may start
TaskPtr Tasks::next(bool forRemote)
{
    for (auto it = queue_.begin(); it != queue_.end(); ++it)
    {
        if (forRemote && onFiles((*it)->spec))
            continue;
        const auto& a = (*it)->after;
        if (std::any_of(a.begin(), a.end(), [](const std::weak_ptr<Task>& w) {
                const TaskPtr t = w.lock();
                return t && !t->ended();
            }))
            continue;
        TaskPtr t = *it;
        queue_.erase(it);
        t->status.store(static_cast<int>(Status::Running), std::memory_order_release);
        return t;
    }
    return nullptr;
}

// Works until the task ends, or for ms milliseconds
void Tasks::run(Task& t, bool slices, double ms)
{
    const auto start = Clock::now();
    if (!t.work && !(t.work = makeWork(t.spec)))
    {
        t.result.fail.set(OutOfMemory, "not enough memory");
        end(t, Status::Failed);
        return;
    }
    while (!t.cancel)
    {
        float p = t.progress;
        if (t.work->step(t.result, p))
        {
            end(t, t.result.fail.code == Ok ? Status::Done : Status::Failed);
            return;
        }
        t.progress = p;
        if (slices && since(start) >= ms)
            return;
    }
    end(t, Status::Cancelled);
}

void Tasks::loop()
{
    std::unique_lock<std::mutex> l(lock_);
    for (;;)
    {
        TaskPtr t;
        work_.wait(l, [&] { return stop_ || (t = next(false)) != nullptr; });
        if (!t)
            return;
        l.unlock();
        run(*t, false, 0);
        t = nullptr;
        work_.notify_all(); // tasks on the same file may start now
        l.lock();
    }
}

bool Tasks::slice(double ms)
{
    const auto start = Clock::now();
    bool any = false;
    do
    {
        if (!current_)
        {
            std::lock_guard<std::mutex> l(lock_);
            current_ = next(false);
        }
        if (!current_)
            return any;
        any = true;
        const TaskPtr t = current_;
        run(*t, true, ms - since(start));
        if (t->ended())
            current_ = nullptr;
    } while (since(start) < ms);
    return any;
}

bool Tasks::wait(const TaskPtr& t, double ms)
{
    const auto start = Clock::now();
    while (!t->ended())
    {
        const double left = ms < 0 ? 1000 : ms - since(start);
        if (left <= 0)
            return false;
        if (remote_ && slots_ > 0 && t->remote)
            return false; // a browser only delivers the answer when the game's frame is over
        if (threads_.empty())
        {
            if (!slice(std::min(left, 50.0)))
                return false;
            continue;
        }
        std::unique_lock<std::mutex> l(lock_);
        done_.wait_for(l, std::chrono::duration<double, std::milli>(std::min(left, 1000.0)), [&] { return t->ended(); });
    }
    return true;
}

void Tasks::frame(double budgetMs)
{
    if (threads_.empty() && (!remote_ || slots_ == 0))
        slice(budgetMs);
    if (ended_.load() == 0)
        return;
    ended_ = 0;
    std::vector<TaskPtr> done;
    for (auto& a : all_)
        if (a.second->onFinish && a.second->ended())
            done.push_back(a.second);
    std::sort(done.begin(), done.end(), [](const TaskPtr& a, const TaskPtr& b) { return a->id < b->id; });
    for (auto& t : done)
    {
        if (!t->onFinish) // a callback before this one destroyed it
            continue;
        const FinishFn f = std::move(t->onFinish);
        t->onFinish = nullptr;
        f(t->id, t->state(), t->result.fail.message);
    }
}

void Tasks::startThreads()
{
    if (!threads_.empty())
        return;
#if !defined(__EMSCRIPTEN__)
    const int n = wanted_ > 0 ? wanted_ : std::max(1, std::min(4, processors() - 1));
    stop_ = false;
    for (int i = 0; i < n; i++)
        threads_.emplace_back([this] { loop(); });
#endif
}

void Tasks::stopThreads()
{
    {
        std::lock_guard<std::mutex> l(lock_);
        stop_ = true;
    }
    work_.notify_all();
    for (auto& t : threads_)
        t.join();
    threads_.clear();
    stop_ = false;
}

// The tasks that are being worked on finish first
void Tasks::setThreads(int count)
{
    stopThreads();
    wanted_ = count < 0 ? -1 : std::min(count, 64);
    if (wanted_ == 0)
        return;
    while (current_) // begun in slices: to its end
        slice(50);
    bool any;
    {
        std::lock_guard<std::mutex> l(lock_);
        any = !queue_.empty();
    }
    if (any)
        startThreads();
}

int Tasks::threads() const { return wanted_ >= 0 ? wanted_ : std::max(1, std::min(4, processors() - 1)); }

void Tasks::shutdown(double ms)
{
    const auto start = Clock::now();
    std::vector<TaskPtr> files;
    for (auto& a : std::unordered_map<std::uint64_t, TaskPtr>(all_))
    {
        a.second->onFinish = nullptr;
        if (onFiles(a.second->spec) && !a.second->ended() && ms > 0)
            files.push_back(a.second);
        else
            cancel(a.second);
    }
    std::sort(files.begin(), files.end(), [](const TaskPtr& a, const TaskPtr& b) { return a->id < b->id; });
    for (auto& t : files)
        if (!wait(t, std::max(0.0, ms - since(start))))
            cancel(t);
    if (!threads_.empty())
        stopThreads();
    current_ = nullptr;
    all_.clear();
}

// ---------------------------------------------------------------------------------------------------------------------
// Somewhere else
// ---------------------------------------------------------------------------------------------------------------------

void Tasks::setRemote(Remote* r, int slots)
{
    remote_ = r;
    slots_ = slots;
    feedRemote();
}

void Tasks::feedRemote()
{
    while (remote_ && busy_ < slots_)
    {
        TaskPtr t;
        {
            std::lock_guard<std::mutex> l(lock_);
            t = next(true);
        }
        if (!t)
            return;
        busy_++;
        t->remote = true;
        remote_->start(*t);
    }
}

void Tasks::remoteProgress(std::uint64_t id, float p)
{
    if (const TaskPtr t = find(id))
        t->progress = p;
}

void Tasks::remoteDone(std::uint64_t id, Result&& r)
{
    const TaskPtr t = find(id);
    if (!t || !t->remote)
        return;
    t->remote = false;
    busy_--;
    t->result = std::move(r);
    end(*t, t->result.fail.code == Ok ? Status::Done : Status::Failed);
    feedRemote();
}

void Tasks::remoteBroke(std::uint64_t id)
{
    const TaskPtr t = find(id);
    if (!t || !t->remote)
        return;
    t->remote = false;
    busy_--;
    while (!t->ended())
        run(*t, false, 0);
    feedRemote();
}

} // namespace gmcompress

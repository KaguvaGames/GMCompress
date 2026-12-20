// GMCompress extension: the GML functions (declarations generated from spec.gmidl in code_gen/native). The work is in src/core.
#include "GMCompress_native.h"

#include "core/GMExtUtils.h"
#include "tasks.h"
#include "web.h"

#if defined(__APPLE__)
#include <TargetConditionals.h>
#include <mach-o/dyld.h>
#include <unistd.h>
#endif

#include <algorithm>
#include <cstring>
#include <map>

using namespace gmcompress;
using gm::wire::GMBuffer;
using gm::wire::GMFunction;

#define GMCOMPRESS_VERSION "1.0.0"

namespace
{

using Callback = std::optional<GMFunction>;

constexpr double kDefaultLevel = -1000;
constexpr double kExact = 9007199254740992.0; // whole numbers up to here are exact in GML

// Only the game's thread calls these functions
int gErrorCode = Ok;
std::string gError;
double gBudget = 4;
std::uint64_t gLimit = 256u << 20;
Codec gCodec;
Out gHeld;

struct Stream
{
    bool packs = false, ended = false;
    Packer packer;
    Unpacker unpacker;
    Out in, out; // unpacking: in = what isn't unpacked yet. out = ready to be read
    std::size_t inAt = 0, outAt = 0;
    double totalIn = 0, totalOut = 0;
    Fail fail; // a stream that failed stays failed
};

std::map<std::uint64_t, DictionaryPtr> gDictionaries;
std::map<std::uint64_t, std::unique_ptr<Stream>> gStreams;

int bad(int code, std::string message)
{
    gErrorCode = code;
    gError = std::move(message);
    return code;
}
int bad(const Fail& f) { return bad(f.code, f.message); }
int good(int value = Ok)
{
    gErrorCode = Ok;
    gError.clear();
    return value;
}
double good(double value)
{
    good();
    return value;
}

// ---------------------------------------------------------------------------------------------------------------------
// Arguments
// ---------------------------------------------------------------------------------------------------------------------

std::uint64_t idOf(double v) { return v >= 1 && v < kExact ? static_cast<std::uint64_t>(v) : 0; }
int whole(double v) { return v >= -2147483647.0 && v <= 2147483647.0 ? static_cast<int>(v) : -2147483647; }

TaskPtr taskOf(double v)
{
    TaskPtr t = tasks().find(idOf(v));
    if (!t)
        bad(InvalidHandle, "no such task: it is forgotten after its callback, or after compress_task_result");
    return t;
}
Stream* streamOf(double v)
{
    const auto it = gStreams.find(idOf(v));
    if (it != gStreams.end())
        return it->second.get();
    bad(InvalidHandle, "no such stream");
    return nullptr;
}
bool dictionaryOf(double v, DictionaryPtr& d)
{
    if (v == 0)
        return true;
    const auto it = gDictionaries.find(idOf(v));
    if (it == gDictionaries.end())
    {
        bad(InvalidHandle, "no such dictionary");
        return false;
    }
    d = it->second;
    return true;
}

// Bytes of a buffer. size < 0 = to its end
struct Range
{
    std::uint8_t* p = nullptr;
    std::size_t n = 0;
};
bool rangeOf(const GMBuffer& b, double offset, double size, Range& r, const char* what = "buffer")
{
    const auto total = static_cast<double>(b.length());
    if (!(offset >= 0) || offset > total || size != size)
    {
        bad(InvalidArgument, std::string("the offset is outside the ") + what);
        return false;
    }
    const double n = size < 0 ? total - offset : size;
    if (n > total - offset)
    {
        bad(BufferTooSmall, std::string("the ") + what + " ends before offset + size: it has " + std::to_string(static_cast<std::uint64_t>(b.length())) + " bytes");
        return false;
    }
    r.p = reinterpret_cast<std::uint8_t*>(const_cast<std::byte*>(reinterpret_cast<const std::byte*>(b.data()))) + static_cast<std::size_t>(offset);
    r.n = static_cast<std::size_t>(n);
    return true;
}
bool apart(const Range& a, const Range& b)
{
    if (a.p >= b.p + b.n || b.p >= a.p + a.n)
        return true;
    bad(InvalidArgument, "source and destination must not be the same part of the same buffer");
    return false;
}

bool packOptions(double format, double level, double dictionary, bool checksum, PackOptions& o)
{
    Fail f;
    o.format = whole(format);
    o.level = level == kDefaultLevel ? levelDefault(o.format) : whole(level);
    o.checksum = checksum;
    if (!levelOk(o.format, o.level, f))
    {
        bad(f);
        return false;
    }
    return dictionaryOf(dictionary, o.dictionary);
}
bool unpackOptions(double limit, double dictionary, UnpackOptions& o)
{
    if (limit != limit)
    {
        bad(InvalidArgument, "the largest size must be a number");
        return false;
    }
    o.limit = limit < 0 ? gLimit : limit < kExact ? static_cast<std::uint64_t>(limit) : static_cast<std::uint64_t>(kExact);
    return dictionaryOf(dictionary, o.dictionary);
}
bool formatOk(int format)
{
    if (format == Zstd || format == Lz4)
        return true;
    bad(InvalidArgument, "the format must be CompressFormat.Zstd or CompressFormat.Lz4");
    return false;
}

bool samplesOf(const GMBuffer& b, const std::vector<double>& sizes, double most, Range& r, std::vector<std::size_t>& out)
{
    double total = 0;
    for (const double s : sizes)
    {
        if (!(s >= 0) || s > 4294967295.0)
        {
            bad(InvalidArgument, "a sample's size must be a number of bytes");
            return false;
        }
        total += s;
        out.push_back(static_cast<std::size_t>(s));
    }
    if (!(most >= 256 && most <= 16777216))
    {
        bad(InvalidArgument, "the largest size of a dictionary must be 256 bytes to 16 MB");
        return false;
    }
    return rangeOf(b, 0, total, r);
}

double keepDictionary(const DictionaryPtr& d)
{
    const std::uint64_t id = newId();
    gDictionaries[id] = d;
    return good(static_cast<double>(id));
}

// ---------------------------------------------------------------------------------------------------------------------
// Files: GameMaker's names to full paths
// ---------------------------------------------------------------------------------------------------------------------

std::string gSaveArea; // only used where the runner has no file lookup for extensions (Android, iOS)

#if defined(__APPLE__) && TARGET_OS_IPHONE
// An included file in the app: GameMaker puts them in "games", with lower-case names. Empty if it is not there
std::string includedFile(const std::string& name)
{
    char exe[4096];
    std::uint32_t size = sizeof(exe);
    if (_NSGetExecutablePath(exe, &size) != 0)
        return {};
    std::string path = exe;
    path.resize(path.rfind('/') + 1);
    path += "games/";
    for (const char c : name)
        path += c >= 'A' && c <= 'Z' ? static_cast<char>(c + 32) : c;
    return access(path.c_str(), R_OK) == 0 ? path : std::string();
}
#endif

#if !defined(__EMSCRIPTEN__) // a browser has no files
bool inSaveArea(const std::string& name) { return !gSaveArea.empty() && !gm::files::HasFileLookup() && !name.empty() && name[0] != '/'; }

std::string readable(std::string_view name)
{
    const std::string s(name);
    if (inSaveArea(s))
    {
#if defined(__APPLE__) && TARGET_OS_IPHONE
        if (access((gSaveArea + s).c_str(), F_OK) != 0) // the save area first, as GameMaker does
        {
            const std::string included = includedFile(s);
            if (!included.empty())
                return included;
        }
#endif
        return gSaveArea + s;
    }
    std::string path = gm::files::ResolveReadPath(s.c_str());
#if defined(__linux__) && !defined(__ANDROID__)
    if (path.empty()) // included files have small letters there
    {
        std::string small = s;
        std::transform(small.begin(), small.end(), small.begin(), [](unsigned char c) { return static_cast<char>(c >= 'A' && c <= 'Z' ? c + 32 : c); });
        path = gm::files::ResolveReadPath(small.c_str());
    }
#endif
    return path.empty() ? s : path; // a full path
}

std::string writable(const std::string& name)
{
    std::string path = inSaveArea(name) ? gSaveArea + name : gm::files::ResolveWritePath(name.c_str());
    return path.empty() ? name : path;
}
#endif

// ---------------------------------------------------------------------------------------------------------------------
// Tasks
// ---------------------------------------------------------------------------------------------------------------------

double submit(Spec&& s, const Callback& cb)
{
    webStart();
    FinishFn f;
    if (cb)
        f = [c = *cb](std::uint64_t id, Status st, const std::string& message) { c.call(static_cast<double>(id), static_cast<double>(static_cast<int>(st)), message); };
    const TaskPtr t = tasks().submit(std::move(s), std::move(f));
    return t ? good(static_cast<double>(t->id)) : bad(OutOfMemory, "not enough memory");
}
bool takeInput(const Range& r, Spec& s)
{
    webReading(r.p, r.n);
    if (s.input.append(r.p, r.n))
        return true;
    bad(OutOfMemory, "not enough memory");
    return false;
}

// ---------------------------------------------------------------------------------------------------------------------
// Streams
// ---------------------------------------------------------------------------------------------------------------------

double failed(Stream& s)
{
    s.in.reset();
    s.out.reset();
    s.inAt = s.outAt = 0;
    return bad(s.fail);
}
double newStream(std::unique_ptr<Stream> s)
{
    const std::uint64_t id = newId();
    gStreams[id] = std::move(s);
    return good(static_cast<double>(id));
}

// Unpacks up to `room` bytes; false = s.fail says why not
bool unpackSome(Stream& s, std::uint8_t* to, std::size_t room, std::size_t& made)
{
    made = 0;
    while (made < room)
    {
        std::size_t used, n;
        if (!s.unpacker.run(s.in.p + s.inAt, s.in.size - s.inAt, used, to + made, room - made, n, s.fail))
            return false;
        s.inAt += used;
        made += n;
        if (used == 0 && n == 0)
            break;
    }
    if (s.inAt == s.in.size)
        s.inAt = s.in.size = 0;
    return made > 0 || !s.ended || s.in.size > 0 || s.unpacker.ended(s.fail);
}

constexpr std::size_t kReady = 256 * 1024;

} // namespace

// =====================================================================================================================
// General
// =====================================================================================================================

std::string compress_get_version() { return "GMCompress " GMCOMPRESS_VERSION; }
std::string compress_library_version(std::int32_t format) { return formatOk(format) ? (good(), libraryVersion(format)) : std::string(); }
bool compress_is_ready() { return true; }
std::int32_t compress_last_error_code() { return gErrorCode; }
std::string compress_last_error() { return gError; }

std::int32_t compress_set_limit(double bytes)
{
    if (!(bytes >= 1) || bytes > kExact)
        return bad(InvalidArgument, "the limit must be at least 1 byte");
    gLimit = static_cast<std::uint64_t>(bytes);
    return good();
}
double compress_get_limit() { return static_cast<double>(gLimit); }
std::int32_t compress_level_min(std::int32_t) { return kLevelMin; }
std::int32_t compress_level_max(std::int32_t format) { return formatOk(format) ? good(levelMax(format)) : 0; }
std::int32_t compress_level_default(std::int32_t format) { return formatOk(format) ? good(levelDefault(format)) : 0; }

double compress_bound(std::int32_t format, double size)
{
    if (!formatOk(format))
        return gErrorCode;
    const std::size_t n = size >= 0 && size < static_cast<double>(~std::size_t{0} / 2) ? bound(format, static_cast<std::size_t>(size)) : 0;
    return n ? good(static_cast<double>(n)) : bad(InvalidArgument, "that is no size that can be packed at once");
}

std::optional<gm_structs::CompressState> compress_get_state()
{
    gm_structs::CompressState s;
    s.threads = webThreads(tasks().threads());
    s.web_workers = webWorkers();
    s.tasks = tasks().count();
    s.streams = static_cast<double>(gStreams.size());
    s.dictionaries = static_cast<double>(gDictionaries.size());
    good();
    return s;
}

std::int32_t compress_set_threads(std::int32_t count)
{
    good();
#if defined(__EMSCRIPTEN__)
    return webSetWorkers(count);
#else
    tasks().setThreads(count);
    return tasks().threads();
#endif
}

std::int32_t compress_set_frame_budget(double ms)
{
    if (!(ms > 0) || ms > 1000)
        return bad(InvalidArgument, "the frame budget must be above 0 and at most 1000 milliseconds");
    gBudget = ms;
    return good();
}

void compress_shutdown()
{
    tasks().shutdown(10000);
    gStreams.clear();
    gDictionaries.clear();
    gHeld.reset();
    good();
}

std::int32_t __compress_frame()
{
    webStart();
    tasks().frame(gBudget);
    return Ok;
}

std::int32_t __compress_set_save_area(std::string_view path)
{
    gSaveArea = path;
    if (!gSaveArea.empty() && gSaveArea.back() != '/')
        gSaveArea += '/';
    return Ok;
}

// =====================================================================================================================
// At once
// =====================================================================================================================

double __compress_hold_packed(GMBuffer buffer, double offset, double size, double format, double level, double dictionary, bool checksum)
{
    Range r;
    PackOptions o;
    Fail f;
    if (!rangeOf(buffer, offset, size, r) || !packOptions(format, level, dictionary, checksum, o))
        return gErrorCode;
    webReading(r.p, r.n);
    gHeld.size = 0;
    if (!gCodec.pack(r.p, r.n, o, gHeld, f))
    {
        gHeld.reset();
        return bad(f);
    }
    return good(static_cast<double>(gHeld.size));
}

double __compress_hold_unpacked(GMBuffer buffer, double offset, double size, double limit, double dictionary)
{
    Range r;
    UnpackOptions o;
    Fail f;
    if (!rangeOf(buffer, offset, size, r) || !unpackOptions(limit, dictionary, o))
        return gErrorCode;
    webReading(r.p, r.n);
    gHeld.size = 0;
    if (!gCodec.unpack(r.p, r.n, o, gHeld, f))
    {
        gHeld.reset();
        return bad(f);
    }
    return good(static_cast<double>(gHeld.size));
}

double __compress_hold_dictionary(double dictionary)
{
    DictionaryPtr d;
    if (!dictionaryOf(dictionary, d))
        return gErrorCode;
    if (!d)
        return bad(InvalidHandle, "no such dictionary");
    gHeld.size = 0;
    if (!gHeld.append(d->data.p, d->data.size))
        return bad(OutOfMemory, "not enough memory");
    return good(static_cast<double>(gHeld.size));
}

double __compress_hold_task(double task)
{
    const TaskPtr t = taskOf(task);
    if (!t)
        return gErrorCode;
    if (!t->ended())
        return bad(NotFinished, "the task has not finished");
    if (t->state() != Status::Done)
        return bad(t->result.fail);
    gHeld.reset();
    gHeld.swap(t->result.data);
    return good(static_cast<double>(gHeld.size));
}

std::int32_t __compress_held_read(GMBuffer destination)
{
    if (static_cast<std::size_t>(destination.length()) < gHeld.size)
        return bad(BufferTooSmall, "the buffer is too small");
    auto* to = const_cast<std::byte*>(reinterpret_cast<const std::byte*>(destination.data()));
    if (gHeld.size)
        std::memcpy(to, gHeld.p, gHeld.size);
    webWritten(to, gHeld.size);
    gHeld.size = 0;
    if (gHeld.capacity > (4u << 20)) // a little is kept for the next call: new memory is slow
        gHeld.reset();
    return good();
}

double __compress_into(GMBuffer buffer, double offset, double size, GMBuffer destination, double destination_offset, double format, double level, double dictionary, bool checksum)
{
    Range r, to;
    PackOptions o;
    Fail f;
    if (!rangeOf(buffer, offset, size, r) || !rangeOf(destination, destination_offset, -1, to, "destination") || !apart(r, to) || !packOptions(format, level, dictionary, checksum, o))
        return gErrorCode;
    webReading(r.p, r.n);
    Out out(to.p, to.n);
    if (!gCodec.pack(r.p, r.n, o, out, f))
        return bad(f);
    webWritten(to.p, out.size);
    return good(static_cast<double>(out.size));
}

double __compress_unpack_into(GMBuffer buffer, double offset, double size, GMBuffer destination, double destination_offset, double dictionary)
{
    Range r, to;
    UnpackOptions o;
    Fail f;
    if (!rangeOf(buffer, offset, size, r) || !rangeOf(destination, destination_offset, -1, to, "destination") || !apart(r, to) || !unpackOptions(kExact, dictionary, o))
        return gErrorCode;
    webReading(r.p, r.n);
    Out out(to.p, to.n);
    const bool ok = gCodec.unpack(r.p, r.n, o, out, f);
    webWritten(to.p, out.size);
    return ok ? good(static_cast<double>(out.size)) : bad(f);
}

double __compress_packet_pack(GMBuffer buffer, double offset, double size, GMBuffer destination, double destination_offset, double format, double level, double dictionary)
{
    Range r, to;
    PackOptions o;
    Fail f;
    if (!rangeOf(buffer, offset, size, r) || !rangeOf(destination, destination_offset, -1, to, "destination") || !apart(r, to) || !packOptions(format, level, dictionary, false, o))
        return gErrorCode;
    webReading(r.p, r.n);
    Out out(to.p, to.n);
    if (!gCodec.packPacket(r.p, r.n, o, out, f))
        return bad(f);
    webWritten(to.p, out.size);
    return good(static_cast<double>(out.size));
}

double __compress_packet_unpack(GMBuffer buffer, double offset, double size, GMBuffer destination, double destination_offset, double dictionary)
{
    Range r, to;
    UnpackOptions o;
    Fail f;
    if (!rangeOf(buffer, offset, size, r) || !rangeOf(destination, destination_offset, -1, to, "destination") || !apart(r, to) || !unpackOptions(kExact, dictionary, o))
        return gErrorCode;
    webReading(r.p, r.n);
    Out out(to.p, to.n);
    if (!gCodec.unpackPacket(r.p, r.n, o, out, f))
        return bad(f);
    webWritten(to.p, out.size);
    return good(static_cast<double>(out.size));
}

std::optional<gm_structs::CompressInfo> __compress_inspect(GMBuffer buffer, double offset, double size)
{
    Range r;
    Fail f;
    FrameInfo i;
    if (!rangeOf(buffer, offset, size, r))
        return std::nullopt;
    webReading(r.p, r.n);
    if (!inspect(r.p, r.n, i, f))
    {
        bad(f);
        return std::nullopt;
    }
    gm_structs::CompressInfo o;
    o.format = i.format;
    o.unpacked_size = i.known ? static_cast<double>(i.unpacked) : -1;
    o.packed_size = static_cast<double>(i.packed);
    o.checksum = i.checksum;
    o.dictionary_id = i.dictionary;
    o.frames = i.frames;
    good();
    return o;
}

std::string __compress_checksum(GMBuffer buffer, double offset, double size, double kind)
{
    Range r;
    if (!rangeOf(buffer, offset, size, r))
        return {};
    if (kind != 0 && kind != 1)
    {
        bad(InvalidArgument, "the kind must be CompressChecksum.XXH32 or CompressChecksum.XXH64");
        return {};
    }
    webReading(r.p, r.n);
    std::uint64_t v = kind == 0 ? xxh32(r.p, r.n) : xxh64(r.p, r.n);
    std::string text(kind == 0 ? 8 : 16, '0');
    for (std::size_t i = text.size(); i-- > 0; v >>= 4)
        text[i] = "0123456789abcdef"[v & 15];
    good();
    return text;
}

// =====================================================================================================================
// Dictionaries
// =====================================================================================================================

double __compress_dictionary_load(GMBuffer buffer, double offset, double size)
{
    Range r;
    Fail f;
    if (!rangeOf(buffer, offset, size, r))
        return gErrorCode;
    webReading(r.p, r.n);
    const DictionaryPtr d = Dictionary::create(r.p, r.n, f);
    return d ? keepDictionary(d) : bad(f);
}

double __compress_dictionary_train(GMBuffer buffer, const std::vector<double>& sizes, double max_size, double level)
{
    Range r;
    Fail f;
    PackOptions o;
    Out raw;
    std::vector<std::size_t> each;
    if (!samplesOf(buffer, sizes, max_size, r, each) || !packOptions(Zstd, level, 0, false, o))
        return gErrorCode;
    webReading(r.p, r.n);
    if (!train(r.p, each.data(), each.size(), static_cast<std::size_t>(max_size), o.level, raw, f))
        return bad(f);
    const DictionaryPtr d = Dictionary::create(raw.p, raw.size, f);
    return d ? keepDictionary(d) : bad(f);
}

double compress_dictionary_get_id(double dictionary)
{
    DictionaryPtr d;
    if (!dictionaryOf(dictionary, d))
        return gErrorCode;
    return d ? good(static_cast<double>(d->id)) : bad(InvalidHandle, "no such dictionary");
}
double compress_dictionary_get_size(double dictionary)
{
    DictionaryPtr d;
    if (!dictionaryOf(dictionary, d))
        return gErrorCode;
    return d ? good(static_cast<double>(d->data.size)) : bad(InvalidHandle, "no such dictionary");
}
std::int32_t compress_dictionary_destroy(double dictionary) { return gDictionaries.erase(idOf(dictionary)) ? good() : bad(InvalidHandle, "no such dictionary"); }

// =====================================================================================================================
// Streams
// =====================================================================================================================

double __compress_stream_pack(double format, double level, double dictionary, bool checksum, double total)
{
    PackOptions o;
    Fail f;
    if (!packOptions(format, level, dictionary, checksum, o))
        return gErrorCode;
    auto s = std::make_unique<Stream>();
    s->packs = true;
    if (!s->packer.begin(o, total >= 0 && total < kExact ? static_cast<std::int64_t>(total) : -1, f))
        return bad(f);
    return newStream(std::move(s));
}

double __compress_stream_unpack(double limit, double dictionary)
{
    UnpackOptions o;
    if (!unpackOptions(limit, dictionary, o))
        return gErrorCode;
    auto s = std::make_unique<Stream>();
    s->unpacker.begin(o);
    return newStream(std::move(s));
}

double __compress_stream_write(double stream, GMBuffer buffer, double offset, double size)
{
    Stream* s = streamOf(stream);
    Range r;
    if (!s || !rangeOf(buffer, offset, size, r))
        return gErrorCode;
    if (s->fail.code)
        return bad(s->fail);
    if (s->ended)
        return bad(InvalidArgument, "compress_stream_finish was called: nothing more can be written");
    webReading(r.p, r.n);
    if (s->packs)
    {
        if (!s->packer.write(r.p, r.n, s->out, s->fail))
            return failed(*s);
    }
    else
    {
        if (s->inAt > 0) // what was unpacked isn't needed any more
        {
            std::memmove(s->in.p, s->in.p + s->inAt, s->in.size - s->inAt);
            s->in.size -= s->inAt;
            s->inAt = 0;
        }
        if (!s->in.append(r.p, r.n))
            return bad(OutOfMemory, "not enough memory");
    }
    s->totalIn += static_cast<double>(r.n);
    return good(static_cast<double>(r.n));
}

double compress_stream_available(double stream)
{
    Stream* s = streamOf(stream);
    if (!s)
        return gErrorCode;
    if (s->fail.code)
        return bad(s->fail);
    if (!s->packs && s->outAt == s->out.size)
    {
        s->out.size = s->outAt = 0;
        if (!s->out.reserve(kReady))
            return bad(OutOfMemory, "not enough memory");
        if (!unpackSome(*s, s->out.p, kReady, s->out.size))
            return failed(*s);
    }
    return good(static_cast<double>(s->out.size - s->outAt));
}

double __compress_stream_read(double stream, GMBuffer buffer, double offset, double size)
{
    Stream* s = streamOf(stream);
    Range r;
    if (!s || !rangeOf(buffer, offset, size, r))
        return gErrorCode;
    if (s->fail.code)
        return bad(s->fail);
    std::size_t n = std::min(r.n, s->out.size - s->outAt);
    if (n)
        std::memcpy(r.p, s->out.p + s->outAt, n);
    s->outAt += n;
    if (s->outAt == s->out.size)
        s->outAt = s->out.size = 0;
    if (!s->packs && n < r.n)
    {
        std::size_t made;
        const bool ok = unpackSome(*s, r.p + n, r.n - n, made);
        n += made;
        if (!ok && n == 0)
            return failed(*s);
        // else these bytes are good; the next call tells what is wrong
    }
    webWritten(r.p, n);
    s->totalOut += static_cast<double>(n);
    return good(static_cast<double>(n));
}

std::int32_t compress_stream_flush(double stream)
{
    Stream* s = streamOf(stream);
    if (!s)
        return gErrorCode;
    if (s->fail.code)
        return bad(s->fail);
    if (s->packs && !s->ended && !s->packer.flush(s->out, s->fail))
    {
        failed(*s);
        return gErrorCode;
    }
    return good();
}

std::int32_t compress_stream_finish(double stream)
{
    Stream* s = streamOf(stream);
    if (!s)
        return gErrorCode;
    if (s->fail.code)
        return bad(s->fail);
    if (s->packs && !s->ended && !s->packer.finish(s->out, s->fail))
    {
        failed(*s);
        return gErrorCode;
    }
    s->ended = true;
    return good();
}

bool compress_stream_is_finished(double stream)
{
    Stream* s = streamOf(stream);
    if (!s)
        return true;
    if (!s->packs && s->ended && s->fail.code == Ok)
        compress_stream_available(stream); // there may be bytes left that give no output, such as a checksum
    good();
    return s->fail.code != Ok || (s->ended && s->outAt == s->out.size && (s->packs || (s->in.size == 0 && s->unpacker.complete())));
}

double compress_stream_total_in(double stream)
{
    const Stream* s = streamOf(stream);
    return s ? good(s->totalIn) : gErrorCode;
}
double compress_stream_total_out(double stream)
{
    const Stream* s = streamOf(stream);
    return s ? good(s->totalOut) : gErrorCode;
}
std::int32_t compress_stream_destroy(double stream) { return gStreams.erase(idOf(stream)) ? good() : bad(InvalidHandle, "no such stream"); }

// =====================================================================================================================
// Tasks
// =====================================================================================================================

double __compress_task_pack(GMBuffer buffer, double offset, double size, double format, double level, double dictionary, bool checksum, const Callback& callback)
{
    Range r;
    Spec s;
    if (!rangeOf(buffer, offset, size, r) || !packOptions(format, level, dictionary, checksum, s.pack) || !takeInput(r, s))
        return gErrorCode;
    return submit(std::move(s), callback);
}

double __compress_task_unpack(GMBuffer buffer, double offset, double size, double limit, double dictionary, const Callback& callback)
{
    Range r;
    Spec s;
    s.kind = Kind::Unpack;
    if (!rangeOf(buffer, offset, size, r) || !unpackOptions(limit, dictionary, s.unpack) || !takeInput(r, s))
        return gErrorCode;
    return submit(std::move(s), callback);
}

namespace
{
bool fileNames([[maybe_unused]] std::string_view source, [[maybe_unused]] std::string_view destination, [[maybe_unused]] Spec& s)
{
#if defined(__EMSCRIPTEN__)
    bad(NotSupported, "a browser has no files: load with buffer_load_async, then compress_unpack_async");
    return false;
#else
    if (source.empty() || destination.empty())
    {
        bad(InvalidArgument, "a file name is empty");
        return false;
    }
    s.from = writable(std::string(source)); // a task may still be making it
    if (!tasks().willWrite(s.from))
        s.from = readable(source);
    s.to = writable(std::string(destination));
    if (s.from != s.to)
        return true;
    bad(InvalidArgument, "source and destination are the same file");
    return false;
#endif
}
} // namespace

double __compress_task_file_pack(std::string_view source, std::string_view destination, double format, double level, double dictionary, bool checksum, const Callback& callback)
{
    Spec s;
    s.kind = Kind::FilePack;
    if (!packOptions(format, level, dictionary, checksum, s.pack) || !fileNames(source, destination, s))
        return gErrorCode;
    return submit(std::move(s), callback);
}

double __compress_task_file_unpack(std::string_view source, std::string_view destination, double limit, double dictionary, const Callback& callback)
{
    Spec s;
    s.kind = Kind::FileUnpack;
    if (!unpackOptions(limit, dictionary, s.unpack) || !fileNames(source, destination, s))
        return gErrorCode;
    return submit(std::move(s), callback);
}

double __compress_task_train(GMBuffer buffer, const std::vector<double>& sizes, double max_size, double level, const Callback& callback)
{
    Range r;
    Spec s;
    s.kind = Kind::Train;
    if (!samplesOf(buffer, sizes, max_size, r, s.sizes) || !packOptions(Zstd, level, 0, false, s.pack) || !takeInput(r, s))
        return gErrorCode;
    s.capacity = static_cast<std::size_t>(max_size);
    return submit(std::move(s), callback);
}

std::int32_t compress_task_get_status(double task)
{
    const TaskPtr t = tasks().find(idOf(task));
    return good(t ? static_cast<int>(t->state()) : 0);
}
bool compress_task_is_finished(double task)
{
    const TaskPtr t = tasks().find(idOf(task));
    good();
    return !t || t->ended();
}
double compress_task_get_progress(double task)
{
    const TaskPtr t = taskOf(task);
    return t ? good(static_cast<double>(t->progress.load())) : 0;
}
bool compress_task_cancel(double task)
{
    const TaskPtr t = taskOf(task);
    if (!t)
        return false;
    good();
    if (t->ended())
        return false;
    tasks().cancel(t);
    return true;
}
std::int32_t compress_task_destroy(double task)
{
    const TaskPtr t = taskOf(task);
    if (!t)
        return gErrorCode;
    tasks().destroy(t);
    return good();
}
bool compress_task_wait(double task, std::int32_t milliseconds)
{
    const TaskPtr t = taskOf(task);
    good();
    return !t || tasks().wait(t, milliseconds);
}

double __compress_task_dictionary(double task)
{
    const TaskPtr t = taskOf(task);
    Fail f;
    if (!t)
        return gErrorCode;
    if (!t->ended())
        return bad(NotFinished, "the task has not finished");
    if (t->state() != Status::Done)
        return bad(t->result.fail);
    const DictionaryPtr d = t->spec.kind == Kind::Train ? Dictionary::create(t->result.data.p, t->result.data.size, f) : nullptr;
    return d ? keepDictionary(d) : bad(InvalidArgument, "this task trained no dictionary");
}
std::int32_t __compress_task_kind(double task)
{
    const TaskPtr t = taskOf(task);
    return t ? static_cast<int>(t->spec.kind) : gErrorCode;
}
std::int32_t __compress_task_error_code(double task)
{
    const TaskPtr t = taskOf(task);
    return !t ? gErrorCode : t->ended() ? t->result.fail.code : NotFinished;
}
std::string __compress_task_error(double task)
{
    const TaskPtr t = taskOf(task);
    return t && t->ended() ? t->result.fail.message : std::string();
}
double __compress_task_bytes(double task, bool out)
{
    const TaskPtr t = taskOf(task);
    return t && t->ended() ? (out ? t->result.bytesOut : t->result.bytesIn) : 0;
}

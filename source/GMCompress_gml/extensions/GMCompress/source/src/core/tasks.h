// Packing, unpacking and training in the background: on threads, in slices of the game's own thread (0 threads), or
// somewhere else (Remote: the Web Workers of a browser). No GameMaker in here.
#pragma once

#include "codec.h"

#include <atomic>
#include <condition_variable>
#include <deque>
#include <functional>
#include <thread>
#include <unordered_map>
#include <vector>

namespace gmcompress
{

enum class Kind
{
    Pack = 0,
    Unpack = 1,
    FilePack = 2,
    FileUnpack = 3,
    Train = 4
};

enum class Status
{
    None = 0,
    Waiting = 1,
    Running = 2,
    Done = 3,
    Failed = 4,
    Cancelled = 5
};

struct Spec
{
    Kind kind = Kind::Pack;
    PackOptions pack;
    UnpackOptions unpack;
    Out input; // Pack, Unpack, Train: the data
    std::string from, to; // files: full paths
    std::vector<std::size_t> sizes; // Train: of the samples in `input`
    std::size_t capacity = 0; // Train: the largest size of the dictionary
};

struct Result
{
    Fail fail;
    Out data; // Pack, Unpack, Train
    double bytesIn = 0, bytesOut = 0;
};

// One piece of work after the other, so that it can be cancelled, show its progress and take turns with the game
class Work
{
public:
    virtual ~Work() = default;
    // true = it has ended: r.fail says how
    virtual bool step(Result& r, float& progress) = 0;
};
std::unique_ptr<Work> makeWork(Spec& s);

struct Task;
using TaskPtr = std::shared_ptr<Task>;
using FinishFn = std::function<void(std::uint64_t id, Status s, const std::string& message)>;

struct Task
{
    std::uint64_t id = 0;
    Spec spec;
    FinishFn onFinish;
    std::vector<std::weak_ptr<Task>> after; // tasks on the same files that came first
    std::atomic<int> status{static_cast<int>(Status::Waiting)};
    std::atomic<float> progress{0};
    std::atomic<bool> cancel{false};
    std::unique_ptr<Work> work;
    Result result; // the game's thread may read it when status is Done, Failed or Cancelled
    bool remote = false;

    Status state() const { return static_cast<Status>(status.load(std::memory_order_acquire)); }
    bool ended() const { return state() >= Status::Done; }
};

struct Remote
{
    virtual ~Remote() = default;
    virtual void start(Task& t) = 0;
    virtual void cancel(Task& t) = 0;
};

// All functions are for the game's thread
class Tasks
{
public:
    ~Tasks();
    TaskPtr submit(Spec&& s, FinishFn f); // nullptr = no memory
    TaskPtr find(std::uint64_t id);
    void cancel(const TaskPtr& t);
    void destroy(const TaskPtr& t); // cancels it too
    bool wait(const TaskPtr& t, double ms); // true = it has ended
    void frame(double budgetMs); // calls the callbacks; with 0 threads it also works for so long
    bool slice(double ms); // works here; false = there was nothing to do
    void setThreads(int count); // -1 = automatic
    int threads() const;
    int count() const { return static_cast<int>(all_.size()); }
    int running() const;
    bool willWrite(const std::string& file); // a task that has not ended makes this file
    void shutdown(double ms); // file tasks may finish for so long, the others are cancelled. No callbacks

    void setRemote(Remote* r, int slots);
    void remoteProgress(std::uint64_t id, float p);
    void remoteDone(std::uint64_t id, Result&& r);
    void remoteBroke(std::uint64_t id); // it has to be done here

private:
    void startThreads();
    void stopThreads();
    void loop();
    TaskPtr next(bool forRemote); // with lock_ held
    void run(Task& t, bool slices, double ms);
    void end(Task& t, Status s);
    void feedRemote();

    std::unordered_map<std::uint64_t, TaskPtr> all_; // only the game's thread
    std::vector<std::weak_ptr<Task>> leaving_; // forgotten, but still at work on files
    std::mutex lock_;
    std::condition_variable work_, done_;
    std::deque<TaskPtr> queue_;
    std::atomic<int> ended_{0}; // since the last frame()
    std::vector<std::thread> threads_;
    TaskPtr current_; // the one that is worked on in slices
    int wanted_ = -1;
    bool stop_ = false;
    Remote* remote_ = nullptr;
    int slots_ = 0, busy_ = 0;
};

Tasks& tasks();
std::uint64_t newId(); // numbers for tasks, streams and dictionaries: never the same twice

int processors();

} // namespace gmcompress

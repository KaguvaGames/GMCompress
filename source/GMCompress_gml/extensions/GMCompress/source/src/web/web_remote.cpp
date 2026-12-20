// GMCompress on HTML5 (only tools/web/build_wasm.sh compiles this): tasks travel to Web Workers, each with its own copy of this
// module. tools/web/bridge.js is the other half.
#include "tasks.h"
#include "web.h"

#include <emscripten.h>

#include <algorithm>
#include <cstring>

extern "C"
{
int gmc_slots(int want); // how many workers from now on (-1 = automatic); returns the number, 0 = impossible here
// parts: address and size of each piece of data, to put after the head
void gmc_remote_start(int attempt, const void* head, std::uint32_t headBytes, const std::uint32_t* parts, std::uint32_t count);
void gmc_remote_cancel(int attempt);
}

namespace gmcompress
{

namespace
{

// What a task is, for the journey. Both sides are the same program, so it can be copied as it lies in memory
struct Order
{
    std::int32_t kind, format, level, checksum;
    std::uint64_t limit;
    std::uint32_t capacity, samples, dictionary, input;
};
struct Answer
{
    std::int32_t code;
    std::uint32_t message, data;
    double in, out;
};

std::uint32_t address(const void* p) { return static_cast<std::uint32_t>(reinterpret_cast<std::uintptr_t>(p)); }

struct WebRemote : Remote
{
    // Numbers of tasks are small enough: nobody starts two thousand million of them
    void start(Task& t) override
    {
        const Spec& s = t.spec;
        const DictionaryPtr& d = s.kind == Kind::Unpack ? s.unpack.dictionary : s.pack.dictionary;
        std::vector<std::uint8_t> head(sizeof(Order) + s.sizes.size() * 4);
        Order o = {static_cast<std::int32_t>(s.kind), s.pack.format, s.pack.level, s.pack.checksum, s.unpack.limit, static_cast<std::uint32_t>(s.capacity), static_cast<std::uint32_t>(s.sizes.size()),
                   d ? static_cast<std::uint32_t>(d->data.size) : 0u, static_cast<std::uint32_t>(s.input.size)};
        std::memcpy(head.data(), &o, sizeof o);
        if (!s.sizes.empty())
            std::memcpy(head.data() + sizeof o, s.sizes.data(), s.sizes.size() * 4);
        const std::uint32_t parts[4] = {d ? address(d->data.p) : 0, o.dictionary, address(s.input.p), o.input};
        gmc_remote_start(static_cast<int>(t.id), head.data(), static_cast<std::uint32_t>(head.size()), parts, 2);
    }
    void cancel(Task& t) override { gmc_remote_cancel(static_cast<int>(t.id)); }
};

WebRemote gRemote;
bool gStarted = false;
int gWorkers = 0;

// in a worker
Spec gSpec;
std::unique_ptr<Work> gWork;
Result gResult;
float gProgress = 0;
std::vector<std::uint8_t> gHead;
std::uint32_t gAnswer[4];

} // namespace

int webSetWorkers(int count)
{
    gStarted = true;
    gWorkers = gmc_slots(count);
    tasks().setRemote(&gRemote, gWorkers);
    return gWorkers;
}
void webStart()
{
    if (!gStarted)
        webSetWorkers(-1);
}
int webWorkers() { return gWorkers; }

} // namespace gmcompress

using namespace gmcompress;

extern "C"
{

// --- in the game's thread --------------------------------------------------------------------------------------------

EMSCRIPTEN_KEEPALIVE void gmc_remote_progress(int attempt, double p) { tasks().remoteProgress(static_cast<std::uint64_t>(attempt), static_cast<float>(p)); }

// size 0 = the worker broke: the task runs here instead
EMSCRIPTEN_KEEPALIVE void gmc_remote_done(int attempt, const std::uint8_t* p, std::uint32_t size)
{
    const auto id = static_cast<std::uint64_t>(attempt);
    if (size < sizeof(Answer))
    {
        tasks().remoteBroke(id);
        return;
    }
    Answer a;
    std::memcpy(&a, p, sizeof a);
    Result r;
    r.fail.code = a.code;
    r.fail.message.assign(reinterpret_cast<const char*>(p) + sizeof a, a.message);
    r.bytesIn = a.in;
    r.bytesOut = a.out;
    if (!r.data.append(p + sizeof a + a.message, a.data))
        r.fail.set(OutOfMemory, "not enough memory");
    tasks().remoteDone(id, std::move(r));
}

// No worker can be made here (a strict content security policy): from now on tasks run in slices
EMSCRIPTEN_KEEPALIVE void gmc_no_workers()
{
    gWorkers = 0;
    tasks().setRemote(&gRemote, 0);
}

// --- in a worker -----------------------------------------------------------------------------------------------------

EMSCRIPTEN_KEEPALIVE void gmc_worker_begin(const std::uint8_t* p)
{
    Order o;
    std::memcpy(&o, p, sizeof o);
    p += sizeof o;
    gSpec = Spec{};
    gResult = Result{};
    gProgress = 0;
    gSpec.kind = static_cast<Kind>(o.kind);
    gSpec.pack.format = o.format;
    gSpec.pack.level = o.level;
    gSpec.pack.checksum = o.checksum != 0;
    gSpec.unpack.limit = o.limit;
    gSpec.capacity = o.capacity;
    gSpec.sizes.resize(o.samples);
    if (o.samples)
        std::memcpy(gSpec.sizes.data(), p, o.samples * 4);
    p += o.samples * 4;
    if (o.dictionary)
        gSpec.pack.dictionary = gSpec.unpack.dictionary = Dictionary::create(p, o.dictionary, gResult.fail);
    p += o.dictionary;
    if (!gSpec.input.append(p, o.input) || gResult.fail.code)
        __builtin_trap(); // the page then does the task itself
    gWork = makeWork(gSpec);
}

// 1 = ended
EMSCRIPTEN_KEEPALIVE int gmc_worker_step(double ms)
{
    const double start = emscripten_get_now();
    do
        if (gWork->step(gResult, gProgress))
            return 1;
    while (emscripten_get_now() - start < ms);
    return 0;
}
EMSCRIPTEN_KEEPALIVE double gmc_worker_progress() { return gProgress; }

// Addresses and sizes of the two halves of the answer, valid until gmc_worker_free
EMSCRIPTEN_KEEPALIVE const std::uint32_t* gmc_worker_result()
{
    gWork.reset();
    gSpec = Spec{};
    if (gResult.fail.code)
        gResult.data.reset();
    const std::string& m = gResult.fail.message;
    const Answer a = {gResult.fail.code, static_cast<std::uint32_t>(m.size()), static_cast<std::uint32_t>(gResult.data.size), gResult.bytesIn, gResult.bytesOut};
    gHead.resize(sizeof a + m.size());
    std::memcpy(gHead.data(), &a, sizeof a);
    if (!m.empty())
        std::memcpy(gHead.data() + sizeof a, m.data(), m.size());
    gAnswer[0] = address(gHead.data());
    gAnswer[1] = static_cast<std::uint32_t>(gHead.size());
    gAnswer[2] = address(gResult.data.p);
    gAnswer[3] = static_cast<std::uint32_t>(gResult.data.size);
    return gAnswer;
}
EMSCRIPTEN_KEEPALIVE void gmc_worker_free() { gResult = Result{}; }
}

// GMCompress: Zstandard and LZ4 in one interface. No GameMaker in here; tests/core_test.cpp tests it alone.
// Nothing throws: a function that fails fills in a Fail.
#pragma once

#include <cstddef>
#include <cstdint>
#include <map>
#include <memory>
#include <mutex>
#include <string>

struct ZSTD_CCtx_s;
struct ZSTD_DCtx_s;
struct ZSTD_CDict_s;
struct ZSTD_DDict_s;
struct LZ4F_cctx_s;
struct LZ4F_dctx_s;
struct LZ4F_CDict_s;
union LZ4_stream_u;
union LZ4_streamHC_u;

namespace gmcompress
{

enum Code
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    OutOfMemory = -3,
    NotFinished = -4,
    NotSupported = -5,
    FileNotFound = -6,
    FileFailed = -7,
    DamagedData = -8,
    CutShort = -9,
    TooLarge = -10,
    WrongDictionary = -11,
    UnknownFormat = -12,
    BufferTooSmall = -13,
    Cancelled = -14,
    TrainingFailed = -15
};

enum Format
{
    Zstd = 0,
    Lz4 = 1
};

struct Fail
{
    int code = Ok;
    std::string message;
    bool set(int c, std::string m) // always false, so that a function can `return fail.set(...)`
    {
        code = c;
        message = std::move(m);
        return false;
    }
};

// Bytes that grow without throwing. It owns its memory, or writes into memory of a fixed size that belongs to someone else.
class Out
{
public:
    Out() = default;
    Out(void* where, std::size_t room) : p(static_cast<std::uint8_t*>(where)), capacity(room), fixed(true) {}
    Out(Out&& o) noexcept { swap(o); }
    Out& operator=(Out&& o) noexcept
    {
        swap(o);
        return *this;
    }
    Out(const Out&) = delete;
    Out& operator=(const Out&) = delete;
    ~Out() { reset(); }

    bool reserve(std::size_t total); // false: no memory, or fixed and too small
    bool append(const void* bytes, std::size_t n);
    void trim(); // gives back what isn't used
    void reset();
    void swap(Out& o) noexcept;
    std::size_t room() const { return capacity - size; }

    std::uint8_t* p = nullptr;
    std::size_t size = 0, capacity = 0;
    bool fixed = false;
};

constexpr int kLevelMin = -100;
constexpr int kZstdLevelMax = 22, kLz4LevelMax = 12;
int levelMax(int format);
int levelDefault(int format);
bool levelOk(int format, int level, Fail& f);
const char* libraryVersion(int format);

// The largest result for `size` bytes; 0 = too large for the format
std::size_t bound(int format, std::size_t size);

class Dictionary
{
public:
    static std::shared_ptr<Dictionary> create(const void* p, std::size_t n, Fail& f);
    ~Dictionary();
    Dictionary(const Dictionary&) = delete;
    Dictionary& operator=(const Dictionary&) = delete;

    // Prepared once for each level, then shared by all threads. nullptr = no memory
    const ZSTD_CDict_s* zstdPack(int level);
    const ZSTD_DDict_s* zstdUnpack();
    const LZ4F_CDict_s* lz4Frame();
    const LZ4_stream_u* lz4Fast();
    const LZ4_streamHC_u* lz4Strong(int level);

    Out data;
    std::uint32_t id = 0; // of a trained one: written into it; else a checksum of the bytes
    bool trained = false;

private:
    Dictionary() = default;
    std::mutex lock_;
    std::map<int, ZSTD_CDict_s*> cdicts_;
    std::map<int, LZ4_streamHC_u*> strong_;
    ZSTD_DDict_s* ddict_ = nullptr;
    LZ4F_CDict_s* frame_ = nullptr;
    LZ4_stream_u* fast_ = nullptr;
};
using DictionaryPtr = std::shared_ptr<Dictionary>;

// samples lie one after the other. capacity: the largest size of the dictionary
bool train(const void* samples, const std::size_t* sizes, std::size_t count, std::size_t capacity, int level, Out& dictionary, Fail& f);

struct PackOptions
{
    int format = Zstd;
    int level = 3;
    bool checksum = true;
    DictionaryPtr dictionary;
};
struct UnpackOptions
{
    std::uint64_t limit = 0; // no more bytes than this
    DictionaryPtr dictionary;
};

// What compressed data says about itself, without unpacking it
struct FrameInfo
{
    int format = -1;                  // of the first frame with data
    std::uint64_t packed = 0;         // bytes of all frames
    std::uint64_t unpacked = 0;       // bytes of all frames, if known
    bool known = true;                // every frame says its size
    bool checksum = false;            // of the first frame
    std::uint32_t dictionary = 0;     // of the first frame, 0 = none named
    int frames = 0;
};
bool inspect(const std::uint8_t* p, std::size_t n, FrameInfo& info, Fail& f);

// The tools of one thread, kept to save their start-up time
class Codec
{
public:
    Codec() = default;
    ~Codec();
    Codec(const Codec&) = delete;
    Codec& operator=(const Codec&) = delete;

    // A whole frame, as the programs zstd and lz4 write and read it. Appends to `out`
    bool pack(const std::uint8_t* p, std::size_t n, const PackOptions& o, Out& out, Fail& f);
    // All frames in p, of both formats. Appends to `out`
    bool unpack(const std::uint8_t* p, std::size_t n, const UnpackOptions& o, Out& out, Fail& f);

    // Small messages: 1 byte of header, never more than n + 1 bytes, no checksum and no size
    bool packPacket(const std::uint8_t* p, std::size_t n, const PackOptions& o, Out& out, Fail& f);
    bool unpackPacket(const std::uint8_t* p, std::size_t n, const UnpackOptions& o, Out& out, Fail& f);

private:
    bool unpackZstd(const std::uint8_t* p, std::size_t n, std::size_t& used, const UnpackOptions& o, Out& out, Fail& f);
    bool unpackLz4(const std::uint8_t* p, std::size_t n, std::size_t& used, const UnpackOptions& o, Out& out, Fail& f);

    ZSTD_CCtx_s *c_ = nullptr, *packetC_ = nullptr;
    ZSTD_DCtx_s *d_ = nullptr, *packetD_ = nullptr;
    LZ4F_cctx_s* lc_ = nullptr;
    LZ4F_dctx_s* ld_ = nullptr;
    LZ4_stream_u* fast_ = nullptr;
    LZ4_streamHC_u* strong_ = nullptr;
    DictionaryPtr packetCDictionary_, packetDDictionary_; // the ones that packetC_ and packetD_ are set to
    int packetLevel_ = 0;
    bool packetReady_ = false;
};

constexpr std::size_t kPacketMax = 16 * 1024 * 1024;

// Packs piece by piece
class Packer
{
public:
    Packer() = default;
    ~Packer();
    Packer(const Packer&) = delete;
    Packer& operator=(const Packer&) = delete;
    // total: how many bytes will come, -1 = unknown
    bool begin(const PackOptions& o, std::int64_t total, Fail& f);
    bool write(const std::uint8_t* p, std::size_t n, Out& out, Fail& f);
    bool flush(Out& out, Fail& f);
    bool finish(Out& out, Fail& f);

private:
    bool run(const std::uint8_t* p, std::size_t n, int directive, Out& out, Fail& f);
    PackOptions o_;
    ZSTD_CCtx_s* c_ = nullptr;
    LZ4F_cctx_s* lc_ = nullptr;
    std::int64_t total_ = -1, in_ = 0;
    bool started_ = false;
};

// Unpacks piece by piece: any number of frames, of both formats
class Unpacker
{
public:
    Unpacker() = default;
    ~Unpacker();
    Unpacker(const Unpacker&) = delete;
    Unpacker& operator=(const Unpacker&) = delete;
    void begin(const UnpackOptions& o);
    // Takes up to n bytes (`used` says how many) and writes up to `room` bytes (`made`). used = made = 0: it needs more input
    bool run(const std::uint8_t* p, std::size_t n, std::size_t& used, std::uint8_t* to, std::size_t room, std::size_t& made, Fail& f);
    // All that came is complete: the end of a frame
    bool complete() const { return between_ && headSize_ == 0 && skip_ == 0 && frames_ > 0; }
    // Why it isn't
    bool ended(Fail& f) const;
    std::uint64_t total() const { return total_; }

private:
    bool startFrame(Fail& f);
    UnpackOptions o_;
    ZSTD_DCtx_s* d_ = nullptr;
    LZ4F_dctx_s* ld_ = nullptr;
    std::uint8_t head_[20] = {}; // the start of a frame, until it is known which kind it is
    std::size_t headSize_ = 0, headUsed_ = 0;
    int format_ = -1;
    bool between_ = true, full_ = false;
    int frames_ = 0; // without those that hold no data
    std::uint64_t skip_ = 0; // bytes to skip: a frame without data
    std::uint64_t total_ = 0;
};

std::uint32_t xxh32(const void* p, std::size_t n);
std::uint64_t xxh64(const void* p, std::size_t n);

} // namespace gmcompress

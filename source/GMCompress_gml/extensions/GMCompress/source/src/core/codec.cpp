#include "codec.h"
#include "gmcompress_names.h"

#define ZSTD_STATIC_LINKING_ONLY
#define ZDICT_STATIC_LINKING_ONLY
#define LZ4F_STATIC_LINKING_ONLY
#include "lz4.h"
#include "lz4frame.h"
#include "lz4hc.h"
#include "zdict.h"
#include "zstd.h"
#include "zstd_errors.h"

#include <algorithm>
#include <cstdlib>
#include <cstring>
#include <new>

namespace gmcompress
{

namespace
{

constexpr std::uint64_t kUnknown = ~std::uint64_t{0};
constexpr std::uint32_t kZstdMagic = 0xFD2FB528u, kLz4Magic = 0x184D2204u, kSkipMagic = 0x184D2A50u, kDictionaryMagic = 0xEC30A437u;
constexpr std::size_t kKeep = 32u << 20;  // a context with more memory than this isn't kept for the next call
constexpr std::size_t kTrust = 16u << 20; // memory that data may claim without looking like it could fill it

std::uint32_t u32(const std::uint8_t* p) { return std::uint32_t(p[0]) | std::uint32_t(p[1]) << 8 | std::uint32_t(p[2]) << 16 | std::uint32_t(p[3]) << 24; }
std::string number(std::uint64_t v) { return std::to_string(v); }

bool noMemory(Fail& f) { return f.set(OutOfMemory, "not enough memory"); }
bool noRoom(Fail& f) { return f.set(BufferTooSmall, "the result doesn't fit"); }
bool early(Fail& f) { return f.set(CutShort, "the data ends too early"); }
bool extra(Fail& f) { return f.set(DamagedData, "after the end of the data come bytes that don't belong to it: give the exact size"); }
bool tooLarge(std::uint64_t limit, Fail& f) { return f.set(TooLarge, "unpacked, this would be more than the limit of " + number(limit) + " bytes"); }

bool zstdFail(std::size_t r, Fail& f)
{
    const ZSTD_ErrorCode c = ZSTD_getErrorCode(r);
    switch (c)
    {
    case ZSTD_error_memory_allocation: return noMemory(f);
    case ZSTD_error_srcSize_wrong: return early(f);
    case ZSTD_error_dictionary_wrong: return f.set(WrongDictionary, "the data was packed with another dictionary");
    case ZSTD_error_dstSize_tooSmall: return noRoom(f);
    case ZSTD_error_frameParameter_windowTooLarge: return f.set(TooLarge, "unpacking this piece by piece needs more memory than the limit allows");
    case ZSTD_error_checksum_wrong: return f.set(DamagedData, "the data is damaged: wrong checksum");
    default: return f.set(DamagedData, std::string("the data is damaged, or needs a dictionary (") + ZSTD_getErrorString(c) + ")");
    }
}

bool lz4Fail(std::size_t r, Fail& f)
{
    switch (LZ4F_getErrorCode(r))
    {
    case LZ4F_ERROR_allocation_failed: return noMemory(f);
    case LZ4F_ERROR_dstCapacity_tooSmall: return noRoom(f);
    case LZ4F_ERROR_frameHeader_incomplete: return early(f);
    case LZ4F_ERROR_contentChecksum_invalid:
    case LZ4F_ERROR_blockChecksum_invalid:
    case LZ4F_ERROR_headerChecksum_invalid: return f.set(DamagedData, "the data is damaged: wrong checksum");
    default: return f.set(DamagedData, std::string("the data is damaged, or needs a dictionary (") + LZ4F_getErrorName(r) + ")");
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// The start of a frame
// ---------------------------------------------------------------------------------------------------------------------

constexpr int kSkip = 2;
constexpr std::size_t kHeadBad = ~std::size_t{0};

struct Head
{
    int format = -1; // Format, or kSkip: a frame without data
    std::size_t size = 0;
    std::uint64_t content = kUnknown; // kSkip: bytes to skip after the head
    std::uint32_t dictionary = 0;
    bool checksum = false;
};

// 0 = done; kHeadBad = f says why; else: it needs so many bytes
std::size_t readHead(const std::uint8_t* p, std::size_t n, bool first, Head& h, Fail& f)
{
    if (n < 4)
        return 4;
    const std::uint32_t magic = u32(p);
    if (magic == kZstdMagic)
    {
        ZSTD_FrameHeader z;
        const std::size_t r = ZSTD_getFrameHeader(&z, p, n);
        if (ZSTD_isError(r))
        {
            zstdFail(r, f);
            return kHeadBad;
        }
        if (r)
            return r;
        h.format = Zstd;
        h.size = z.headerSize;
        h.content = z.frameContentSize == ZSTD_CONTENTSIZE_UNKNOWN ? kUnknown : z.frameContentSize;
        h.dictionary = z.dictID;
        h.checksum = z.checksumFlag != 0;
        return 0;
    }
    if (magic == kLz4Magic)
    {
        if (n < 5)
            return 5;
        const std::uint8_t flags = p[4];
        if ((flags >> 6) != 1 || (flags & 2))
        {
            f.set(DamagedData, "the data is damaged: there is no such kind of LZ4 frame");
            return kHeadBad;
        }
        const std::size_t size = 7u + (flags & 8 ? 8u : 0u) + (flags & 1 ? 4u : 0u);
        if (n < size)
            return size;
        h.format = Lz4;
        h.size = size;
        h.content = flags & 8 ? std::uint64_t(u32(p + 6)) | std::uint64_t(u32(p + 10)) << 32 : kUnknown;
        h.dictionary = flags & 1 ? u32(p + size - 5) : 0;
        h.checksum = (flags & 4) != 0;
        return 0;
    }
    if ((magic & 0xFFFFFFF0u) == kSkipMagic)
    {
        if (n < 8)
            return 8;
        h.format = kSkip;
        h.size = 8;
        h.content = u32(p + 4);
        return 0;
    }
    if (!first)
        extra(f);
    else if (magic == kDictionaryMagic)
        f.set(UnknownFormat, "this is a dictionary, not packed data");
    else if ((p[0] & 15) == 8 && (p[0] * 256 + p[1]) % 31 == 0)
        f.set(UnknownFormat, "this is neither Zstandard nor LZ4; it looks like buffer_compress made it: use buffer_decompress");
    else
        f.set(UnknownFormat, "this is neither Zstandard nor LZ4 data");
    return kHeadBad;
}

// May this frame be unpacked? done: the bytes of the frames before it
bool acceptable(const Head& h, const UnpackOptions& o, std::uint64_t done, Fail& f)
{
    if (h.dictionary != 0)
    {
        if (!o.dictionary)
            return f.set(WrongDictionary, "the data needs the dictionary with the number " + number(h.dictionary));
        if (o.dictionary->id != h.dictionary)
            return f.set(WrongDictionary, "the data needs the dictionary with the number " + number(h.dictionary) + ", this one has the number " + number(o.dictionary->id));
    }
    if (h.content != kUnknown && (done > o.limit || h.content > o.limit - done))
        return tooLarge(o.limit, f);
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Settings
// ---------------------------------------------------------------------------------------------------------------------

std::size_t setZstd(ZSTD_CCtx* c, const PackOptions& o, const ZSTD_CDict* dictionary)
{
    std::size_t r = ZSTD_CCtx_reset(c, ZSTD_reset_session_and_parameters);
    if (!ZSTD_isError(r))
        r = ZSTD_CCtx_setParameter(c, ZSTD_c_compressionLevel, o.level);
    if (!ZSTD_isError(r))
        r = ZSTD_CCtx_setParameter(c, ZSTD_c_checksumFlag, o.checksum);
    if (!ZSTD_isError(r) && dictionary)
        r = ZSTD_CCtx_refCDict(c, dictionary);
    return r;
}

// total: 0 = not said
LZ4F_preferences_t lz4Settings(const PackOptions& o, std::uint64_t total)
{
    LZ4F_preferences_t p;
    std::memset(&p, 0, sizeof p);
    p.frameInfo.blockSizeID = LZ4F_max256KB;
    p.frameInfo.blockMode = LZ4F_blockLinked;
    p.frameInfo.contentChecksumFlag = o.checksum ? LZ4F_contentChecksumEnabled : LZ4F_noContentChecksum;
    p.frameInfo.contentSize = total;
    p.frameInfo.dictID = o.dictionary ? o.dictionary->id : 0;
    p.compressionLevel = o.level;
    return p;
}

// LZ4 looks back 64 KB at most
const char* lz4Part(const Out& d, int& n)
{
    n = static_cast<int>(std::min<std::size_t>(d.size, 65536));
    return reinterpret_cast<const char*>(d.p + d.size - static_cast<std::size_t>(n));
}

// Room for `want` more bytes, growing in good steps
bool space(Out& out, std::size_t want, Fail& f)
{
    if (out.room() >= want)
        return true;
    if (out.fixed)
        return noRoom(f);
    return out.reserve(std::max(out.size + want, out.capacity + out.capacity / 2)) || out.reserve(out.size + want) || noMemory(f);
}

} // namespace

// ---------------------------------------------------------------------------------------------------------------------
// Out
// ---------------------------------------------------------------------------------------------------------------------

bool Out::reserve(std::size_t total)
{
    if (total <= capacity)
        return true;
    if (fixed)
        return false;
    auto* q = static_cast<std::uint8_t*>(std::realloc(p, total));
    if (!q)
        return false;
    p = q;
    capacity = total;
    return true;
}
bool Out::append(const void* bytes, std::size_t n)
{
    if (n > room() && !reserve(std::max(size + n, capacity + capacity / 2)) && !reserve(size + n))
        return false;
    if (n)
        std::memcpy(p + size, bytes, n);
    size += n;
    return true;
}
void Out::trim()
{
    if (fixed || capacity - size < 4096)
        return;
    const std::size_t want = std::max<std::size_t>(size, 1);
    if (auto* q = static_cast<std::uint8_t*>(std::realloc(p, want)))
    {
        p = q;
        capacity = want;
    }
}
void Out::reset()
{
    if (!fixed)
        std::free(p);
    p = nullptr;
    size = capacity = 0;
    fixed = false;
}
void Out::swap(Out& o) noexcept
{
    std::swap(p, o.p);
    std::swap(size, o.size);
    std::swap(capacity, o.capacity);
    std::swap(fixed, o.fixed);
}

// ---------------------------------------------------------------------------------------------------------------------
// Levels and sizes
// ---------------------------------------------------------------------------------------------------------------------

int levelMax(int format) { return format == Lz4 ? kLz4LevelMax : kZstdLevelMax; }
int levelDefault(int format) { return format == Lz4 ? 0 : ZSTD_CLEVEL_DEFAULT; }
bool levelOk(int format, int level, Fail& f)
{
    if (format != Zstd && format != Lz4)
        return f.set(InvalidArgument, "the format must be CompressFormat.Zstd or CompressFormat.Lz4");
    if (level < kLevelMin || level > levelMax(format))
        return f.set(InvalidArgument, "the level must be " + std::to_string(kLevelMin) + " to " + std::to_string(levelMax(format)));
    return true;
}
const char* libraryVersion(int format) { return format == Lz4 ? LZ4_versionString() : ZSTD_versionString(); }

std::size_t bound(int format, std::size_t size)
{
    if (format == Lz4)
    {
        if (size > (~std::size_t{0}) / 2)
            return 0;
        const LZ4F_preferences_t p = lz4Settings(PackOptions{}, 1);
        const std::size_t r = LZ4F_compressFrameBound(size, &p);
        return LZ4F_isError(r) ? 0 : r;
    }
    const std::size_t r = ZSTD_compressBound(size);
    return ZSTD_isError(r) ? 0 : r;
}

// ---------------------------------------------------------------------------------------------------------------------
// Dictionaries
// ---------------------------------------------------------------------------------------------------------------------

DictionaryPtr Dictionary::create(const void* p, std::size_t n, Fail& f)
{
    if (n < 8)
    {
        f.set(InvalidArgument, "a dictionary needs at least 8 bytes");
        return nullptr;
    }
    DictionaryPtr d(new (std::nothrow) Dictionary());
    if (!d || !d->data.append(p, n))
    {
        noMemory(f);
        return nullptr;
    }
    d->trained = u32(d->data.p) == kDictionaryMagic;
    d->id = d->trained ? ZSTD_getDictID_fromDict(p, n) : xxh32(p, n);
    if (!d->zstdUnpack())
    {
        f.set(DamagedData, "the dictionary is damaged");
        return nullptr;
    }
    return d;
}
Dictionary::~Dictionary()
{
    for (auto& c : cdicts_)
        ZSTD_freeCDict(c.second);
    for (auto& s : strong_)
        LZ4_freeStreamHC(s.second);
    ZSTD_freeDDict(ddict_);
    LZ4F_freeCDict(frame_);
    LZ4_freeStream(fast_);
}
const ZSTD_CDict_s* Dictionary::zstdPack(int level)
{
    std::lock_guard<std::mutex> l(lock_);
    auto& c = cdicts_[level];
    if (!c)
        c = ZSTD_createCDict_byReference(data.p, data.size, level);
    return c;
}
const ZSTD_DDict_s* Dictionary::zstdUnpack()
{
    std::lock_guard<std::mutex> l(lock_);
    if (!ddict_)
        ddict_ = ZSTD_createDDict_byReference(data.p, data.size);
    return ddict_;
}
const LZ4F_CDict_s* Dictionary::lz4Frame()
{
    std::lock_guard<std::mutex> l(lock_);
    if (!frame_)
        frame_ = LZ4F_createCDict(data.p, data.size);
    return frame_;
}
const LZ4_stream_u* Dictionary::lz4Fast()
{
    std::lock_guard<std::mutex> l(lock_);
    if (!fast_ && (fast_ = LZ4_createStream()) != nullptr)
    {
        int n;
        const char* p = lz4Part(data, n);
        LZ4_loadDictSlow(fast_, p, n);
    }
    return fast_;
}
const LZ4_streamHC_u* Dictionary::lz4Strong(int level)
{
    std::lock_guard<std::mutex> l(lock_);
    auto& s = strong_[level];
    if (!s && (s = LZ4_createStreamHC()) != nullptr)
    {
        int n;
        const char* p = lz4Part(data, n);
        LZ4_resetStreamHC_fast(s, level);
        LZ4_loadDictHC(s, p, n);
    }
    return s;
}

bool train(const void* samples, const std::size_t* sizes, std::size_t count, std::size_t capacity, int level, Out& dictionary, Fail& f)
{
    if (!dictionary.reserve(capacity))
        return noMemory(f);
    ZDICT_fastCover_params_t p;
    std::memset(&p, 0, sizeof p);
    p.d = 8;
    p.steps = 4;
    p.zParams.compressionLevel = level;
    const std::size_t r = ZDICT_optimizeTrainFromBuffer_fastCover(dictionary.p, capacity, samples, sizes, static_cast<unsigned>(count), &p);
    if (ZDICT_isError(r))
    {
        if (ZSTD_getErrorCode(r) == ZSTD_error_memory_allocation)
            return noMemory(f);
        return f.set(TrainingFailed, std::string("no dictionary came out (") + ZDICT_getErrorName(r) +
                                         "): it needs many samples that resemble each other, best some hundreds, together about 100 times as large as the dictionary");
    }
    dictionary.size = r;
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Looking at frames
// ---------------------------------------------------------------------------------------------------------------------

namespace
{
// Bytes of the LZ4 frame at p; 0 = cut short
std::size_t lz4Length(const std::uint8_t* p, std::size_t n, const Head& h)
{
    const bool blockChecksums = (p[4] & 16) != 0;
    std::size_t at = h.size;
    for (;;)
    {
        if (n - at < 4)
            return 0;
        const std::uint32_t block = u32(p + at) & 0x7FFFFFFFu;
        at += 4;
        const std::uint64_t more = block == 0 ? (h.checksum ? 4u : 0u) : std::uint64_t(block) + (blockChecksums ? 4u : 0u);
        if (n - at < more)
            return 0;
        at += static_cast<std::size_t>(more);
        if (block == 0)
            return at;
    }
}

// Calls each(head, where) for every frame with data in p; `each` returns the length of the frame, or 0 and fills in f.
// Returns how many frames there were, 0 = f says why
template<class F>
int walk(const std::uint8_t* p, std::size_t n, Fail& f, F each)
{
    if (n == 0)
    {
        f.set(CutShort, "there is no data");
        return 0;
    }
    int frames = 0;
    for (std::size_t at = 0; at < n;)
    {
        Head h;
        const std::size_t need = readHead(p + at, n - at, at == 0, h, f);
        if (need != 0)
        {
            if (need != kHeadBad)
                at == 0 ? early(f) : extra(f);
            return 0;
        }
        if (h.format == kSkip)
        {
            if (h.content > n - at - h.size)
            {
                early(f);
                return 0;
            }
            at += h.size + static_cast<std::size_t>(h.content);
            continue;
        }
        const std::size_t length = each(h, p + at, n - at);
        if (length == 0)
            return 0;
        at += length;
        frames++;
    }
    if (frames == 0)
        f.set(UnknownFormat, "there is no packed data in here");
    return frames;
}
} // namespace

bool inspect(const std::uint8_t* p, std::size_t n, FrameInfo& info, Fail& f)
{
    info = FrameInfo{};
    const int frames = walk(p, n, f, [&](const Head& h, const std::uint8_t* q, std::size_t left) -> std::size_t {
        std::size_t length;
        if (h.format == Zstd)
        {
            length = ZSTD_findFrameCompressedSize(q, left);
            if (ZSTD_isError(length))
            {
                zstdFail(length, f);
                return 0;
            }
        }
        else if ((length = lz4Length(q, left, h)) == 0)
        {
            early(f);
            return 0;
        }
        if (info.frames++ == 0)
        {
            info.format = h.format;
            info.checksum = h.checksum;
            info.dictionary = h.dictionary;
        }
        if (h.content == kUnknown || info.unpacked > kUnknown - h.content)
            info.known = false;
        else
            info.unpacked += h.content;
        return length;
    });
    info.packed = n;
    return frames > 0;
}

// ---------------------------------------------------------------------------------------------------------------------
// Codec
// ---------------------------------------------------------------------------------------------------------------------

Codec::~Codec()
{
    ZSTD_freeCCtx(c_);
    ZSTD_freeCCtx(packetC_);
    ZSTD_freeDCtx(d_);
    ZSTD_freeDCtx(packetD_);
    LZ4F_freeCompressionContext(lc_);
    LZ4F_freeDecompressionContext(ld_);
    LZ4_freeStream(fast_);
    LZ4_freeStreamHC(strong_);
}

bool Codec::pack(const std::uint8_t* p, std::size_t n, const PackOptions& o, Out& out, Fail& f)
{
    const std::size_t most = bound(o.format, n);
    if (most == 0)
        return f.set(TooLarge, "too much data for one call");
    if (!out.fixed && !out.reserve(out.size + most))
        return noMemory(f);
    if (o.format == Lz4)
    {
        if (!lc_ && LZ4F_isError(LZ4F_createCompressionContext(&lc_, LZ4F_VERSION)))
            return noMemory(f);
        const LZ4F_CDict* d = o.dictionary ? o.dictionary->lz4Frame() : nullptr;
        if (o.dictionary && !d)
            return noMemory(f);
        const LZ4F_preferences_t s = lz4Settings(o, n);
        const std::size_t r = LZ4F_compressFrame_usingCDict(lc_, out.p + out.size, out.room(), p, n, d, &s);
        if (LZ4F_isError(r))
            return lz4Fail(r, f);
        out.size += r;
        return true;
    }
    if (!c_ && !(c_ = ZSTD_createCCtx()))
        return noMemory(f);
    const ZSTD_CDict* d = o.dictionary ? o.dictionary->zstdPack(o.level) : nullptr;
    if (o.dictionary && !d)
        return noMemory(f);
    std::size_t r = setZstd(c_, o, d);
    if (!ZSTD_isError(r))
        r = ZSTD_compress2(c_, out.p + out.size, out.room(), p, n);
    // No pointer to the dictionary stays behind, and no mountain of memory
    ZSTD_CCtx_reset(c_, ZSTD_reset_session_and_parameters);
    if (ZSTD_sizeof_CCtx(c_) > kKeep)
    {
        ZSTD_freeCCtx(c_);
        c_ = nullptr;
    }
    if (ZSTD_isError(r))
        return zstdFail(r, f);
    out.size += r;
    return true;
}

bool Codec::unpackZstd(const std::uint8_t* p, std::size_t n, std::size_t& used, const UnpackOptions& o, Out& out, Fail& f)
{
    used = ZSTD_findFrameCompressedSize(p, n);
    if (ZSTD_isError(used))
        return zstdFail(used, f);
    if (!d_ && !(d_ = ZSTD_createDCtx()))
        return noMemory(f);
    const std::uint64_t said = ZSTD_getFrameContentSize(p, used), most = said == ZSTD_CONTENTSIZE_UNKNOWN ? ZSTD_decompressBound(p, used) : said;
    if (most == ZSTD_CONTENTSIZE_ERROR)
        return f.set(DamagedData, "the data is damaged");
    const std::uint64_t target = std::min<std::uint64_t>(most, out.fixed ? out.room() : o.limit - out.size);
    // The size that the data claims may be a lie: take memory for it only when the data looks like it could fill it
    std::uint64_t guess = out.fixed ? target : std::min<std::uint64_t>(target, std::max<std::uint64_t>(kTrust, std::uint64_t(used) * 64));
    for (;;)
    {
        if (!out.fixed && !out.reserve(out.size + static_cast<std::size_t>(guess)))
            return noMemory(f);
        ZSTD_DCtx_reset(d_, ZSTD_reset_session_and_parameters);
        if (o.dictionary)
            ZSTD_DCtx_refDDict(d_, o.dictionary->zstdUnpack());
        const std::size_t r = ZSTD_decompressDCtx(d_, out.p + out.size, static_cast<std::size_t>(guess), p, used);
        ZSTD_DCtx_reset(d_, ZSTD_reset_session_and_parameters);
        if (!ZSTD_isError(r))
        {
            out.size += r;
            return true;
        }
        if (ZSTD_getErrorCode(r) != ZSTD_error_dstSize_tooSmall)
            return zstdFail(r, f);
        if (guess < target)
        {
            guess = guess > target / 4 ? target : guess * 4;
            continue;
        }
        if (said != ZSTD_CONTENTSIZE_UNKNOWN)
            return f.set(DamagedData, "the data is damaged: it is longer than it says");
        return out.fixed ? noRoom(f) : tooLarge(o.limit, f);
    }
}

bool Codec::unpackLz4(const std::uint8_t* p, std::size_t n, std::size_t& used, const UnpackOptions& o, Out& out, Fail& f)
{
    if (!ld_ && LZ4F_isError(LZ4F_createDecompressionContext(&ld_, LZ4F_VERSION)))
        return noMemory(f);
    LZ4F_resetDecompressionContext(ld_);
    Head h;
    readHead(p, n, true, h, f);
    const std::uint64_t stop = out.fixed ? out.capacity : o.limit; // `out` never gets larger than this
    if (!out.fixed)
    {
        const std::uint64_t most = std::min<std::uint64_t>(o.limit - out.size, h.content == kUnknown ? std::uint64_t(n) * 4 : h.content);
        if (!out.reserve(out.size + static_cast<std::size_t>(std::min<std::uint64_t>(most, std::max<std::uint64_t>(kTrust, std::uint64_t(n) * 64)))))
            return noMemory(f);
    }
    const char* dictionary = nullptr;
    int dictionarySize = 0;
    if (o.dictionary)
        dictionary = lz4Part(o.dictionary->data, dictionarySize);
    used = 0;
    for (;;)
    {
        // It isn't known how much comes, or it is more than was believed
        const bool more = h.content == kUnknown || h.content > out.capacity;
        if (!out.fixed && more && out.room() < 65536 && out.capacity < stop)
            if (!out.reserve(static_cast<std::size_t>(std::min<std::uint64_t>(stop, std::max<std::uint64_t>(out.capacity + out.capacity / 2, out.size + 262144)))))
                return noMemory(f);
        std::uint8_t one;
        const std::size_t room = static_cast<std::size_t>(std::min<std::uint64_t>(out.room(), stop - out.size));
        std::size_t made = room ? room : 1, took = n - used;
        const std::size_t r = LZ4F_decompress_usingDict(ld_, room ? out.p + out.size : &one, &made, p + used, &took, dictionary, static_cast<std::size_t>(dictionarySize), nullptr);
        used += took;
        if (LZ4F_isError(r))
            return lz4Fail(r, f);
        if (!room && made)
        {
            if (h.content != kUnknown && out.size >= h.content)
                return f.set(DamagedData, "the data is damaged: it is longer than it says");
            return out.fixed ? noRoom(f) : tooLarge(o.limit, f);
        }
        if (room)
            out.size += made;
        if (r == 0)
            return true;
        if (!took && !made)
            return early(f);
    }
}

bool Codec::unpack(const std::uint8_t* p, std::size_t n, const UnpackOptions& o, Out& out, Fail& f)
{
    UnpackOptions whole = o; // counts from the start of `out`
    whole.limit = std::min<std::uint64_t>(o.limit > kUnknown - out.size ? kUnknown : o.limit + out.size, (~std::size_t{0}) / 2);
    const int frames = walk(p, n, f, [&](const Head& h, const std::uint8_t* q, std::size_t left) -> std::size_t {
        if (!acceptable(h, whole, out.size, f))
            return 0;
        if (out.fixed && h.content != kUnknown && h.content > out.room())
        {
            f.set(BufferTooSmall, "the result needs " + number(h.content) + " bytes, there is room for " + number(out.room()));
            return 0;
        }
        std::size_t used = 0;
        return (h.format == Zstd ? unpackZstd(q, left, used, whole, out, f) : unpackLz4(q, left, used, whole, out, f)) ? used : 0;
    });
    if (frames == 0 && f.code == TooLarge)
        tooLarge(o.limit, f);
    return frames > 0;
}

// ---------------------------------------------------------------------------------------------------------------------
// Packets: a byte that says how the rest is packed, then the rest
// ---------------------------------------------------------------------------------------------------------------------

namespace
{
enum PacketKind : std::uint8_t
{
    kStored = 0,
    kPacketZstd = 1, // a frame without its 4 magic bytes
    kPacketLz4 = 2   // a block
};
} // namespace

bool Codec::packPacket(const std::uint8_t* p, std::size_t n, const PackOptions& o, Out& out, Fail& f)
{
    if (n > kPacketMax)
        return f.set(TooLarge, "a packet has at most 16 MB; compress_pack takes more");
    if (!out.fixed && !out.reserve(out.size + n + 1))
        return noMemory(f);
    if (out.room() < 1)
        return noRoom(f);
    std::uint8_t* to = out.p + out.size + 1;
    const std::size_t room = std::min(out.room() - 1, n); // a result as long as the message is no gain
    std::size_t made = 0;
    std::uint8_t kind = kStored;
    if (room > 0 && o.format == Lz4)
    {
        const char* from = reinterpret_cast<const char*>(p);
        char* where = reinterpret_cast<char*>(to);
        int r;
        if (o.level >= LZ4HC_CLEVEL_MIN)
        {
            if (!strong_ && !(strong_ = LZ4_createStreamHC()))
                return noMemory(f);
            const LZ4_streamHC_t* d = o.dictionary ? o.dictionary->lz4Strong(o.level) : nullptr;
            if (o.dictionary && !d)
                return noMemory(f);
            LZ4_resetStreamHC_fast(strong_, o.level);
            if (d)
                LZ4_attach_HC_dictionary(strong_, d);
            r = LZ4_compress_HC_continue(strong_, from, where, static_cast<int>(n), static_cast<int>(room));
        }
        else
        {
            if (!fast_ && !(fast_ = LZ4_createStream()))
                return noMemory(f);
            const LZ4_stream_t* d = o.dictionary ? o.dictionary->lz4Fast() : nullptr;
            if (o.dictionary && !d)
                return noMemory(f);
            LZ4_resetStream_fast(fast_);
            if (d)
                LZ4_attach_dictionary(fast_, d);
            r = LZ4_compress_fast_continue(fast_, from, where, static_cast<int>(n), static_cast<int>(room), o.level < 0 ? 1 - o.level : 1);
        }
        made = r > 0 ? static_cast<std::size_t>(r) : 0;
        kind = kPacketLz4;
    }
    else if (room > 0)
    {
        if (!packetC_ && !(packetC_ = ZSTD_createCCtx()))
            return noMemory(f);
        if (!packetReady_ || packetLevel_ != o.level || packetCDictionary_ != o.dictionary)
        {
            packetReady_ = false;
            PackOptions q = o;
            q.checksum = false;
            const ZSTD_CDict* d = o.dictionary ? o.dictionary->zstdPack(o.level) : nullptr;
            if (o.dictionary && !d)
                return noMemory(f);
            std::size_t r = setZstd(packetC_, q, d);
            if (!ZSTD_isError(r))
                r = ZSTD_CCtx_setParameter(packetC_, ZSTD_c_format, ZSTD_f_zstd1_magicless);
            if (!ZSTD_isError(r))
                r = ZSTD_CCtx_setParameter(packetC_, ZSTD_c_contentSizeFlag, 0);
            if (!ZSTD_isError(r))
                r = ZSTD_CCtx_setParameter(packetC_, ZSTD_c_dictIDFlag, 0);
            if (ZSTD_isError(r))
                return zstdFail(r, f);
            packetCDictionary_ = o.dictionary;
            packetLevel_ = o.level;
            packetReady_ = true;
        }
        const std::size_t r = ZSTD_compress2(packetC_, to, room, p, n);
        if (ZSTD_isError(r) && ZSTD_getErrorCode(r) != ZSTD_error_dstSize_tooSmall)
        {
            packetReady_ = false;
            return zstdFail(r, f);
        }
        made = ZSTD_isError(r) ? 0 : r;
        kind = kPacketZstd;
        if (ZSTD_sizeof_CCtx(packetC_) > kKeep)
        {
            ZSTD_freeCCtx(packetC_);
            packetC_ = nullptr;
            packetReady_ = false;
        }
    }
    if (made == 0 || made >= n)
    {
        if (out.room() - 1 < n)
            return f.set(BufferTooSmall, "the result doesn't fit: a message of n bytes can need n + 1");
        if (n)
            std::memcpy(to, p, n);
        made = n;
        kind = kStored;
    }
    out.p[out.size] = kind;
    out.size += made + 1;
    return true;
}

bool Codec::unpackPacket(const std::uint8_t* p, std::size_t n, const UnpackOptions& o, Out& out, Fail& f)
{
    if (n == 0)
        return f.set(CutShort, "the packet is empty");
    const std::uint8_t kind = *p++;
    n--;
    const std::size_t room = static_cast<std::size_t>(std::min<std::uint64_t>({out.room(), o.limit, kPacketMax}));
    std::uint8_t* to = out.p + out.size;
    const auto doesntFit = [&] { return f.set(BufferTooSmall, "the message doesn't fit into " + number(room) + " bytes"); };
    if (kind == kStored)
    {
        if (n > room)
            return doesntFit();
        if (n)
            std::memcpy(to, p, n);
        out.size += n;
        return true;
    }
    if (kind == kPacketLz4)
    {
        if (n > kPacketMax * 2)
            return f.set(DamagedData, "the packet is damaged");
        const char* d = nullptr;
        int dn = 0;
        if (o.dictionary)
            d = lz4Part(o.dictionary->data, dn);
        const int r = LZ4_decompress_safe_usingDict(reinterpret_cast<const char*>(p), reinterpret_cast<char*>(to), static_cast<int>(n), static_cast<int>(room), d, dn);
        if (r == -2)
            return doesntFit();
        if (r < 0)
            return f.set(DamagedData, "the packet is damaged, or made with another dictionary");
        out.size += static_cast<std::size_t>(r);
        return true;
    }
    if (kind != kPacketZstd)
        return f.set(DamagedData, "this is no packet of compress_packet_pack");
    if (!packetD_)
    {
        if (!(packetD_ = ZSTD_createDCtx()))
            return noMemory(f);
        ZSTD_DCtx_setParameter(packetD_, ZSTD_d_format, ZSTD_f_zstd1_magicless);
        packetDDictionary_ = nullptr;
    }
    if (packetDDictionary_ != o.dictionary)
    {
        ZSTD_DCtx_refDDict(packetD_, o.dictionary ? o.dictionary->zstdUnpack() : nullptr);
        packetDDictionary_ = o.dictionary;
    }
    const std::size_t r = ZSTD_decompressDCtx(packetD_, to, room, p, n);
    if (ZSTD_isError(r))
    {
        if (ZSTD_getErrorCode(r) == ZSTD_error_dstSize_tooSmall)
            return doesntFit();
        return f.set(DamagedData, std::string("the packet is damaged, or made with another dictionary (") + ZSTD_getErrorName(r) + ")");
    }
    out.size += r;
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Packer
// ---------------------------------------------------------------------------------------------------------------------

Packer::~Packer()
{
    ZSTD_freeCCtx(c_);
    LZ4F_freeCompressionContext(lc_);
}

bool Packer::begin(const PackOptions& o, std::int64_t total, Fail& f)
{
    o_ = o;
    total_ = total;
    in_ = 0;
    started_ = false;
    if (o.format == Lz4)
        return lc_ || !LZ4F_isError(LZ4F_createCompressionContext(&lc_, LZ4F_VERSION)) || noMemory(f);
    if (!c_ && !(c_ = ZSTD_createCCtx()))
        return noMemory(f);
    const ZSTD_CDict* d = o.dictionary ? o.dictionary->zstdPack(o.level) : nullptr;
    if (o.dictionary && !d)
        return noMemory(f);
    std::size_t r = setZstd(c_, o, d);
    if (!ZSTD_isError(r) && total >= 0)
        r = ZSTD_CCtx_setPledgedSrcSize(c_, static_cast<unsigned long long>(total));
    return !ZSTD_isError(r) || zstdFail(r, f);
}

bool Packer::run(const std::uint8_t* p, std::size_t n, int directive, Out& out, Fail& f)
{
    in_ += static_cast<std::int64_t>(n);
    if (total_ >= 0 && (in_ > total_ || (directive == ZSTD_e_end && in_ != total_)))
        return f.set(InvalidArgument, "the size said at the start was " + number(static_cast<std::uint64_t>(total_)) + " bytes, but " + number(static_cast<std::uint64_t>(in_)) + " came");
    if (o_.format == Zstd)
    {
        ZSTD_inBuffer in = {p, n, 0};
        for (;;)
        {
            if (!space(out, std::min<std::size_t>(ZSTD_CStreamOutSize(), (n - in.pos) / 2 + 1024), f))
                return false;
            ZSTD_outBuffer to = {out.p + out.size, out.room(), 0};
            const std::size_t r = ZSTD_compressStream2(c_, &to, &in, static_cast<ZSTD_EndDirective>(directive));
            if (ZSTD_isError(r))
                return zstdFail(r, f);
            out.size += to.pos;
            if (directive == ZSTD_e_continue ? in.pos == in.size : r == 0)
                return true;
        }
    }
    const LZ4F_preferences_t s = lz4Settings(o_, total_ > 0 ? static_cast<std::uint64_t>(total_) : 0);
    if (!started_)
    {
        const LZ4F_CDict* d = o_.dictionary ? o_.dictionary->lz4Frame() : nullptr;
        if (o_.dictionary && !d)
            return noMemory(f);
        if (!space(out, LZ4F_HEADER_SIZE_MAX, f))
            return false;
        const std::size_t r = LZ4F_compressBegin_usingCDict(lc_, out.p + out.size, out.room(), d, &s);
        if (LZ4F_isError(r))
            return lz4Fail(r, f);
        out.size += r;
        started_ = true;
    }
    for (std::size_t at = 0; at < n;)
    {
        const std::size_t piece = std::min<std::size_t>(n - at, 262144);
        if (!space(out, LZ4F_compressBound(piece, &s), f))
            return false;
        const std::size_t r = LZ4F_compressUpdate(lc_, out.p + out.size, out.room(), p + at, piece, nullptr);
        if (LZ4F_isError(r))
            return lz4Fail(r, f);
        out.size += r;
        at += piece;
    }
    if (directive != ZSTD_e_continue)
    {
        if (!space(out, LZ4F_compressBound(0, &s), f))
            return false;
        const std::size_t r = directive == ZSTD_e_end ? LZ4F_compressEnd(lc_, out.p + out.size, out.room(), nullptr) : LZ4F_flush(lc_, out.p + out.size, out.room(), nullptr);
        if (LZ4F_isError(r))
            return lz4Fail(r, f);
        out.size += r;
    }
    return true;
}
bool Packer::write(const std::uint8_t* p, std::size_t n, Out& out, Fail& f) { return n == 0 || run(p, n, ZSTD_e_continue, out, f); }
bool Packer::flush(Out& out, Fail& f) { return run(nullptr, 0, ZSTD_e_flush, out, f); }
bool Packer::finish(Out& out, Fail& f) { return run(nullptr, 0, ZSTD_e_end, out, f); }

// ---------------------------------------------------------------------------------------------------------------------
// Unpacker
// ---------------------------------------------------------------------------------------------------------------------

Unpacker::~Unpacker()
{
    ZSTD_freeDCtx(d_);
    LZ4F_freeDecompressionContext(ld_);
}

void Unpacker::begin(const UnpackOptions& o)
{
    o_ = o;
    headSize_ = headUsed_ = 0;
    format_ = -1;
    between_ = true;
    full_ = false;
    frames_ = 0;
    total_ = 0;
    skip_ = 0;
}

bool Unpacker::startFrame(Fail& f)
{
    if (format_ == Lz4)
    {
        if (!ld_ && LZ4F_isError(LZ4F_createDecompressionContext(&ld_, LZ4F_VERSION)))
            return noMemory(f);
        LZ4F_resetDecompressionContext(ld_);
        return true;
    }
    if (!d_ && !(d_ = ZSTD_createDCtx()))
        return noMemory(f);
    ZSTD_DCtx_reset(d_, ZSTD_reset_session_and_parameters);
    // A frame names the memory that it needs: at most the limit or 8 MB, which every decoder should give, and never more
    // than 128 MB, like the program zstd
    int log = 23;
    while (log < 27 && (std::uint64_t{1} << log) < o_.limit)
        log++;
    ZSTD_DCtx_setParameter(d_, ZSTD_d_windowLogMax, log);
    if (o_.dictionary)
        ZSTD_DCtx_refDDict(d_, o_.dictionary->zstdUnpack());
    return true;
}

bool Unpacker::run(const std::uint8_t* p, std::size_t n, std::size_t& used, std::uint8_t* to, std::size_t room, std::size_t& made, Fail& f)
{
    used = made = 0;
    for (;;)
    {
        if (skip_ > 0)
        {
            const std::size_t k = static_cast<std::size_t>(std::min<std::uint64_t>(skip_, n - used));
            used += k;
            skip_ -= k;
            if (skip_ > 0)
                return true;
        }
        if (between_)
        {
            Head h;
            const std::size_t need = readHead(head_, headSize_, frames_ == 0, h, f);
            if (need == kHeadBad)
                return false;
            if (need)
            {
                const std::size_t k = std::min(need - headSize_, n - used);
                if (k == 0)
                    return true;
                std::memcpy(head_ + headSize_, p + used, k);
                headSize_ += k;
                used += k;
                continue;
            }
            if (h.format == kSkip)
            {
                skip_ = h.content;
                headSize_ = 0;
                continue;
            }
            if (!acceptable(h, o_, total_, f))
                return false;
            format_ = h.format;
            headUsed_ = 0;
            if (!startFrame(f))
                return false;
            between_ = false;
        }
        const bool fromHead = headUsed_ < headSize_;
        const std::uint8_t* in = fromHead ? head_ + headUsed_ : p + used;
        const std::size_t inSize = fromHead ? headSize_ - headUsed_ : n - used;
        // full_: the last call filled its room, so there may be more to come out without new input
        if (room == made || (inSize == 0 && !full_))
            return true;
        std::uint8_t one; // at the limit: is there really more?
        const std::size_t left = static_cast<std::size_t>(std::min<std::uint64_t>(room - made, o_.limit - total_)), space = left ? left : 1;
        std::uint8_t* where = left ? to + made : &one;
        std::size_t took, got;
        bool over;
        if (format_ == Zstd)
        {
            ZSTD_inBuffer i = {in, inSize, 0};
            ZSTD_outBuffer o = {where, space, 0};
            const std::size_t r = ZSTD_decompressStream(d_, &o, &i);
            if (ZSTD_isError(r))
                return zstdFail(r, f);
            took = i.pos;
            got = o.pos;
            over = r == 0;
        }
        else
        {
            const char* dictionary = nullptr;
            int dictionarySize = 0;
            if (o_.dictionary)
                dictionary = lz4Part(o_.dictionary->data, dictionarySize);
            took = inSize;
            got = space;
            const std::size_t r = LZ4F_decompress_usingDict(ld_, where, &got, in, &took, dictionary, static_cast<std::size_t>(dictionarySize), nullptr);
            if (LZ4F_isError(r))
                return lz4Fail(r, f);
            over = r == 0;
        }
        if (!left && got)
            return tooLarge(o_.limit, f);
        (fromHead ? headUsed_ : used) += took;
        made += got;
        total_ += got;
        full_ = got == space;
        if (over)
        {
            between_ = true;
            full_ = false;
            headSize_ = headUsed_ = 0;
            frames_++;
        }
        else if (took == 0 && got == 0)
            return true;
    }
}

bool Unpacker::ended(Fail& f) const
{
    if (complete())
        return true;
    return between_ && frames_ > 0 && headSize_ > 0 ? extra(f) : early(f);
}

} // namespace gmcompress

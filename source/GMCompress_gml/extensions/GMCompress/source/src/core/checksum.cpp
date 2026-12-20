// The copy of xxHash inside Zstandard
#include "codec.h"
#include "gmcompress_names.h"

#define XXH_NAMESPACE gmc_ZSTD_
#include "zstd/common/xxhash.h"

namespace gmcompress
{
std::uint32_t xxh32(const void* p, std::size_t n) { return XXH32(p, n, 0); }
std::uint64_t xxh64(const void* p, std::size_t n) { return XXH64(p, n, 0); }
} // namespace gmcompress

// GMCompress on HTML5: what the C++ asks of tools/web/bridge.js. Nothing on the other platforms.
#pragma once

#include <cstddef>
#include <cstdint>

#if defined(__EMSCRIPTEN__)

// The game's buffers live outside WebAssembly's memory: the bridge copies just the bytes named here
extern "C" void gmc_reading(const void* p, std::uint32_t bytes);
extern "C" void gmc_written(const void* p, std::uint32_t bytes);
inline void webReading(const void* p, std::size_t n)
{
    if (n)
        gmc_reading(p, static_cast<std::uint32_t>(n));
}
inline void webWritten(const void* p, std::size_t n)
{
    if (n)
        gmc_written(p, static_cast<std::uint32_t>(n));
}

namespace gmcompress
{
void webStart();              // once, before the first task is sent away
int webSetWorkers(int count); // returns the number in use
int webWorkers();
inline int webThreads(int) { return 0; }
} // namespace gmcompress

#else

inline void webReading(const void*, std::size_t) {}
inline void webWritten(const void*, std::size_t) {}
namespace gmcompress
{
inline void webStart() {}
inline int webWorkers() { return 0; }
inline int webThreads(int n) { return n; }
} // namespace gmcompress

#endif

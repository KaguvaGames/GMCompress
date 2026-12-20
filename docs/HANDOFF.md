# Notes for developers

## Where things are

E = `source/GMCompress_gml/extensions/GMCompress`, S = `E/source`.

| | |
|---|---|
| `S/spec.gmidl` | the functions. extgen makes `S/code_gen`, the script `GMCompress_API` and most of `E/*.yy` from it |
| `S/src/core/codec.*` | packing, unpacking, streams, messages, dictionaries. No GameMaker in it |
| `S/src/core/tasks.*` | threads, or slices on the game's thread; files |
| `S/src/native/GMCompress_native.cpp` | the functions of the spec: checks of arguments, buffers, numbers of things, callbacks |
| `S/src/web/web_remote.cpp` | HTML5: hands tasks to Web Workers and takes their answers |
| `S/third_party` | the two libraries as they come from their authors ([VERSION.txt](../source/GMCompress_gml/extensions/GMCompress/source/third_party/VERSION.txt)), and `gmcompress_names.h` |
| `tools/web` | the same C++ as WebAssembly: `build_wasm.sh` (needs emsdk), `bridge.js`, `make_web.py` -> `E/GMCompress.js` |
| `scripts/GMCompress_Tools` | the functions that make buffers and have optional arguments |
| `scripts/scr_cp_*`, `objects/obj_cp_app` | demo, benchmark and self-test. `tools/gen_demo_yy.py` makes their .yy files |
| `tools/data/make_data.py` | makes the demo's data, and the test files with the official programs |
| `tools/data/tables.py` | makes the README's tables from the self-test's logs |

## How it works

- **The limit.** `walk` in `codec.cpp` reads the headers first. Data that tells its size is refused or gets a buffer of that size; else the buffer grows piece by piece, never beyond the limit. A frame that asks for more than 128 MB of history (or the limit, if larger) is refused too.
- **Names.** Many games have another extension with Zstandard or LZ4 in it. On iOS all extensions land in one program, so every outer name gets the prefix `gmc_` from `gmcompress_names.h`, which is included before everything else. `tools/mac/make_names.sh` writes that file.
- **A task** copies its input, works in steps of 256 KB and looks for a cancel between them. The callback comes from `__compress_frame`, which a time source calls every frame.
- **Files** are written under another name (`.part`), which changes at the end.
- **Messages:** first byte 0 = not packed, else the kind; then the size if the format needs it; then a raw block without frame.
- Packing on the web is compiled with `ZSTD_NO_INLINE`: 200 KB smaller, 7 to 17 % slower, the same bytes.

## Build

| | |
|---|---|
| glue code, after a change of the spec | `tools/mac/extgen.sh` (also puts the HTML5 fixes back) |
| Windows | `tools/windows/cp_build.ps1`; with Igor and the self-test: `cp_task.ps1` |
| Linux | `tools/linux/cp_build.sh` (Ubuntu 22.04 for its older glibc) |
| macOS, with the self-test | `tools/mac/cp_run_mac.sh` |
| Android | `tools/windows/cp_android.ps1`, then `cp_apk.ps1` (`-Android` and `-Runtime` say where the tools are) |
| iOS | `tools/mac/cp_ios_build.sh`, then `cp_ios_sim.sh` |
| HTML5 | `tools/web/build_wasm.sh`, then `run_web.sh` |

Never run `gm-cli resourcetool` on the project. Igor builds a copy, never this folder.

## Test

- `SAN=1 bash tests/run.sh` (address and undefined behaviour sanitizers) and `SAN=thread`: the C++ alone.
- The demo tests itself with `GMCOMPRESS_AUTOTEST=1`, `-autotest` or `?autotest=1`, writes `gmcompress_autotest_log.txt` (last line `RESULT=PASS` or `FAIL`), a picture of each page, and 40 packed files.
- `python tests/crosscheck.py <folder> <zstd> <lz4>` gives those files to the official programs. `crosscheck.py <log> <log>` compares the checksums of two platforms, for those that can't hand over files. Browsers have other bytes for LZ4 below level 2 (32-bit: another hash in `lz4.c`), so `keep_files.js` takes the files out of the browser and the official programs check them too.

## A newer Zstandard or LZ4

Replace the files in `S/third_party`, note version and sha256 in `VERSION.txt`, run `make_names.sh`, then all tests. Results may have other bytes than before, so the cross-check between platforms needs new logs from all.

## Traps that cost time

- Zstandard undefines its own macro `ZSTD_isError`, so that one name gets its prefix in another way on Apple's systems.
- Both libraries have an `xxhash.c`. They are separate targets in CMake, or one object file replaces the other.
- extgen's C++ writes into buffers without telling GameMaker how much: `buffer_set_used_size` afterwards.
- GML reads `[$"text"]` as access to a struct. Write `[ $"text"]`.
- With an untrained dictionary, Zstandard's data has no number to name it. A wrong one is then noticed only by the checksum.

cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: the libraries Zstandard 1.6.0 and LZ4 1.11.1, unmodified (VERSION.txt names the downloads and checksums).
#  - Only the folders lib/ of both, under their BSD licences. Their programs (GPL) are not in here.
#  - OBJECT libraries whose objects go straight into our library (EXT_MAIN_TARGET): static libraries (iOS) do not absorb
#    the static libraries they link. gmcompress_names.h gives their names a prefix, so another extension's copy can't clash.
# =============================================================================

enable_language(C)
add_library(ext_third_party INTERFACE)

set(GMC_ROOT "${CMAKE_CURRENT_LIST_DIR}")
file(GLOB GMC_ZSTD "${GMC_ROOT}/zstd/common/*.c" "${GMC_ROOT}/zstd/compress/*.c" "${GMC_ROOT}/zstd/decompress/*.c" "${GMC_ROOT}/zstd/dictBuilder/*.c")
file(GLOB GMC_LZ4 "${GMC_ROOT}/lz4/*.c")
add_library(tp_zstd OBJECT ${GMC_ZSTD})
add_library(tp_lz4 OBJECT ${GMC_LZ4})
target_compile_definitions(tp_zstd PRIVATE ZSTD_DISABLE_ASM=1 XXH_NAMESPACE=gmc_ZSTD_)
target_compile_definitions(tp_lz4 PRIVATE XXH_NAMESPACE=gmc_LZ4_)
foreach(lib tp_zstd tp_lz4)
  set_target_properties(${lib} PROPERTIES POSITION_INDEPENDENT_CODE ON C_VISIBILITY_PRESET hidden C_STANDARD 11)
  target_include_directories(${lib} PRIVATE "${GMC_ROOT}/zstd" "${GMC_ROOT}/lz4")
  if(MSVC)
    target_compile_options(${lib} PRIVATE /W0 /O2 "/FI${GMC_ROOT}/gmcompress_names.h")
  else()
    target_compile_options(${lib} PRIVATE -w -O3 -include "${GMC_ROOT}/gmcompress_names.h")
  endif()
endforeach()

if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_zstd> $<TARGET_OBJECTS:tp_lz4>)
# SYSTEM: our strict build must not see warnings from the headers
target_include_directories(ext_third_party SYSTEM INTERFACE "${GMC_ROOT}" "${GMC_ROOT}/zstd" "${GMC_ROOT}/lz4")
if(UNIX AND NOT APPLE AND NOT ANDROID)
  target_link_libraries(ext_third_party INTERFACE m pthread dl)
endif()

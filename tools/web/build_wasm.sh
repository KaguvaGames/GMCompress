#!/bin/bash
# Compiles the extension to WebAssembly on the Mac (emsdk 4.0.15) and makes GMCompress.js here. From the laptop, Git Bash.
set -e
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
ssh macmini "~/tools/heavy.sh bash -s" <<'R'
set -e -o pipefail
source ~/tools/emsdk/emsdk_env.sh >/dev/null 2>&1
S=~/Github/GMCompress/source/GMCompress_gml/extensions/GMCompress/source; O=/tmp/gmcompress_wasm; rm -rf $O; mkdir -p $O; cd $O
T=$S/third_party
INC="-I$T -I$T/zstd -I$T/lz4 -I$S -I$S/src -I$S/src/native -I$S/src/core -I$S/code_gen"
F="-O2 -DNDEBUG -fno-exceptions -fvisibility=hidden -ffunction-sections -fdata-sections -ffile-prefix-map=$HOME/=/"
export INC F T
# ZSTD_NO_INLINE for the packing half: 200 KB smaller (30 KB gzipped), packs 7 to 17 % slower. The same bytes come out
printf '%s\n' $T/zstd/*/*.c $T/lz4/*.c | xargs -P 4 -I{} sh -c 'Y=; case $1 in */lz4/*) X=gmc_LZ4_;; */compress/*|*/dictBuilder/*) X=gmc_ZSTD_; Y=-DZSTD_NO_INLINE;; *) X=gmc_ZSTD_;; esac; emcc -std=gnu11 $F $Y -w -DZSTD_DISABLE_ASM=1 -DXXH_NAMESPACE=$X -include $T/gmcompress_names.h $INC -c $1 -o $(basename $(dirname $1))_$(basename $1).o' _ {}
printf '%s\n' $S/src/core/*.cpp $S/src/web/*.cpp $S/src/native/*.cpp $S/code_gen/native/*.cpp $S/code_gen/core/*.cpp \
  | xargs -P 4 -I{} sh -c 'em++ -std=c++17 $F -fno-rtti -Wall -Wextra $INC -c $1 -o $(basename $1).o' _ {}
EXPORTS=$(grep -o '__EXT_NATIVE__[A-Za-z0-9_]*' $S/code_gen/native/GMCompressInternal_exports.h | sort -u | sed 's/^/,_/' | tr -d '\n')
OURS=$(grep EMSCRIPTEN_KEEPALIVE $S/src/web/web_remote.cpp | grep -o 'gmc_[a-z_]*(' | sort -u | tr -d '(' | sed 's/^/,_/' | tr -d '\n')
em++ $F *.o -o GMCompress.wasm -sSTANDALONE_WASM --no-entry -sALLOW_MEMORY_GROWTH=1 -sMAXIMUM_MEMORY=2GB -sINITIAL_MEMORY=4MB -sSTACK_SIZE=1MB \
  -sEXPORTED_FUNCTIONS=_malloc,_free$EXPORTS$OURS -sERROR_ON_UNDEFINED_SYMBOLS=0 -sFILESYSTEM=0 -Wl,--gc-sections
ls -la GMCompress.wasm
R
mkdir -p _work/web
scp -q macmini:/tmp/gmcompress_wasm/GMCompress.wasm _work/web/
ssh macmini 'rm -rf /tmp/gmcompress_wasm'
python tools/web/make_web.py _work/web/GMCompress.wasm
python tools/web/make_web.py --yy

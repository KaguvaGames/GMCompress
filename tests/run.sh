#!/bin/bash
# Builds and runs the tests of src/core (Linux or Mac). SAN=1: with the address and undefined behaviour checks, SAN=thread: with the checks of threads. run.sh [rounds of damaged data]
set -e -o pipefail
cd "$(dirname "$0")/.."
S=source/GMCompress_gml/extensions/GMCompress/source
O=$(mktemp -d); trap 'rm -rf "$O"' EXIT
F="-O2 -g"; [ -n "$SAN" ] && F="-O1 -g -fsanitize=address,undefined -fno-sanitize-recover=undefined"; [ "$SAN" = thread ] && F="-O1 -g -fsanitize=thread"
INC="-I$S/src/core -I$S/third_party -I$S/third_party/zstd -I$S/third_party/lz4"
NAMES=$S/third_party/gmcompress_names.h
export F INC O NAMES
printf '%s\n' $S/third_party/zstd/*/*.c $S/third_party/lz4/*.c | xargs -P 4 -I{} sh -c 'case $1 in */lz4/*) X=-DXXH_NAMESPACE=gmc_LZ4_;; *) X=-DXXH_NAMESPACE=gmc_ZSTD_;; esac; clang -std=gnu11 $F -DZSTD_DISABLE_ASM=1 $X -w -include $NAMES $INC -c $1 -o $O/$(basename $(dirname $1))_$(basename $1).o' _ {}
for f in $S/src/core/*.cpp tests/core_test.cpp; do
  clang++ -std=c++17 $F -Wall -Wextra -Wshadow $INC -c $f -o $O/$(basename $f).o
done
clang++ $F $O/*.o -o $O/core_test -lpthread
mkdir "$O/files"; "$O/core_test" ${1:-4000} "$O/files"; ls "$O/files" | grep part && { echo "FAIL: a .part file was left"; exit 1; }; true

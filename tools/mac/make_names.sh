#!/bin/bash
# From the laptop: writes third_party/gmcompress_names.h, which gives every global name of Zstandard and LZ4 the prefix gmc_.
# On iOS all extensions of a game end in one program: another one may hold its own copy of these libraries. Run it after an update.
set -e
cd "$(dirname "$0")/../.."
S=source/GMCompress_gml/extensions/GMCompress/source/third_party
tar cf - $S | ssh macmini 'rm -rf /tmp/gmc_names && mkdir /tmp/gmc_names && tar xf - -C /tmp/gmc_names'
ssh macmini "~/tools/heavy.sh bash -s" > /tmp/gmc_names.txt <<R
cd /tmp/gmc_names/$S; mkdir o
for a in arm64 x86_64; do
for f in zstd/*/*.c lz4/*.c; do
  case \$f in lz4/*) X=LZ4_;; *) X=ZSTD_;; esac
  xcrun clang -arch \$a -std=gnu11 -O1 -w -DZSTD_DISABLE_ASM=1 -DXXH_NAMESPACE=\$X -Izstd -Ilz4 -c \$f -o o/\$a\_\$(echo \$f | tr / _).o
done; done
xcrun nm -gjU o/*.o | grep '^_' | sed 's/^_//' | sort -u
rm -rf /tmp/gmc_names
R
{
  echo '// Made by tools/mac/make_names.sh: every global name of Zstandard and LZ4 gets a prefix, so that another extension'
  echo '// with its own copy of them cannot clash with ours in one program (iOS). Included before every file that uses them.'
  echo '#pragma once'
  # names that the libraries make themselves out of XXH_NAMESPACE get their prefix there
  grep -v '_XXH\|^ZSTD_isError$' /tmp/gmc_names.txt | sed 's/.*/#define & gmc_&/'
  cat <<'T'
#if defined(__APPLE__)
// Zstandard undefines this one itself: its name changes in the object file
#if defined(__cplusplus)
extern "C" unsigned ZSTD_isError(__SIZE_TYPE__ code) __asm__("_gmc_ZSTD_isError");
#else
unsigned ZSTD_isError(__SIZE_TYPE__ code) __asm__("_gmc_ZSTD_isError");
#endif
#endif
T
} > $S/gmcompress_names.h
wc -l $S/gmcompress_names.h; grep '_XXH' /tmp/gmc_names.txt | head -50; rm /tmp/gmc_names.txt

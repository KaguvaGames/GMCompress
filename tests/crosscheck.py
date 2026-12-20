"""Gives the files that the self-test packed to the official programs:
    python tests/crosscheck.py <folder with gmcompress_autotest_*> <zstd.exe> <lz4.exe>
or only compares their checksums with those of another platform that was checked so (for browsers and phones):
    python tests/crosscheck.py <log of one platform> <log of another>"""
import pathlib, re, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
DATA = ROOT / 'source/GMCompress_gml/datafiles'


def outgoing(log):
    """name -> size and checksum, from the lines "  out <name> <size> <xxh64>\""""
    return {m[1]: (m[2], m[3]) for m in re.finditer(r'out (gmcompress_autotest_\S+) (\d+) ([0-9a-f]{16})', pathlib.Path(log).read_text(encoding='utf-8', errors='replace'))}


def with_programs(folder, zstd, lz4):
    run = lambda *a: subprocess.run([str(x) for x in a], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    wanted = {n: run(zstd, '-d', '-c', DATA / f'compress_demo/{n}.zst').stdout for n in ('save', 'tiles', 'pixels', 'messages')}
    files = sorted([*pathlib.Path(folder).glob('gmcompress_autotest_*.zst'), *pathlib.Path(folder).glob('gmcompress_autotest_*.lz4')])
    bad = 0
    for f in files:
        data = wanted[f.name.split('_')[2].split('.')[0]]
        words = ['-D', DATA / 'compress_test/messages.dict'] if '_dict' in f.name else []
        r = run(zstd if f.suffix == '.zst' else lz4, '-d', '-c', *words, f)
        good = r.returncode == 0 and r.stdout == data and len(data) > 0
        bad += not good
        if not good:
            print('BAD', f.name, r.returncode, len(r.stdout), len(data), r.stderr[:200])
    print(f'{len(files)} files, {bad} bad')
    return bad == 0 and len(files) == 40


def same(a, b):
    a, b = outgoing(a), outgoing(b)
    different = [n for n in a if a[n] != b.get(n)]
    print(f'{len(a)} and {len(b)} files, {len(different)} different', different[:5])
    return len(a) == len(b) == 40 and not different


if __name__ == '__main__':
    sys.exit(0 if (with_programs if len(sys.argv) == 4 else same)(*sys.argv[1:]) else 1)

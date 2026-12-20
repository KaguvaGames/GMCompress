"""Turns the "bench" and "call" lines of the self-test's logs into the README's tables.
   python tools/data/tables.py "Windows, i7-7700HQ=<log>" "macOS, M1=<log>" ..."""
import re
import sys

ROWS = ["buffer_compress", "LZ4", "LZ4 level 9", "Zstandard 1", "Zstandard 3", "Zstandard 9", "Zstandard 19", "Zstandard 3 + dictionary", "LZ4 + dictionary"]
BIG = ["Save (JSON)", "Tile map", "Pixels"]
SMALL = ["Binary messages", "JSON messages"]
logs = []
for a in sys.argv[1:]:
    name, path = a.split("=", 1)
    bench, call = {}, {}
    for line in open(path, encoding="utf-8", errors="replace"):
        m = re.search(r"bench \| (.+?) \| (.+?) \| (\d+) of (\d+) bytes \| ([\d.]+) % \| pack ([\d.]+) us \| unpack ([\d.]+) us", line)
        if m:
            bench[m[1], m[2]] = (int(m[3]), int(m[4]), float(m[6]), float(m[7]))
        m = re.search(r"call \| (.+?) \| ([\d.]+) us", line)
        if m:
            call[m[1]] = float(m[2])
    logs.append((name, bench, call))


def ms(us):
    v = us / 1000
    return f"{v:.0f}" if v >= 100 else f"{v:.1f}" if v >= 10 else f"{v:.2f}"


first = logs[0][1]
for key in first:
    for name, bench, _ in logs:
        if key in bench and bench[key][:2] != first[key][:2]:
            print(f"!! {name}: {key} has another size: {bench[key][0]} and {first[key][0]}", file=sys.stderr)

print("**Packed size** (part of the raw size, smaller is better)\n")
print("| |" + "".join(f" {d}<br>{first[d, 'LZ4'][1]:,} bytes |" for d in BIG + SMALL))
print("|---|" + "---:|" * 5)
for r in ROWS:
    print(f"| {r} |" + "".join(f" {100 * first[d, r][0] / first[d, r][1]:.1f} % |" if (d, r) in first else " |" for d in BIG + SMALL))
print("\n**Time to pack / unpack**, in milliseconds\n")
for name, bench, _ in logs:
    print(f"| {name} |" + "".join(f" {d} |" for d in BIG))
    print("|---|" + "---:|" * 3)
    for r in ROWS[:7]:
        print(f"| {r} |" + "".join(f" {ms(bench[d, r][2])} / {ms(bench[d, r][3])} |" for d in BIG))
    print()
print("**Time to pack / unpack one message**, in microseconds (JSON, 56 bytes on average)\n")
print("| |" + "".join(f" {n} |" for n, _, _ in logs))
print("|---|" + "---:|" * len(logs))
for r in ["buffer_compress", "LZ4", "Zstandard 3 + dictionary", "LZ4 + dictionary"]:
    print(f"| {r} |" + "".join(f" {b['JSON messages', r][2]:.1f} / {b['JSON messages', r][3]:.1f} |" for _, b, _ in logs))
print("\n**What one call costs**, in microseconds, with 32 bytes\n")
print("| |" + "".join(f" {n} |" for n, _, _ in logs))
print("|---|" + "---:|" * len(logs))
for c in logs[0][2]:
    print(f"| `{c.split(',')[0].replace('()', '')}`{' ' + c.split(', ')[2] if c.count(',') > 1 else ''} |" + "".join(f" {l.get(c, 0):.2f} |" for _, _, l in logs))

"""Makes the demo's data (source/GMCompress_gml/datafiles) with the official programs, so that the self-test unpacks files that
GMCompress did not write:
    python tools/data/make_data.py <zstd.exe 1.6.0> <lz4.exe 1.11.1> <a picture, for the pixels>
The data itself is made here, always the same: a save game as JSON, a tile map, network messages, pixels."""
import json, math, pathlib, random, shutil, struct, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
DATA = ROOT / 'source/GMCompress_gml/datafiles'
WORK = ROOT / '_work/data'
M = (1 << 64) - 1


def xxh64(b):
    """Written from the specification: independent of the copy inside the extension"""
    p1, p2, p3, p4, p5 = 0x9E3779B185EBCA87, 0xC2B2AE3D27D4EB4F, 0x165667B19E3779F9, 0x85EBCA77C2B2AE63, 0x27D4EB2F165667C5
    rot = lambda x, r: ((x << r) | (x >> (64 - r))) & M
    mix = lambda a, x: rot((a + x * p2) & M, 31) * p1 & M
    n, i = len(b), 0
    if n >= 32:
        v = [(p1 + p2) & M, p2, 0, (-p1) & M]
        for words in struct.iter_unpack('<4Q', b[:n // 32 * 32]):
            v = [mix(a, x) for a, x in zip(v, words)]
        i = n // 32 * 32
        h = (rot(v[0], 1) + rot(v[1], 7) + rot(v[2], 12) + rot(v[3], 18)) & M
        for a in v:
            h = ((h ^ mix(0, a)) * p1 + p4) & M
    else:
        h = p5
    h = (h + n) & M
    while i + 8 <= n:
        h = (rot(h ^ mix(0, struct.unpack_from('<Q', b, i)[0]), 27) * p1 + p4) & M
        i += 8
    if i + 4 <= n:
        h = (rot(h ^ struct.unpack_from('<I', b, i)[0] * p1 & M, 23) * p2 + p3) & M
        i += 4
    for c in b[i:]:
        h = rot(h ^ c * p5 & M, 11) * p1 & M
    h = (h ^ h >> 33) * p2 & M
    h = (h ^ h >> 29) * p3 & M
    return f'{h ^ h >> 32:016x}'


def save_game():
    r = random.Random(1)
    kinds = ['iron_sword', 'oak_shield', 'health_potion', 'mana_potion', 'leather_boots', 'silver_ring', 'torch', 'rope', 'old_map', 'ruby']
    towns = ['Harbour', 'Old Mill', 'Frost Gate', 'Ember Cave', 'Green Hollow', 'Sunken Temple']
    people = []
    for i in range(900):
        people.append({'id': 100000 + i, 'name': r.choice(['Anna', 'Bruno', 'Chen', 'Dalia', 'Emil', 'Fatima', 'Goran', 'Hana']) + f' {r.randrange(99)}',
                       'x': round(r.uniform(0, 8000), 2), 'y': round(r.uniform(0, 8000), 2), 'hp': r.randrange(1, 100), 'level': r.randrange(1, 40), 'town': r.choice(towns),
                       'state': r.choice(['idle', 'walking', 'sleeping', 'trading']), 'friendly': r.random() < 0.8,
                       'items': [{'kind': r.choice(kinds), 'count': r.randrange(1, 9), 'wear': round(r.random(), 3)} for _ in range(r.randrange(5))]})
    return json.dumps({'version': 7, 'seed': 881234, 'played_seconds': 48211.25, 'player': {'name': 'Player', 'gold': 1822, 'x': 4120.5, 'y': 903.25}, 'people': people,
                       'quests': [{'id': f'quest_{i:03}', 'done': r.random() < 0.5, 'stage': r.randrange(6)} for i in range(200)]}, separators=(',', ':')).encode()


def tile_map(n=512):
    """One u32 for each cell, as tilemap_get gives: ground by height, with its edges, plants and paths"""
    r = random.Random(2)
    waves = [(r.uniform(.01, .09), r.uniform(.01, .09), r.uniform(0, 6)) for _ in range(9)]
    h = [[sum(math.sin(x * a + y * b + c) for a, b, c in waves) for x in range(n + 1)] for y in range(n + 1)]
    ground = lambda v: 0 if v < -1.5 else 1 if v < -.8 else 2 if v < 2 else 3
    out = bytearray()
    for y in range(n):
        for x in range(n):
            g = ground(h[y][x])
            t = g * 16 + (ground(h[y][x + 1]) != g) + 2 * (ground(h[y + 1][x]) != g)
            if t == 32 and r.random() < .12:
                t = 64 + r.randrange(12)
            if g == 2 and (x % 97 == 40 or y % 113 == 60):
                t = 80
            out += struct.pack('<I', t | (r.randrange(2) << 28 if t == 32 and r.random() < .1 else 0))
    return bytes(out)


def messages(count=3000):
    """What a small action game sends: positions of 12 players 20 times a second, and now and then an event as JSON"""
    r = random.Random(3)
    p = [[r.uniform(200, 1800), r.uniform(200, 1000), r.uniform(0, 360), 100, 0] for _ in range(12)]
    out = []
    for tick in range(count):
        if r.random() < .15:
            a, b = r.randrange(12), r.randrange(12)
            e = r.choice([{'type': 'hit', 'from': a, 'to': b, 'damage': r.randrange(5, 30), 'weapon': r.choice(['rifle', 'pistol', 'axe'])},
                          {'type': 'pickup', 'player': a, 'item': r.choice(['ammo', 'medkit', 'shield']), 'x': round(p[a][0]), 'y': round(p[a][1])},
                          {'type': 'chat', 'player': a, 'text': r.choice(['good game', 'help at the bridge', 'nice shot', 'follow me'])}])
            out.append(json.dumps(e, separators=(',', ':')).encode())
            continue
        m = struct.pack('<BIB', 2, 70000 + tick, 12)
        for i, q in enumerate(p):
            if r.random() < .05:
                q[4] = r.choice([0, 0, 1, 2, 3])
            q[2] = (q[2] + r.uniform(-9, 9)) % 360
            speed = [0, 4, 7, 2][q[4]]
            q[0] = min(1980, max(20, q[0] + math.cos(math.radians(q[2])) * speed))
            q[1] = min(1180, max(20, q[1] + math.sin(math.radians(q[2])) * speed))
            m += struct.pack('<BHHHBB', i, round(q[0] * 8), round(q[1] * 8), round(q[2] * 10), q[3], q[4])
        out.append(m)
    return out


def main(zstd, lz4, picture):
    from PIL import Image
    for d in (WORK, DATA / 'compress_test', DATA / 'compress_demo'):
        shutil.rmtree(d, ignore_errors=True)
        d.mkdir(parents=True)
    image = Image.open(picture).convert('RGBA')
    image = image.resize((640, 360), Image.LANCZOS)
    all_messages = messages()
    half = len(all_messages) // 2  # a dictionary learns from the first half, the second half measures it
    data = {'save.json': save_game(), 'tiles.bin': tile_map(), 'pixels.bin': image.tobytes(), 'messages.bin': b''.join(all_messages),
            'sizes.bin': b''.join(struct.pack('<H', len(m)) for m in all_messages), 'small.txt': 'Ñandú, 猫, smørrebrød and GameMaker.\n'.encode() * 3, 'zeros.bin': bytes(30_000_000)}
    for name, b in data.items():
        (WORK / name).write_bytes(b)

    def run(program, *args, stdin=None):
        return subprocess.run([program, *map(str, args)], input=stdin, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, check=True).stdout
    for name in ['save.json', 'tiles.bin', 'pixels.bin', 'messages.bin', 'sizes.bin']:
        run(zstd, '-q', '-19', WORK / name, '-o', DATA / 'compress_demo' / (name.split('.')[0] + '.zst'))

    samples = WORK / 'samples'
    samples.mkdir()
    for i, m in enumerate(all_messages[:half]):
        (samples / f'{i:05}').write_bytes(m)
    words = DATA / 'compress_test/messages.dict'
    run(zstd, '-q', '--train', '-r', samples, '--maxdict=8192', '--dictID=20261220', '-o', words)
    raw = WORK / 'raw.dict'  # not trained: just a piece of typical data
    raw.write_bytes(data['save.json'][:6000])
    (DATA / 'compress_test/raw.dict').write_bytes(raw.read_bytes())
    tests = []

    def test(name, source, packed, dictionary=''):
        (DATA / 'compress_test' / name).write_bytes(packed)
        b = data[source] if isinstance(source, str) else source
        tests.append({'file': name, 'bytes': len(b), 'xxh64': xxh64(b), 'dictionary': dictionary})
    part = data['save.json'][1500:5200]  # something that the raw dictionary has
    (WORK / 'part.json').write_bytes(part)
    j, t, s = WORK / 'save.json', WORK / 'tiles.bin', WORK / 'small.txt'
    test('zstd_1.zst', 'save.json', run(zstd, '-1', '-c', j))
    test('zstd_fast.zst', 'save.json', run(zstd, '--fast=7', '-c', j))
    test('zstd_22.zst', 'save.json', run(zstd, '--ultra', '-22', '-c', j))
    test('zstd_no_check.zst', 'save.json', run(zstd, '--no-check', '-c', j))
    test('zstd_no_size.zst', 'save.json', run(zstd, '-c', stdin=data['save.json']))
    test('zstd_long.zst', 'tiles.bin', run(zstd, '--long=27', '-9', '-c', t))
    test('zstd_threads.zst', 'tiles.bin', run(zstd, '-T4', '-B100000', '-c', t))
    test('zstd_zeros.zst', 'zeros.bin', run(zstd, '-c', WORK / 'zeros.bin'))
    test('zstd_dictionary.zst', all_messages[half], run(zstd, '-D', words, '-c', stdin=all_messages[half]), 'messages.dict')
    test('zstd_raw_dictionary.zst', part, run(zstd, '-D', raw, '-c', WORK / 'part.json'), 'raw.dict')
    test('lz4_1.lz4', 'save.json', run(lz4, '-1', '-c', j))
    test('lz4_12.lz4', 'save.json', run(lz4, '-12', '-c', j))
    test('lz4_fast.lz4', 'save.json', run(lz4, '--fast=5', '-c', j))
    test('lz4_all_checks.lz4', 'save.json', run(lz4, '-BX', '-B4', '-BI', '--content-size', '-c', j))
    test('lz4_linked.lz4', 'tiles.bin', run(lz4, '-BD', '-B7', '-9', '-c', t))
    test('lz4_no_check.lz4', 'save.json', run(lz4, '--no-frame-crc', '-c', j))
    test('lz4_dictionary.lz4', part, run(lz4, '-D', raw, '-c', WORK / 'part.json'), 'raw.dict')
    two = run(zstd, '-c', s) + run(lz4, '-c', s)
    test('both.bin', data['small.txt'] * 2, two)
    (DATA / 'compress_test/tests.json').write_text(json.dumps(tests, indent=1), newline='\n')
    (DATA / 'compress_test/lz4_legacy.lz4').write_bytes(run(lz4, '-l', '-c', s))  # LZ4's old format: not supported
    for d in ('compress_demo', 'compress_test'):
        print(d, sum(f.stat().st_size for f in (DATA / d).iterdir()), 'bytes')
    for name, b in data.items():
        print(name, len(b), xxh64(b))


if __name__ == '__main__':
    assert xxh64(b'') == 'ef46db3751d8e999' and xxh64(b'abc') == '44bc2cf5ad770999'
    main(*sys.argv[1:])

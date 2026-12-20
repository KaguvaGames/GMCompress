// Tests src/core alone, without GameMaker. tests/run.sh builds and runs it (SAN=1: with the address and undefined behaviour checks)
#include "codec.h"
#include "tasks.h"

#include <algorithm>
#include <cstdio>
#include <cstring>
#include <string>
#include <vector>

using namespace gmcompress;
using Bytes = std::vector<std::uint8_t>;

static int gPass = 0, gFail = 0;
static void check(bool ok, const std::string& what)
{
    ok ? gPass++ : gFail++;
    if (!ok)
        std::printf("FAIL %s\n", what.c_str());
}

static std::uint32_t gSeed = 12345;
static std::uint32_t rnd()
{
    gSeed ^= gSeed << 13;
    gSeed ^= gSeed >> 17;
    return gSeed ^= gSeed << 5;
}

static Bytes text(std::size_t n)
{
    static const char* words[] = {"\"name\":", "\"hp\":100,", "\"x\":", "sword", "shield", "{", "}", ",", "12.5", "potion"};
    Bytes b;
    while (b.size() < n)
    {
        const char* w = words[rnd() % 10];
        b.insert(b.end(), w, w + std::strlen(w));
    }
    b.resize(n);
    return b;
}
static Bytes noise(std::size_t n)
{
    Bytes b(n);
    for (auto& x : b)
        x = static_cast<std::uint8_t>(rnd());
    return b;
}
static Bytes message(int i)
{
    char t[160];
    const int n = std::snprintf(t, sizeof t, "{\"type\":\"move\",\"player\":%d,\"x\":%d,\"y\":%d,\"hp\":%d,\"state\":\"%s\"}", i % 16, int(rnd() % 2000), int(rnd() % 1200), int(rnd() % 100), rnd() % 2 ? "run" : "idle");
    return Bytes(t, t + n);
}
static bool same(const Out& o, const Bytes& b) { return o.size == b.size() && (b.empty() || std::memcmp(o.p, b.data(), b.size()) == 0); }
static Bytes bytes(const Out& o) { return Bytes(o.p, o.p + o.size); }

static Bytes pack(Codec& c, const Bytes& b, const PackOptions& o)
{
    Out out;
    Fail f;
    check(c.pack(b.data(), b.size(), o, out, f), "pack: " + f.message);
    check(out.size <= bound(o.format, b.size()), "bound");
    return bytes(out);
}
static int unpack(Codec& c, const Bytes& z, std::uint64_t limit, const DictionaryPtr& d, Out& out)
{
    Fail f;
    UnpackOptions o;
    o.limit = limit;
    o.dictionary = d;
    const bool ok = c.unpack(z.data(), z.size(), o, out, f);
    check(ok == (f.code == Ok) && ok == f.message.empty(), "ok and code agree");
    return f.code;
}
// Unpacks through the stream, with pieces of random sizes
static int stream(const Bytes& z, std::uint64_t limit, const DictionaryPtr& d, Bytes& out, std::size_t in, std::size_t room)
{
    Unpacker u;
    UnpackOptions o;
    o.limit = limit;
    o.dictionary = d;
    u.begin(o);
    Fail f;
    Bytes to(room);
    std::size_t at = 0;
    for (;;)
    {
        // an own copy with the exact size, so that the address checker sees a read past the end
        const std::size_t n = std::min<std::size_t>(z.size() - at, 1 + rnd() % in);
        Bytes piece(z.begin() + static_cast<std::ptrdiff_t>(at), z.begin() + static_cast<std::ptrdiff_t>(at + n));
        std::size_t used, made;
        if (!u.run(piece.data(), n, used, to.data(), room, made, f))
            return f.code;
        at += used;
        out.insert(out.end(), to.begin(), to.begin() + static_cast<std::ptrdiff_t>(made));
        if (out.size() > limit)
            check(false, "stream went over the limit");
        if (used == 0 && made == 0 && at == z.size())
            break;
        if (used == 0 && made == 0 && n > 0)
        {
            check(false, "stream stands still");
            return 99;
        }
    }
    u.ended(f);
    return f.code;
}

static void roundTrips()
{
    Codec c;
    const std::vector<std::pair<std::string, Bytes>> data = {
        {"empty", {}}, {"one", {7}}, {"seven", noise(7)}, {"text 1k", text(1000)}, {"text 300k", text(300000)}, {"text 3M", text(3000000)}, {"noise 200k", noise(200000)}, {"zeros 5M", Bytes(5000000)}};
    for (const auto& d : data)
        for (int format = 0; format < 2; format++)
            for (int level : {-100, -5, 0, 1, 3, 9, 12, 19, 22})
            {
                if (level > levelMax(format) || (level > 12 && d.second.size() > 1000000))
                    continue;
                const std::string name = d.first + " f" + std::to_string(format) + " l" + std::to_string(level);
                PackOptions o;
                o.format = format;
                o.level = level;
                o.checksum = level != 9;
                const Bytes z = pack(c, d.second, o);
                Out out;
                check(unpack(c, z, d.second.size(), nullptr, out) == Ok && same(out, d.second), name + " round trip, exact limit");
                FrameInfo info;
                Fail f;
                check(inspect(z.data(), z.size(), info, f) && info.format == format && info.frames == 1 && info.packed == z.size() && info.checksum == o.checksum, name + " info");
                // LZ4 can't write the size 0: its frame then doesn't say one
                check(info.known ? info.unpacked == d.second.size() : format == Lz4 && d.second.empty(), name + " size");
                if (!d.second.empty())
                {
                    Out small;
                    check(unpack(c, z, d.second.size() - 1, nullptr, small) == TooLarge, name + " limit");
                    Bytes room(d.second.size());
                    Out fixed(room.data(), room.size());
                    check(unpack(c, z, ~std::uint64_t{0}, nullptr, fixed) == Ok && room == d.second, name + " into memory");
                    Out tight(room.data(), room.size() - 1);
                    check(unpack(c, z, ~std::uint64_t{0}, nullptr, tight) == BufferTooSmall, name + " into too little memory");
                }
                if (level == 3 || level == -5 || level == 12)
                {
                    Bytes s;
                    check(stream(z, d.second.size(), nullptr, s, 70000, 50000) == Ok && s == d.second, name + " unpack stream");
                    Packer p;
                    for (int known = 0; known < 2; known++)
                    {
                        Out zs;
                        Fail g;
                        bool ok = p.begin(o, known ? static_cast<std::int64_t>(d.second.size()) : -1, g);
                        for (std::size_t at = 0; ok && at < d.second.size();)
                        {
                            const std::size_t n = std::min<std::size_t>(d.second.size() - at, 1 + rnd() % 400000);
                            ok = p.write(d.second.data() + at, n, zs, g);
                            at += n;
                            if (ok && rnd() % 8 == 0)
                                ok = p.flush(zs, g);
                        }
                        ok = ok && p.finish(zs, g);
                        check(ok, name + " pack stream " + g.message);
                        Out back;
                        check(unpack(c, bytes(zs), d.second.size(), nullptr, back) == Ok && same(back, d.second), name + " pack stream round trip");
                        Bytes t;
                        check(stream(bytes(zs), d.second.size(), nullptr, t, 5000, 9000) == Ok && t == d.second, name + " stream to stream");
                        if (!d.second.empty())
                        {
                            t.clear();
                            check(stream(bytes(zs), d.second.size() - 1, nullptr, t, 5000, 9000) == TooLarge, name + " stream limit");
                        }
                    }
                }
            }
}

static void frames()
{
    Codec c;
    const Bytes a = text(5000), b = text(40000);
    PackOptions z, l;
    l.format = Lz4;
    l.level = 0;
    Bytes all = pack(c, a, z);
    const Bytes lz = pack(c, b, l), skip = {0x50, 0x2A, 0x4D, 0x18, 5, 0, 0, 0, 1, 2, 3, 4, 5};
    all.insert(all.end(), skip.begin(), skip.end());
    all.insert(all.end(), lz.begin(), lz.end());
    Bytes want = a;
    want.insert(want.end(), b.begin(), b.end());
    Out out;
    check(unpack(c, all, 45000, nullptr, out) == Ok && same(out, want), "two formats and a skipped frame");
    Out no;
    check(unpack(c, all, 44999, nullptr, no) == TooLarge, "the limit counts all frames");
    Bytes s;
    check(stream(all, 45000, nullptr, s, 3, 1000) == Ok && s == want, "stream of them");
    s.clear();
    check(stream(all, 44999, nullptr, s, 300, 1000) == TooLarge, "stream of them, limit");
    FrameInfo info;
    Fail f;
    check(inspect(all.data(), all.size(), info, f) && info.frames == 2 && info.unpacked == 45000 && info.known, "info of them");
    all.push_back(0);
    Out t;
    check(unpack(c, all, 99999, nullptr, t) == DamagedData, "a byte too many");
    s.clear();
    check(stream(all, 99999, nullptr, s, 300, 1000) == DamagedData, "stream with a byte too many");
    all.insert(all.end(), {1, 2, 3, 4, 5, 6});
    Out t2;
    check(unpack(c, all, 99999, nullptr, t2) == DamagedData, "bytes too many");
    Out e;
    check(unpack(c, skip, 10, nullptr, e) == UnknownFormat, "only a skipped frame");
    check(unpack(c, {}, 10, nullptr, e) == CutShort, "nothing");
    check(unpack(c, {0x78, 0x9C, 1, 2, 3, 4, 5}, 10, nullptr, e) == UnknownFormat, "zlib");
    check(unpack(c, {1, 2, 3, 4, 5, 6, 7}, 10, nullptr, e) == UnknownFormat, "something else");
}

// A frame that claims 4 GB, or a small one that unpacks to a lot
static void bombs()
{
    Codec c;
    Bytes lie = {0x28, 0xB5, 0x2F, 0xFD, 0xE0, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0};
    Out a;
    check(unpack(c, lie, 256 << 20, nullptr, a) == TooLarge && a.capacity == 0, "a size that is a lie, over the limit");
    Out b;
    const int code = unpack(c, lie, ~std::uint64_t{0}, nullptr, b);
    check((code == DamagedData || code == CutShort || code == TooLarge) && b.capacity <= (64u << 20), "a size that is a lie takes little memory");
    const Bytes zeros(200 << 20);
    for (int format = 0; format < 2; format++)
    {
        PackOptions o;
        o.format = format;
        o.level = 1;
        Packer p;
        Out z;
        Fail f;
        check(p.begin(o, -1, f) && p.write(zeros.data(), zeros.size(), z, f) && p.finish(z, f), "bomb");
        Out out;
        check(unpack(c, bytes(z), 1 << 20, nullptr, out) == TooLarge, "bomb stopped");
        check(out.capacity <= (4u << 20), "bomb took " + std::to_string(out.capacity));
        Out full;
        check(unpack(c, bytes(z), zeros.size(), nullptr, full) == Ok && full.size == zeros.size(), "a big one that is allowed");
    }
}

static void dictionaries()
{
    Codec c;
    Bytes samples;
    std::vector<std::size_t> sizes;
    for (int i = 0; i < 2000; i++)
    {
        const Bytes m = message(i);
        samples.insert(samples.end(), m.begin(), m.end());
        sizes.push_back(m.size());
    }
    Fail f;
    Out raw;
    check(train(samples.data(), sizes.data(), sizes.size(), 4096, 3, raw, f), "train " + f.message);
    DictionaryPtr d = Dictionary::create(raw.p, raw.size, f);
    check(d && d->trained && d->id != 0, "trained dictionary");
    const Bytes own = text(2000);
    DictionaryPtr e = Dictionary::create(own.data(), own.size(), f);
    check(e && !e->trained && e->id != 0 && e->id != d->id, "own dictionary");
    Out few;
    check(!train(samples.data(), sizes.data(), 2, 4096, 3, few, f) && f.code == TrainingFailed, "two samples are too few");
    f = Fail{};
    check(!Dictionary::create(own.data(), 7, f) && f.code == InvalidArgument, "7 bytes are too few");
    f = Fail{};
    Bytes broken(raw.p, raw.p + raw.size);
    for (std::size_t i = 8; i < 60; i++)
        broken[i] = 0xFF;
    check(!Dictionary::create(broken.data(), broken.size(), f) && f.code == DamagedData, "broken dictionary");
    for (const DictionaryPtr& use : {d, e})
        for (int format = 0; format < 2; format++)
            for (int level : {-3, 1, 3, 9, 12})
            {
                const std::string name = std::string(use == d ? "trained" : "own") + " f" + std::to_string(format) + " l" + std::to_string(level);
                PackOptions o;
                o.format = format;
                o.level = level;
                o.dictionary = use;
                std::size_t with = 0, without = 0, packets = 0;
                for (int i = 0; i < 60; i++)
                {
                    const Bytes m = message(i);
                    const Bytes z = pack(c, m, o);
                    with += z.size();
                    PackOptions p = o;
                    p.dictionary = nullptr;
                    without += pack(c, m, p).size();
                    Out out;
                    check(unpack(c, z, 1000, use, out) == Ok && same(out, m), name + " round trip");
                    Bytes s;
                    check(stream(z, 1000, use, s, 20, 30) == Ok && s == m, name + " stream");
                    Out t;
                    const int none = unpack(c, z, 1000, nullptr, t);
                    Out t2;
                    const int other = unpack(c, z, 1000, use == d ? e : d, t2);
                    if (use == d || format == Lz4)
                    {
                        check(none == WrongDictionary, name + " without it: " + std::to_string(none));
                        check(other == WrongDictionary, name + " with another");
                    }
                    else // Zstandard can't name a dictionary that wasn't trained: only the checksum tells
                    {
                        check(none == DamagedData || (none == Ok && same(t, m)), name + " without it: " + std::to_string(none));
                        check(other == DamagedData || (other == Ok && same(t2, m)), name + " with another: " + std::to_string(other));
                    }
                    // packets
                    Bytes zp(m.size() + 1), back(m.size());
                    Out po(zp.data(), zp.size());
                    Fail g;
                    check(c.packPacket(m.data(), m.size(), o, po, g), name + " packet " + g.message);
                    packets += po.size;
                    UnpackOptions u;
                    u.limit = 100000;
                    u.dictionary = use;
                    Out bo(back.data(), back.size());
                    check(c.unpackPacket(zp.data(), po.size, u, bo, g) && same(bo, m), name + " packet back " + g.message);
                }
                if (use == d)
                    check(with < without && packets < with, name + " helps: " + std::to_string(with) + " of " + std::to_string(without) + ", packets " + std::to_string(packets));
            }
    // a message that can't get smaller
    for (int format = 0; format < 2; format++)
        for (std::size_t n : {0, 1, 2, 30, 1400})
        {
            PackOptions o;
            o.format = format;
            const Bytes m = noise(n);
            Bytes z(n + 1), back(n + 1);
            Out a(z.data(), z.size()), b(back.data(), n);
            Fail g;
            UnpackOptions u;
            u.limit = 100000;
            check(c.packPacket(m.data(), n, o, a, g) && a.size <= n + 1 && c.unpackPacket(z.data(), a.size, u, b, g) && same(b, m), "noise packet " + std::to_string(n) + " " + g.message);
            if (n)
            {
                Out tight(z.data(), n);
                check(!c.packPacket(m.data(), n, o, tight, g) && g.code == BufferTooSmall, "noise packet, too little room");
            }
        }
}

// Changed and cut data: an error or a wrong result, never a crash, and with a checksum never a wrong result
static void damage(int rounds)
{
    Codec c;
    const Bytes b = text(6000), m = message(3);
    Fail f;
    const Bytes own = text(500);
    const DictionaryPtr d = Dictionary::create(own.data(), own.size(), f);
    for (int format = 0; format < 2; format++)
    {
        PackOptions o;
        o.format = format;
        const Bytes good = pack(c, b, o);
        for (std::size_t n = 0; n < good.size(); n++)
        {
            const Bytes cut(good.begin(), good.begin() + static_cast<std::ptrdiff_t>(n));
            Out out;
            check(unpack(c, cut, 100000, nullptr, out) == CutShort, "cut at " + std::to_string(n));
            if (n % 7 == 0)
            {
                Bytes s;
                check(stream(cut, 100000, nullptr, s, 500, 700) == CutShort, "stream cut at " + std::to_string(n));
            }
        }
        int wrong = 0, codes = 0;
        for (int i = 0; i < rounds; i++)
        {
            Bytes z = good;
            for (int k = 1 + static_cast<int>(rnd() % 3); k > 0; k--)
                z[rnd() % z.size()] ^= static_cast<std::uint8_t>(1 + rnd() % 255);
            if (rnd() % 4 == 0)
                z.resize(rnd() % z.size());
            Out out;
            const int code = unpack(c, z, 100000, i % 3 ? nullptr : d, out);
            wrong += code == Ok && !same(out, b) ? 1 : 0;
            codes |= 1 << -code;
            Bytes s;
            stream(z, 100000, i % 3 ? nullptr : d, s, 900, 2000);
            FrameInfo info;
            Fail g;
            inspect(z.data(), z.size(), info, g);
        }
        check(wrong == 0, std::to_string(wrong) + " damaged ones went unnoticed");
        std::printf("format %d: error codes seen 0x%x\n", format, static_cast<unsigned>(codes));
        // packets have no checksum: only no crash, and nothing outside the room
        o.dictionary = d;
        Bytes z(m.size() + 1);
        Out po(z.data(), z.size());
        check(c.packPacket(m.data(), m.size(), o, po, f), "packet");
        for (int i = 0; i < rounds; i++)
        {
            Bytes y(z.begin(), z.begin() + static_cast<std::ptrdiff_t>(po.size));
            y[rnd() % y.size()] ^= static_cast<std::uint8_t>(1 + rnd() % 255);
            if (rnd() % 3 == 0)
                y.resize(1 + rnd() % y.size());
            Bytes back(64 + rnd() % 200);
            Out bo(back.data(), back.size());
            UnpackOptions u;
            u.limit = 100000;
            u.dictionary = d;
            Fail g;
            c.unpackPacket(y.data(), y.size(), u, bo, g);
        }
    }
    for (int i = 0; i < rounds; i++) // noise after the right first bytes
    {
        Bytes z = noise(4 + rnd() % 300);
        const std::uint32_t magic = i % 2 ? 0xFD2FB528u : 0x184D2204u;
        std::memcpy(z.data(), &magic, 4);
        if (i % 2 == 0 && z.size() > 4)
            z[4] = static_cast<std::uint8_t>(0x40 | (z[4] & 0x3D));
        Out out;
        unpack(c, z, 1 << 20, nullptr, out);
        Bytes s;
        stream(z, 1 << 20, nullptr, s, 100, 3000);
    }
}

static void various()
{
    check(xxh32("", 0) == 0x02CC5D05u && xxh64("", 0) == 0xEF46DB3751D8E999ull, "checksum of nothing");
    check(xxh32("abc", 3) == 0x32D153FFu && xxh64("abc", 3) == 0x44BC2CF5AD770999ull, "checksum of abc");
    Fail f;
    check(!levelOk(0, 23, f) && !levelOk(1, 13, f) && !levelOk(0, -101, f) && !levelOk(2, 1, f) && levelOk(0, 22, f), "levels");
    Packer p;
    Out z;
    PackOptions o;
    check(p.begin(o, 10, f), "begin");
    const Bytes b = text(20);
    check(!p.write(b.data(), 20, z, f) && f.code == InvalidArgument, "more than said");
    for (int format = 0; format < 2; format++)
    {
        o.format = format;
        check(p.begin(o, 30, f) && p.write(b.data(), 20, z, f), "begin again");
        check(!p.finish(z, f) && f.code == InvalidArgument, "less than said");
    }
}

static bool saveFile(const std::string& name, const Bytes& b)
{
    std::FILE* f = std::fopen(name.c_str(), "wb");
    if (!f)
        return false;
    const bool ok = b.empty() || std::fwrite(b.data(), 1, b.size(), f) == b.size();
    return std::fclose(f) == 0 && ok;
}
static Bytes loadFile(const std::string& name, bool& there)
{
    Bytes b;
    std::FILE* f = std::fopen(name.c_str(), "rb");
    there = f != nullptr;
    if (!f)
        return b;
    for (int c; (c = std::fgetc(f)) != EOF;)
        b.push_back(static_cast<std::uint8_t>(c));
    std::fclose(f);
    return b;
}
static void finish(Tasks& t, const TaskPtr& k)
{
    for (int i = 0; i < 200000 && !k->ended(); i++)
        t.wait(k, 100);
    t.frame(1);
}

static void background(int threads, const std::string& dir)
{
    Tasks t;
    t.setThreads(threads);
    const std::string name = "tasks with " + std::to_string(threads) + " threads: ";
    const Bytes b = text(3000000);
    for (int format = 0; format < 2; format++)
    {
        int calls = 0;
        Status last = Status::None;
        const auto tell = [&](std::uint64_t, Status s, const std::string&) {
            calls++;
            last = s;
        };
        Spec s;
        s.pack.format = format;
        s.input.append(b.data(), b.size());
        const TaskPtr p = t.submit(std::move(s), tell);
        finish(t, p);
        check(calls == 1 && last == Status::Done && p->result.bytesOut < p->result.bytesIn && p->progress == 1.0f, name + "pack");
        Spec u;
        u.kind = Kind::Unpack;
        u.unpack.limit = b.size();
        u.input.append(p->result.data.p, p->result.data.size);
        const TaskPtr q = t.submit(std::move(u), nullptr);
        finish(t, q);
        check(q->state() == Status::Done && same(q->result.data, b) && q->result.data.capacity < b.size() + 100000, name + "unpack " + q->result.fail.message);
        Spec v;
        v.kind = Kind::Unpack;
        v.unpack.limit = b.size() - 1;
        v.input.append(p->result.data.p, p->result.data.size);
        const TaskPtr w = t.submit(std::move(v), tell);
        finish(t, w);
        check(calls == 2 && last == Status::Failed && w->result.fail.code == TooLarge && w->result.data.size == 0, name + "limit");
        // files
        const std::string a = dir + "/a.bin", z = dir + "/a.packed", c = dir + "/c.bin";
        check(saveFile(a, b), "save");
        std::remove(z.c_str());
        std::remove(c.c_str());
        Spec f;
        f.kind = Kind::FilePack;
        f.pack.format = format;
        f.from = a;
        f.to = z;
        const TaskPtr fp = t.submit(std::move(f), nullptr);
        Spec g;
        g.kind = Kind::FileUnpack;
        g.unpack.limit = b.size();
        g.from = z; // not there yet: it has to wait for the first one
        g.to = c;
        const TaskPtr fu = t.submit(std::move(g), nullptr);
        finish(t, fu);
        bool there;
        check(fp->state() == Status::Done && fu->state() == Status::Done && loadFile(c, there) == b, name + "files " + fu->result.fail.message);
        Bytes zb = loadFile(z, there);
        Codec codec;
        Out back;
        check(unpack(codec, zb, b.size(), nullptr, back) == Ok && same(back, b), name + "file in memory");
        // damaged: the file that was there stays
        zb[zb.size() / 2] ^= 0x55;
        saveFile(z, zb);
        Spec h;
        h.kind = Kind::FileUnpack;
        h.unpack.limit = b.size();
        h.from = z;
        h.to = c;
        const TaskPtr fd = t.submit(std::move(h), nullptr);
        finish(t, fd);
        check(fd->state() == Status::Failed && fd->result.fail.code == DamagedData && loadFile(c, there) == b, name + "damaged file " + fd->result.fail.message);
        Spec m;
        m.kind = Kind::FilePack;
        m.from = dir + "/nothing";
        m.to = c;
        const TaskPtr fn = t.submit(std::move(m), nullptr);
        finish(t, fn);
        check(fn->result.fail.code == FileNotFound && loadFile(c, there) == b, name + "no such file");
        Spec o;
        o.kind = Kind::FilePack;
        o.from = a;
        o.to = dir + "/no/such/folder";
        const TaskPtr ff = t.submit(std::move(o), nullptr);
        finish(t, ff);
        check(ff->result.fail.code == FileFailed, name + "no such folder");
    }
    // cancel and destroy at every stage
    int calls = 0;
    std::vector<TaskPtr> many;
    for (int i = 0; i < 60; i++)
    {
        Spec s;
        s.pack.level = i % 5 == 0 ? 12 : 1;
        s.input.append(b.data(), 400000);
        many.push_back(t.submit(std::move(s), [&](std::uint64_t, Status, const std::string&) { calls++; }));
        if (i % 3 == 1)
            t.cancel(many[rnd() % many.size()]);
        if (i % 7 == 1)
            t.frame(1);
    }
    for (int i = 0; i < 10; i++)
        t.destroy(many[static_cast<std::size_t>(50 + i)]);
    for (auto& k : many)
        finish(t, k);
    check(calls >= 50 && calls <= 60, name + "each callback once: " + std::to_string(calls));
    check(std::all_of(many.begin(), many.end(), [](const TaskPtr& k) { return k->state() == Status::Done || k->state() == Status::Cancelled; }), name + "done or cancelled");
    // the end of the game: files are finished, the rest is dropped
    for (int i = 0; i < 4; i++)
    {
        Spec f;
        f.kind = Kind::FilePack;
        f.pack.level = 5;
        f.from = dir + "/a.bin";
        f.to = dir + "/end" + std::to_string(i);
        t.submit(std::move(f), nullptr);
        Spec s;
        s.pack.level = 19;
        s.input.append(b.data(), b.size());
        t.submit(std::move(s), nullptr);
    }
    t.shutdown(60000);
    check(t.count() == 0, name + "empty after the end");
    for (int i = 0; i < 4; i++)
    {
        bool there;
        Codec codec;
        Out back;
        check(unpack(codec, loadFile(dir + "/end" + std::to_string(i), there), b.size(), nullptr, back) == Ok && same(back, b), name + "file at the end");
    }
    Spec s;
    s.input.append(b.data(), b.size());
    const TaskPtr again = t.submit(std::move(s), nullptr);
    finish(t, again);
    check(again->state() == Status::Done, name + "works again after the end");
}

int main(int argc, char** argv)
{
    const int rounds = argc > 1 ? std::atoi(argv[1]) : 4000;
    std::printf("zstd %s, lz4 %s\n", libraryVersion(Zstd), libraryVersion(Lz4));
    various();
    roundTrips();
    frames();
    bombs();
    dictionaries();
    damage(rounds);
    const std::string dir = argc > 2 ? argv[2] : ".";
    background(0, dir);
    background(1, dir);
    background(3, dir);
    background(-1, dir);
    std::printf("%d passed, %d failed\n", gPass, gFail);
    return gFail ? 1 : 0;
}

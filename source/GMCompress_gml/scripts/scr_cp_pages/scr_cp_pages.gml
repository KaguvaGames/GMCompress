// The demo's pages. Each has title, step(seconds), draw() and clean()

/// 12.3 KB
function demo_bytes(_n)
{
    if (_n < 1000) return $"{round(_n)} bytes";
    if (_n < 1000000) return string_format(_n / 1000, 1, 1) + " KB";
    return string_format(_n / 1000000, 1, 2) + " MB";
}
/// 0.34 ms
function demo_ms(_us) { return _us < 1000 ? $"{round(_us)} us" : string_format(_us / 1000, 1, _us < 10000 ? 2 : 1) + " ms"; }

// ---------------------------------------------------------------------------------------------------------------- measuring

/// The ways to pack that are compared. buffer_compress is GameMaker's own
function bench_ways()
{
    return [
        { name: "buffer_compress", own: true, format: 0, level: 0 },
        { name: "LZ4", own: false, format: CompressFormat.Lz4, level: 0 },
        { name: "LZ4 level 9", own: false, format: CompressFormat.Lz4, level: 9 },
        { name: "Zstandard -5", own: false, format: CompressFormat.Zstd, level: -5 },
        { name: "Zstandard 1", own: false, format: CompressFormat.Zstd, level: 1 },
        { name: "Zstandard 3", own: false, format: CompressFormat.Zstd, level: 3 },
        { name: "Zstandard 9", own: false, format: CompressFormat.Zstd, level: 9 },
        { name: "Zstandard 19", own: false, format: CompressFormat.Zstd, level: 19 }];
}
/// The shortest of several tries, in microseconds. Both ways make a new buffer each time, as a game would
/// _ms: how long to try, at most
function bench_one(_way, _b, _size, _ms)
{
    var _r = { bytes: 0, pack: infinity, unpack: infinity, good: true }, _began = get_timer(), _hash = compress_checksum(_b, 0, _size);
    for (var _try = 0; _try < 25 && (_try < 2 || get_timer() - _began < _ms * 1000); _try++)
    {
        var _t = get_timer();
        var _p = _way.own ? buffer_compress(_b, 0, _size) : compress_pack(_b, 0, _size, _way.format, _way.level);
        _r.pack = min(_r.pack, get_timer() - _t);
        _t = get_timer();
        var _u = _way.own ? buffer_decompress(_p) : compress_unpack(_p);
        _r.unpack = min(_r.unpack, get_timer() - _t);
        _r.bytes = buffer_get_size(_p);
        if (_try == 0) _r.good = compress_checksum(_u, 0, _size) == _hash;
        buffer_delete(_u);
        buffer_delete(_p);
    }
    return _r;
}
/// Small messages one by one. Returns the bytes of all, and microseconds for each
function bench_messages(_way, _m, _count, _words)
{
    var _p = buffer_create(2000, buffer_fixed, 1), _out = buffer_create(2000, buffer_fixed, 1), _r = { bytes: 0, pack: 0, unpack: 0, raw: 0, good: true }, _best_pack = infinity, _best_unpack = infinity;
    repeat (3)
    {
        var _at = 0, _pack = 0, _unpack = 0;
        _r.bytes = 0;
        _r.raw = 0;
        for (var _i = 0; _i < _count; _i++)
        {
            var _size = _m.list[_i], _t = get_timer();
            if (_way.own)
            {
                var _z = buffer_compress(_m.buffer, _at, _size), _t2 = get_timer();
                var _u = buffer_decompress(_z);
                _unpack += get_timer() - _t2;
                _pack += _t2 - _t;
                _r.bytes += buffer_get_size(_z);
                buffer_delete(_z);
                buffer_delete(_u);
            }
            else
            {
                var _n = compress_packet_pack(_m.buffer, _at, _size, _p, 0, _way.format, _way.level, _words), _t2 = get_timer();
                var _got = compress_packet_unpack(_p, 0, _n, _out, 0, _words);
                _unpack += get_timer() - _t2;
                _pack += _t2 - _t;
                _r.bytes += _n;
                if (_got != _size) _r.good = false;
            }
            _r.raw += _size;
            _at += _size;
        }
        _best_pack = min(_best_pack, _pack / _count);
        _best_unpack = min(_best_unpack, _unpack / _count);
    }
    _r.pack = _best_pack;
    _r.unpack = _best_unpack;
    buffer_delete(_p);
    buffer_delete(_out);
    return _r;
}
/// Microseconds of one call
function bench_call(_f, _count)
{
    var _best = infinity;
    repeat (3)
    {
        var _t = get_timer();
        repeat (_count) _f();
        _best = min(_best, (get_timer() - _t) / _count);
    }
    return _best;
}

/// Size and time of every way on four kinds of data. In the self-test it also writes them to the log
function DemoComparePage(_log = false) constructor
{
    title = "Size and speed";
    log = _log;
    names = ["save", "tiles", "pixels", "", ""];
    labels = ["Save (JSON)", "Tile map", "Pixels", "Binary messages", "JSON messages"];
    ways = bench_ways();
    results = [[], [], [], [], []];
    chosen = 0;
    data = -1;
    done = false;
    rest = 0;
    raws = [0, 0, 0, 0, 0];
    half = undefined;
    half_of = -1;
    words = 0;

    /// The next measurement: one in a frame, so that the page goes on
    static step = function(_dt)
    {
        if (rest > 0)
        {
            rest--;
            return;
        }
        rest = 1;
        var _d = chosen;
        if (array_length(results[_d]) >= array_length(ways) + (_d >= 3 ? 2 : 0))
        {
            if (!log) return;
            if (_d == 4 || done)
            {
                if (!done) calls();
                done = true;
                chosen = 0; // for the picture
                return;
            }
            pick(_d + 1);
            return;
        }
        if (_d >= 3) measure_messages(_d);
        else measure_data(_d);
    };
    static measure_data = function(_d)
    {
        if (data < 0) data = cp_data(names[_d]);
        raws[_d] = buffer_get_size(data);
        var _w = ways[array_length(results[_d])];
        var _r = bench_one(_w, data, raws[_d], 250);
        _r.name = _w.name;
        add(_d, _r);
    };
    static measure_messages = function(_d)
    {
        if (half_of != _d)
        {
            if (half != undefined) buffer_delete(half.buffer);
            half = cp_half(1, _d - 3);
            half_of = _d;
        }
        if (words == 0)
        {
            var _f = cp_load("compress_test/messages.dict");
            words = compress_dictionary_load(_f);
            buffer_delete(_f);
        }
        var _k = array_length(results[_d]), _n = array_length(ways), _w = _k < _n ? ways[_k] : ways[_k == _n ? 5 : 1], _r;
        _r = bench_messages(_w, half, min(600, array_length(half.list)), _k < _n ? 0 : words);
        _r.name = _w.name + (_k < _n ? "" : " + dictionary");
        raws[_d] = _r.raw;
        add(_d, _r);
    };
    static add = function(_d, _r)
    {
        array_push(results[_d], _r);
        if (log) cp_ok(_r.good, $"{labels[_d]}, {_r.name}: the same bytes");
        if (log) cp_log($"  bench | {labels[_d]} | {_r.name} | {_r.bytes} of {raws[_d]} bytes | {string_format(_r.bytes * 100 / raws[_d], 1, 1)} % | pack {string_format(_r.pack, 1, 2)} us | unpack {string_format(_r.unpack, 1, 2)} us");
    };
    /// What one call costs, beside GameMaker's own
    static calls = function()
    {
        var _small = cp_noise(32), _z = compress_pack(_small, 0, 32), _c = { small: _small, packed: _z, own: buffer_compress(_small, 0, 32), space: buffer_create(200, buffer_fixed, 1), n: 0 };
        _c.n = compress_packet_pack(_small, 0, 32, _c.space, 0, CompressFormat.Lz4);
        var _list = [
            ["compress_get_limit()", function() { compress_get_limit(); }],
            ["buffer_compress, 32 bytes", function() { buffer_delete(buffer_compress(small, 0, 32)); }],
            ["buffer_decompress, 32 bytes", function() { buffer_delete(buffer_decompress(own)); }],
            ["compress_pack, 32 bytes, Zstandard", function() { buffer_delete(compress_pack(small, 0, 32)); }],
            ["compress_pack, 32 bytes, LZ4", function() { buffer_delete(compress_pack(small, 0, 32, CompressFormat.Lz4)); }],
            ["compress_unpack, 32 bytes, Zstandard", function() { buffer_delete(compress_unpack(packed)); }],
            ["compress_packet_pack, 32 bytes, LZ4", function() { compress_packet_pack(small, 0, 32, space, 0, CompressFormat.Lz4); }],
            ["compress_packet_unpack, 32 bytes, LZ4", function() { compress_packet_unpack(space, 0, n, small, 0); }]];
        for (var _i = 0; _i < array_length(_list); _i++) cp_log($"  call | {_list[_i][0]} | {string_format(bench_call(method(_c, _list[_i][1]), 1000), 1, 2)} us");
        buffer_delete(_c.small);
        buffer_delete(_c.packed);
        buffer_delete(_c.own);
        buffer_delete(_c.space);
    };
    static pick = function(_d)
    {
        if (data >= 0) buffer_delete(data);
        data = -1;
        chosen = _d;
        rest = 3;
    };
    static draw = function()
    {
        for (var _i = 0; _i < 5; _i++) if (demo_button(40 + _i * 242, 74, 232, 52, labels[_i], chosen == _i, 24) && !log) pick(_i);
        var _r = results[chosen], _most = 1, _slow_pack = 1, _slow_unpack = 1, _each = chosen >= 3;
        for (var _i = 0; _i < array_length(_r); _i++)
        {
            _most = max(_most, _r[_i].bytes);
            _slow_pack = max(_slow_pack, _r[_i].pack);
            _slow_unpack = max(_slow_unpack, _r[_i].unpack);
        }
        demo_text(330, 140, $"Packed size (of {demo_bytes(raws[chosen])})", DEMO_COOL, 24);
        demo_text(680, 140, _each ? "Pack one message" : "Time to pack", DEMO_HOT, 24);
        demo_text(980, 140, _each ? "Unpack one message" : "Time to unpack", DEMO_GOOD, 24);
        for (var _i = 0; _i < array_length(_r); _i++)
        {
            var _y = 178 + _i * 45;
            demo_round(40, _y, 1200, 40, _i == 0 ? #2b2b3a : DEMO_PANEL, 10);
            demo_text(54, _y + 4, _r[_i].name, _i == 0 ? DEMO_HOT : c_white, 22);
            bar(330, _y, 210, _r[_i].bytes / max(_most, 1), DEMO_COOL, demo_bytes(_r[_i].bytes));
            bar(680, _y, 170, sqrt(_r[_i].pack / _slow_pack), DEMO_HOT, _each ? string_format(_r[_i].pack, 1, 1) + " us" : demo_ms(_r[_i].pack));
            bar(980, _y, 140, sqrt(_r[_i].unpack / _slow_unpack), DEMO_GOOD, _each ? string_format(_r[_i].unpack, 1, 1) + " us" : demo_ms(_r[_i].unpack));
        }
        demo_text(640, 636, "Shorter bars are better. Time bars show the square root, so that the fast ones can still be seen.", DEMO_SOFT, 20, fa_center);
        demo_text(640, 666, _each ? "Messages of a small action game, each packed on its own. The dictionary learned from other messages of the same game." : "The best of several tries on this device, buffers made and deleted as a game would.", DEMO_SOFT, 20, fa_center);
    };
    static bar = function(_x, _y, _w, _part, _color, _text)
    {
        demo_round(_x, _y + 11, max(6, _w * clamp(_part, 0, 1)), 18, _color, 6);
        demo_text(_x + max(6, _w * clamp(_part, 0, 1)) + 10, _y + 5, _text, DEMO_TEXT, 21);
    };
    static clean = function()
    {
        if (data >= 0) buffer_delete(data);
        if (half != undefined) buffer_delete(half.buffer);
        if (words > 0) compress_dictionary_destroy(words);
    };
}

// ------------------------------------------------------------------------------------------------------------ live messages

/// Two sides of a game: the left one sends its state 20 times a second, the right one shows what arrives
function DemoMessagesPage() constructor
{
    title = "Network messages";
    players = [];
    for (var _i = 0; _i < 12; _i++) array_push(players, { x: 60 + (_i mod 4) * 150, y: 60 + (_i div 4) * 110, angle: _i * 71, turn: 0 });
    raw = buffer_create(2000, buffer_fixed, 1);
    wire = buffer_create(2000, buffer_fixed, 1);
    there = buffer_create(2000, buffer_fixed, 1);
    shown = []; // what the other side knows: [x, y, angle] of each player
    json = 1; // 1 or 0: it is also an index, and a browser has no index "true"
    mode = 2;
    tick = 0;
    left = 0;
    sizes = [];
    words = [0, 0]; // for binary and for JSON
    modes = ["No packing", "buffer_compress", "Zstandard + dictionary", "LZ4 + dictionary"];

    static move = function(_dt)
    {
        for (var _i = 0; _i < 12; _i++)
        {
            var _p = players[_i];
            _p.turn = clamp(_p.turn + random_range(-300, 300) * _dt, -120, 120);
            _p.angle = (_p.angle + _p.turn * _dt + 360) mod 360;
            _p.x += lengthdir_x(90 * _dt, _p.angle);
            _p.y += lengthdir_y(90 * _dt, _p.angle);
            if (_p.x < 16 || _p.x > 564 || _p.y < 16 || _p.y > 364) _p.angle = point_direction(_p.x, _p.y, 290, 190);
            _p.x = clamp(_p.x, 16, 564);
            _p.y = clamp(_p.y, 16, 364);
        }
    };
    /// The state of the game, as bytes or as JSON. Returns the size
    static message = function(_json)
    {
        tick++;
        buffer_seek(raw, buffer_seek_start, 0);
        if (_json)
        {
            var _text = $"\{\"type\":\"state\",\"tick\":{tick},\"players\":[";
            for (var _i = 0; _i < 12; _i++) _text += $"{_i > 0 ? "," : ""}\{\"id\":{_i},\"x\":{round(players[_i].x)},\"y\":{round(players[_i].y)},\"angle\":{round(players[_i].angle)},\"health\":100\}";
            buffer_write(raw, buffer_text, _text + "]}");
            return buffer_tell(raw);
        }
        buffer_write(raw, buffer_u8, 2);
        buffer_write(raw, buffer_u32, tick);
        buffer_write(raw, buffer_u8, 12);
        for (var _i = 0; _i < 12; _i++)
        {
            var _p = players[_i];
            buffer_write(raw, buffer_u8, _i);
            buffer_write(raw, buffer_u16, round(_p.x * 8));
            buffer_write(raw, buffer_u16, round(_p.y * 8));
            buffer_write(raw, buffer_u16, round(_p.angle * 10));
            buffer_write(raw, buffer_u8, 100);
            buffer_write(raw, buffer_u8, 0);
        }
        return buffer_tell(raw);
    };
    /// Plays some minutes of the game and learns from its messages, as you would while you develop
    static train = function(_json)
    {
        var _samples = buffer_create(400000, buffer_fixed, 1), _list = [], _at = 0;
        repeat (500)
        {
            move(0.3);
            var _n = message(_json);
            buffer_copy(raw, 0, _n, _samples, _at);
            array_push(_list, _n);
            _at += _n;
        }
        words[_json] = compress_dictionary_train(_samples, _list, 4096);
        buffer_delete(_samples);
    };
    train(0);
    train(1);
    tick = 0;

    static step = function(_dt)
    {
        move(_dt);
        left -= _dt;
        if (left > 0) return;
        left = max(left + 0.05, 0);
        send();
    };
    static send = function()
    {
        var _n = message(json), _z = buffer_compress(raw, 0, _n), _d = words[json];
        var _last = [_n, buffer_get_size(_z), 0, 0];
        buffer_delete(_z);
        _last[3] = compress_packet_pack(raw, 0, _n, wire, 0, CompressFormat.Lz4, undefined, _d);
        if (mode == 3) compress_packet_unpack(wire, 0, _last[3], there, 0, _d);
        _last[2] = compress_packet_pack(raw, 0, _n, wire, 0, CompressFormat.Zstd, undefined, _d);
        if (mode != 3) compress_packet_unpack(wire, 0, _last[2], there, 0, _d);
        array_push(sizes, _last);
        if (array_length(sizes) > 120) array_delete(sizes, 0, 1);
        // the other side only uses the bytes in "there"
        buffer_seek(there, buffer_seek_start, 0);
        shown = [];
        if (json)
        {
            var _text = "";
            buffer_poke(there, _n, buffer_u8, 0); // the end of the text
            _text = json_parse(buffer_read(there, buffer_string));
            for (var _i = 0; _i < 12; _i++) array_push(shown, [_text.players[_i].x, _text.players[_i].y, _text.players[_i].angle]);
        }
        else for (var _i = 0; _i < 12; _i++) array_push(shown, [buffer_peek(there, 7 + _i * 9, buffer_u16) / 8, buffer_peek(there, 9 + _i * 9, buffer_u16) / 8, buffer_peek(there, 11 + _i * 9, buffer_u16) / 10]);
    };
    static field = function(_x, _y, _from_wire)
    {
        demo_round(_x, _y, 580, 380, DEMO_PANEL, 16);
        for (var _i = 0; _i < 12; _i++)
        {
            var _px = players[_i].x, _py = players[_i].y, _angle = players[_i].angle;
            if (_from_wire)
            {
                _px = shown[_i][0];
                _py = shown[_i][1];
                _angle = shown[_i][2];
            }
            demo_dot(_x + _px, _y + _py, 14, demo_color(_i));
            draw_line_width_color(_x + _px, _y + _py, _x + _px + lengthdir_x(22, _angle), _y + _py + lengthdir_y(22, _angle), 4, c_white, c_white);
        }
    };
    static draw = function()
    {
        demo_text(40, 66, "The server: 12 players, 20 messages a second", DEMO_TEXT, 24);
        demo_text(660, 66, "The other side, from the unpacked bytes", DEMO_TEXT, 24);
        field(40, 102, false);
        if (array_length(shown) > 0) field(660, 102, true);
        var _sum = [0, 0, 0, 0], _n = array_length(sizes);
        for (var _i = 0; _i < _n; _i++) for (var _k = 0; _k < 4; _k++) _sum[_k] += sizes[_i][_k];
        for (var _k = 0; _k < 4; _k++)
        {
            var _x = 40 + _k * 303, _each = _n > 0 ? _sum[_k] / _n : 0;
            if (demo_button(_x, 500, 291, 52, modes[_k], mode == _k, 23)) mode = _k;
            demo_text(_x + 145, 562, $"{round(_each)} bytes a message", _k == mode ? c_white : DEMO_SOFT, 26, fa_center);
            demo_text(_x + 145, 598, demo_bytes(_each * 20) + " a second", DEMO_SOFT, 22, fa_center);
            var _part = _n > 0 ? _sum[_k] / _sum[0] : 0;
            demo_round(_x, 636, 291, 14, DEMO_LINE, 6);
            demo_round(_x, 636, max(8, min(291, 291 * _part)), 14, _k < 2 ? DEMO_HOT : DEMO_GOOD, 6);
        }
        if (demo_button(1010, 8, 110, 50, "JSON", json, 22) && !json) change();
        if (demo_button(1130, 8, 110, 50, "Binary", !json, 22) && json) change();
        demo_text(640, 668, "The dictionary learned from 500 other messages when this page opened, and both sides have it.", DEMO_SOFT, 21, fa_center);
    };
    static change = function()
    {
        json = 1 - json;
        sizes = [];
        send();
    };
    static clean = function()
    {
        compress_dictionary_destroy(words[0]);
        compress_dictionary_destroy(words[1]);
        buffer_delete(raw);
        buffer_delete(wire);
        buffer_delete(there);
    };
}

// ------------------------------------------------------------------------------------------------------- in the background

function DemoBackgroundPage() constructor
{
    title = "Packing in the background";
    big = -1;
    level = 9;
    task = 0;
    began = 0;
    packed = -1;
    told = "Press a button: the wheel shows whether the game goes on.";
    color = DEMO_SOFT;
    frames = [];
    started = 0;
    angle = 0;

    /// 12.6 MB of pixels that don't repeat: the picture, turned and drawn in many sizes
    static build = function()
    {
        var _pixels = cp_data("pixels"), _small = surface_create(640, 360), _s = surface_create(2048, 1536);
        buffer_set_surface(_pixels, _small, 0);
        buffer_delete(_pixels);
        surface_set_target(_s);
        draw_clear(DEMO_BACK);
        for (var _i = 0; _i < 60; _i++) draw_surface_ext(_small, (_i * 677) mod 2048, (_i * 431) mod 1536, 0.6 + (_i mod 7) * 0.13, 0.6 + (_i mod 5) * 0.17, _i * 41, demo_color(_i, 255), 1);
        surface_reset_target();
        big = buffer_create(2048 * 1536 * 4, buffer_fixed, 1);
        buffer_get_surface(big, _s, 0);
        surface_free(_s);
        surface_free(_small);
    };
    static step = function(_dt)
    {
        if (big < 0)
        {
            build();
            return;
        }
        angle -= 180 * _dt;
        started++;
        if (started < 5) return; // the frames that opened the page
        array_push(frames, delta_time / 1000);
        if (array_length(frames) > 240) array_delete(frames, 0, 1);
    };
    static go = function(_background)
    {
        if (big < 0) return;
        if (packed >= 0) buffer_delete(packed);
        packed = -1;
        began = get_timer();
        if (!_background)
        {
            packed = compress_pack(big, 0, -1, CompressFormat.Zstd, level);
            told = $"At once: {demo_bytes(buffer_get_size(packed))} of {demo_bytes(buffer_get_size(big))} in {demo_ms(get_timer() - began)}, and the game stood still for so long.";
            color = DEMO_BAD;
            return;
        }
        task = compress_pack_async(big, 0, -1, method(self, function(_r)
        {
            task = 0;
            packed = _r.buffer;
            told = _r.success ? $"In the background: {demo_bytes(_r.bytes_out)} of {demo_bytes(buffer_get_size(big))} in {demo_ms(get_timer() - began)}, while the game went on." : $"Stopped: {_r.message}. Nothing is left behind.";
            color = _r.success ? DEMO_GOOD : DEMO_HOT;
        }), CompressFormat.Zstd, level);
        told = $"Packing {demo_bytes(buffer_get_size(big))} with level {level}...";
        color = DEMO_TEXT;
    };
    static draw = function()
    {
        // the wheel
        for (var _i = 0; _i < 12; _i++) demo_dot(240 + lengthdir_x(110, angle + _i * 30), 270 + lengthdir_y(110, angle + _i * 30), 8 + _i, demo_color(_i));
        demo_text(240, 420, $"{fps} frames a second", DEMO_TEXT, 26, fa_center);
        // the length of the last frames
        demo_round(460, 110, 780, 300, DEMO_PANEL, 16);
        demo_text(480, 118, "How long each frame took", DEMO_SOFT, 22);
        var _most = 0;
        for (var _i = 0; _i < array_length(frames); _i++)
        {
            var _h = clamp(frames[_i], 1, 100) * 2.2;
            demo_box(480 + _i * 3, 394 - _h, 2, _h, frames[_i] > 40 ? DEMO_BAD : DEMO_COOL);
            _most = max(_most, frames[_i]);
        }
        demo_text(1220, 118, $"the longest: {round(_most)} ms", _most > 60 ? DEMO_BAD : DEMO_TEXT, 22, fa_right);
        if (demo_button(460, 440, 250, 70, "Pack at once", false, 26) && task == 0) go(false);
        if (demo_button(725, 440, 250, 70, "In the background", task > 0, 26) && task == 0) go(true);
        if (demo_button(990, 440, 250, 70, "Cancel", false, 26) && task > 0) compress_task_cancel(task);
        level = round(demo_slider("level", 60, 476, 360, "Level", level, 1, 19, 0));
        var _part = task > 0 ? compress_task_get_progress(task) : (packed >= 0 ? 1 : 0);
        demo_round(60, 560, 1180, 26, DEMO_LINE, 10);
        demo_round(60, 560, max(12, 1180 * _part), 26, task > 0 ? DEMO_COOL : DEMO_GOOD, 10);
        demo_text(640, 604, told, color, 26, fa_center);
        var _s = compress_get_state();
        demo_text(640, 656, _s.threads > 0 ? $"{_s.threads} threads are ready" : (_s.web_workers > 0 ? $"{_s.web_workers} browser workers are ready" : "Without threads: a few milliseconds of every frame"), DEMO_SOFT, 21, fa_center);
    };
    static clean = function()
    {
        if (task > 0) compress_task_destroy(task);
        if (packed >= 0) buffer_delete(packed);
        if (big >= 0) buffer_delete(big);
    };
}

// ------------------------------------------------------------------------------------------------------------ damaged data

function DemoDamagePage() constructor
{
    title = "Damaged and hostile data";
    surface = -1;
    pixels = cp_data("pixels");
    packed = -1;
    format = CompressFormat.Zstd;
    shown = -1;
    told = "";
    good = true;
    seed = 0;
    reset();

    static reset = function()
    {
        if (packed >= 0) buffer_delete(packed);
        packed = compress_pack(pixels, 0, -1, format);
        look();
    };
    /// Unpacks it, and shows the picture or the error
    static look = function()
    {
        if (shown >= 0) buffer_delete(shown);
        shown = compress_unpack(packed, 921600);
        good = shown >= 0;
        told = good ? $"Unpacked and checked: 640 x 360 pixels, {demo_bytes(buffer_get_size(packed))} instead of {demo_bytes(921600)}" : $"Refused (error {compress_last_error_code()}): {compress_last_error()}";
        if (surface_exists(surface)) surface_free(surface);
    };
    static step = function(_dt) {};
    static draw = function()
    {
        demo_round(320, 78, 640, 360, #0b0e15, 4);
        if (good)
        {
            if (!surface_exists(surface))
            {
                surface = surface_create(640, 360);
                buffer_set_surface(shown, surface, 0);
            }
            draw_surface(surface, 320, 78);
        }
        else demo_text(640, 230, "No picture: the data was refused", DEMO_BAD, 34, fa_center);
        demo_text(640, 452, told, good ? DEMO_GOOD : DEMO_HOT, 24, fa_center);
        if (demo_button(60, 510, 280, 70, "Change one byte", false, 26))
        {
            seed = (seed * 7 + 1237) mod buffer_get_size(packed);
            buffer_poke(packed, seed, buffer_u8, buffer_peek(packed, seed, buffer_u8) ^ 64);
            look();
        }
        if (demo_button(353, 510, 280, 70, "Cut off the end", false, 26))
        {
            var _size = max(1, floor(buffer_get_size(packed) * 0.8)), _short = buffer_create(_size, buffer_fixed, 1);
            buffer_copy(packed, 0, _size, _short, 0);
            buffer_delete(packed);
            packed = _short;
            look();
        }
        if (demo_button(646, 510, 280, 70, "30 MB in 1 KB", false, 26))
        {
            buffer_delete(packed);
            packed = cp_load("compress_test/zstd_zeros.zst");
            look();
        }
        if (demo_button(939, 510, 280, 70, "Good data again", false, 26)) reset();
        if (demo_button(353, 600, 280, 56, "Zstandard", format == CompressFormat.Zstd, 24))
        {
            format = CompressFormat.Zstd;
            reset();
        }
        if (demo_button(646, 600, 280, 56, "LZ4", format == CompressFormat.Lz4, 24))
        {
            format = CompressFormat.Lz4;
            reset();
        }
        demo_text(640, 672, "The game asked for 921,600 bytes at most, so nothing larger is unpacked, whatever the data says.", DEMO_SOFT, 21, fa_center);
    };
    static clean = function()
    {
        if (surface_exists(surface)) surface_free(surface);
        if (packed >= 0) buffer_delete(packed);
        if (shown >= 0) buffer_delete(shown);
        buffer_delete(pixels);
    };
}

// --------------------------------------------------------------------------------------------------------------- self-test

function DemoTestsPage() constructor
{
    title = "Self-test";
    cp_start();
    static step = function(_dt) { cp_step(); };
    static draw = function()
    {
        var _t = global.cp_state, _shown = [], _n = array_length(_t.lines);
        for (var _i = 0; _i < _n; _i++) if (string_pos("  out ", _t.lines[_i]) != 1 && string_pos("  bench ", _t.lines[_i]) != 1 && string_pos("  call ", _t.lines[_i]) != 1) array_push(_shown, _t.lines[_i]);
        _n = array_length(_shown);
        demo_text(40, 72, $"{_t.passed} passed, {_t.failed} failed{_t.done ? "" : ", testing: " + _t.part}", _t.failed == 0 ? DEMO_GOOD : DEMO_BAD, 30);
        var _first = max(0, _n - 22);
        for (var _i = _first; _i < _n; _i++) demo_text(40, 122 + (_i - _first) * 26, _shown[_i], string_pos("FAILED", _shown[_i]) > 0 ? DEMO_BAD : DEMO_TEXT, 21);
    };
    static clean = function() { cp_stop(); };
}

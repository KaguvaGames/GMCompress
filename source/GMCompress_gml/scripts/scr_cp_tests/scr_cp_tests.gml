// The self-test. It unpacks files made by the official programs zstd and lz4, packs and unpacks on its own, and feeds damaged
// data. A part is a list of steps; between two steps some frames pass, so that callbacks arrive.

function cp_start()
{
    global.cp_state = { passed: 0, failed: 0, lines: [], part: "", index: -1, steps: [], at: 0, frames: 0, done: false, before: 0, bad: 0, time: 0, parts: [], shared: {}, wait: undefined, since: 0, seed: 1, web: os_browser != browser_not_a_browser };
    array_push(global.cp_state.parts, ["basics", cp_basics], ["files of the official programs", cp_official], ["round trips", cp_round_trips], ["buffers and texts", cp_buffers]);
    array_push(global.cp_state.parts, ["the limit", cp_limits], ["cut data", cp_cut], ["damaged data", cp_damaged], ["lies and bombs", cp_lies]);
    array_push(global.cp_state.parts, ["dictionaries", cp_dictionaries], ["messages", cp_messages], ["streams", cp_streams], ["wrong arguments", cp_wrong]);
    array_push(global.cp_state.parts, ["tasks", cp_tasks], ["tasks without threads", cp_slices], ["cancelling", cp_cancelling], ["training in the background", cp_training], ["files", cp_files]);
    array_push(global.cp_state.parts, ["packed for the official programs", cp_outgoing], ["shutdown", cp_shutdown]);
}
/// Frees what a part left open when the page is closed in the middle
function cp_stop()
{
    if (global.cp_state.done) return;
    global.cp_state.done = true;
    compress_shutdown();
    compress_set_threads(-1);
}
/// Call every frame until global.cp_state.done
function cp_step()
{
    var _t = global.cp_state;
    if (_t.done) return;
    _t.frames++;
    if (_t.wait != undefined)
    {
        var _w = _t.wait;
        if (!_w())
        {
            if (current_time - _t.since < 120000) return;
            cp_ok(false, "this never ended");
        }
        _t.wait = undefined;
        _t.frames = 0;
    }
    if (_t.frames < 2) return;
    _t.frames = 0;
    if (_t.at < array_length(_t.steps))
    {
        var _s = _t.steps[_t.at];
        _t.at++;
        _s();
        return;
    }
    if (_t.index >= 0)
    {
        var _c = compress_get_state();
        cp_same($"{_c.tasks} {_c.streams} {_c.dictionaries}", "0 0 0", "tasks, streams and dictionaries left open");
        cp_log($"{_t.part}: {_t.passed + _t.failed - _t.before} checks, {_t.failed - _t.bad} bad, {(get_timer() - _t.time) div 1000} ms");
    }
    _t.index++;
    if (_t.index >= array_length(_t.parts))
    {
        _t.part = "";
        _t.done = true;
        return;
    }
    _t.part = _t.parts[_t.index][0];
    _t.before = _t.passed + _t.failed;
    _t.bad = _t.failed;
    _t.time = get_timer();
    _t.shared = {};
    _t.at = 0;
    _t.steps = [function() { var _f = global.cp_state.parts[global.cp_state.index][1]; _f(); }];
}
function cp_log(_line)
{
    array_push(global.cp_state.lines, _line);
    show_debug_message("GCP: " + _line);
}
function cp_ok(_good, _what)
{
    if (_good)
    {
        global.cp_state.passed++;
        return true;
    }
    global.cp_state.failed++;
    if (global.cp_state.failed - global.cp_state.bad <= 12) cp_log($"  FAILED {global.cp_state.part}: {_what}   [{compress_last_error()}]");
    return false;
}
function cp_same(_value, _expected, _what) { return cp_ok(_value == _expected, $"{_what}: \"{_value}\", expected \"{_expected}\""); }
/// The last call failed with this CompressError, and says so in words
function cp_error(_expected, _what)
{
    var _code = compress_last_error_code();
    return cp_ok(_code == _expected && (compress_last_error() != "") == (_expected != 0), $"{_what}: {_code}, expected {_expected}");
}
/// Another step of this part
function cp_then(_step) { array_push(global.cp_state.steps, _step); }
/// The next step waits until this returns true
function cp_until(_test)
{
    global.cp_state.wait = _test;
    global.cp_state.since = current_time;
}
/// Random whole numbers 0 to _n - 1, the same on every platform
function cp_random(_n)
{
    global.cp_state.seed = (global.cp_state.seed * 16807) mod 2147483647;
    return global.cp_state.seed mod _n;
}
/// An included file. Linux and iPhones have them in small letters, as these are
function cp_load(_name) { return buffer_load(_name); }
/// Data of the demo: save, tiles, pixels, messages or sizes
function cp_data(_name)
{
    var _packed = cp_load($"compress_demo/{_name}.zst"), _b = compress_unpack(_packed);
    buffer_delete(_packed);
    return _b;
}
/// Bytes that can't be packed
function cp_noise(_n)
{
    var _b = buffer_create(max(1, _n), buffer_fixed, 1);
    for (var _i = 0; _i < _n; _i++) buffer_write(_b, buffer_u8, cp_random(256));
    return _b;
}
function cp_hash(_b) { return _b < 0 ? "nothing" : compress_checksum(_b, 0, buffer_get_used_size(_b)); }
/// Deletes both
function cp_equal(_b, _expected, _what)
{
    var _a = cp_hash(_b);
    if (_b >= 0) buffer_delete(_b);
    return cp_same(_a, _expected, _what);
}

// -------------------------------------------------------------------------------------------------------------------- parts

function cp_basics()
{
    cp_same(compress_get_version(), "GMCompress 1.0.0", "version");
    cp_same(compress_library_version(CompressFormat.Zstd), "1.6.0", "Zstandard");
    cp_same(compress_library_version(CompressFormat.Lz4), "1.11.1", "LZ4");
    cp_same($"{compress_level_min(0)} {compress_level_max(0)} {compress_level_default(0)}", "-100 22 3", "levels of Zstandard");
    cp_same($"{compress_level_min(1)} {compress_level_max(1)} {compress_level_default(1)}", "-100 12 0", "levels of LZ4");
    cp_same(compress_bound(CompressFormat.Zstd, 1000), 1066, "bound, Zstandard");
    cp_ok(compress_bound(CompressFormat.Lz4, 1000) >= 1023 && compress_bound(CompressFormat.Lz4, 1000) < 1200, "bound, LZ4");
    cp_same(compress_get_limit(), 268435456, "the limit at the start");
    var _c = compress_get_state();
    cp_ok(_c.threads > 0 || _c.web_workers > 0 || global.cp_state.web, $"{_c.threads} threads, {_c.web_workers} workers");
    cp_log($"  {_c.threads} threads, {_c.web_workers} browser workers");
    // known checksums
    var _b = buffer_create(16, buffer_fixed, 1);
    buffer_write(_b, buffer_text, "abc");
    cp_same(compress_checksum(_b, 0, 3), "44bc2cf5ad770999", "XXH64 of abc");
    cp_same(compress_checksum(_b, 0, 3, CompressChecksum.XXH32), "32d153ff", "XXH32 of abc");
    cp_same(compress_checksum(_b, 1, 0), "ef46db3751d8e999", "XXH64 of nothing");
    buffer_delete(_b);
    cp_same(cp_hash(cp_load("compress_test/raw.dict")) != "nothing", true, "the included files are there");
}

function cp_official()
{
    var _f = cp_load("compress_test/tests.json");
    global.cp_state.shared.tests = json_parse(buffer_read(_f, buffer_text));
    buffer_delete(_f);
    cp_same(array_length(global.cp_state.shared.tests), 18, "files");
    for (var _i = 0; _i < array_length(global.cp_state.shared.tests); _i++) cp_then(method({ test: global.cp_state.shared.tests[_i] }, function()
    {
        var _packed = cp_load("compress_test/" + test.file), _size = buffer_get_size(_packed), _words = 0;
        if (test.dictionary != "")
        {
            var _d = cp_load("compress_test/" + test.dictionary);
            _words = compress_dictionary_load(_d);
            cp_ok(_words > 0, "load " + test.dictionary);
            buffer_delete(_d);
        }
        cp_equal(compress_unpack(_packed, test.bytes, _words), test.xxh64, test.file + " at once");
        // facts
        var _info = compress_get_info(_packed), _lz4 = string_pos("lz4", test.file) == 1;
        cp_ok(_info != undefined, test.file + " info");
        if (_info != undefined)
        {
            cp_same(_info.format, _lz4 ? CompressFormat.Lz4 : CompressFormat.Zstd, test.file + " format");
            cp_same(_info.packed_size, _size, test.file + " packed size");
            cp_ok(_info.unpacked_size == test.bytes || _info.unpacked_size == -1, $"{test.file} unpacked size {_info.unpacked_size}");
            cp_same(_info.checksum, string_pos("no_check", test.file) == 0, test.file + " checksum");
            cp_same(_info.frames, test.file == "both.bin" ? 2 : 1, test.file + " frames");
            cp_same(_info.dictionary_id, test.file == "zstd_dictionary.zst" ? 20261220 : 0, test.file + " dictionary");
        }
        // into a buffer of exactly the right size
        var _to = buffer_create(test.bytes, buffer_fixed, 1);
        cp_same(compress_unpack_into(_packed, 0, _size, _to, 0, _words), test.bytes, test.file + " into");
        cp_equal(_to, test.xxh64, test.file + " into, bytes");
        // as a stream, in odd pieces
        var _s = compress_stream_unpack(test.bytes, _words), _all = buffer_create(test.bytes, buffer_fixed, 1), _at = 0, _in = 0;
        var _piece = max(7, _size div 9);
        while (_in < _size)
        {
            var _n = min(_piece, _size - _in);
            if (compress_stream_write(_s, _packed, _in, _n) != _n) break;
            _in += _n;
            if (_in == _size) compress_stream_finish(_s);
            for (var _got = 1; _got > 0; _at += max(0, _got)) _got = compress_stream_read(_s, _all, _at, min(700001, test.bytes - _at));
        }
        cp_same($"{_at} {compress_stream_is_finished(_s)}", $"{test.bytes} {true}", test.file + " stream");
        cp_equal(_all, test.xxh64, test.file + " stream, bytes");
        compress_stream_destroy(_s);
        // one byte less than it needs
        cp_same(compress_unpack(_packed, test.bytes - 1, _words), -1, test.file + " limit");
        cp_error(CompressError.TooLarge, test.file + " limit");
        if (_words > 0)
        {
            cp_same(compress_unpack(_packed, test.bytes), -1, test.file + " without the dictionary");
            compress_dictionary_destroy(_words);
        }
        buffer_delete(_packed);
    }));
    cp_then(function()
    {
        var _old = cp_load("compress_test/lz4_legacy.lz4");
        cp_same(compress_unpack(_old), -1, "LZ4's old format");
        cp_error(CompressError.UnknownFormat, "LZ4's old format");
        buffer_delete(_old);
    });
}

function cp_round_trips()
{
    var _names = ["save", "tiles", "pixels", "messages"];
    for (var _i = 0; _i < 4; _i++) for (var _format = 0; _format < 2; _format++) cp_then(method({ name: _names[_i], format: _format }, function()
    {
        var _b = cp_data(name), _n = buffer_get_size(_b), _hash = cp_hash(_b), _before = infinity;
        var _levels = format == CompressFormat.Zstd ? [-100, -5, 1, undefined, 6, 12] : [-100, -5, undefined, 3, 9, 12];
        for (var _k = 0; _k < array_length(_levels); _k++)
        {
            var _what = $"{name}, format {format}, level {_levels[_k]}";
            var _packed = compress_pack(_b, 0, _n, format, _levels[_k], 0, _k != 2);
            if (!cp_ok(_packed >= 0, _what)) continue;
            var _size = buffer_get_size(_packed);
            cp_same(buffer_get_used_size(_packed), _size, _what + ", used size");
            cp_ok(_size < _n && _size < _before * 1.1, $"{_what}: {_size} of {_n} bytes");
            _before = _size;
            var _info = compress_get_info(_packed);
            cp_same($"{_info.format} {_info.unpacked_size} {_info.checksum}", $"{format} {_n} {_k != 2}", _what + ", info");
            cp_equal(compress_unpack(_packed, _n), _hash, _what);
            buffer_delete(_packed);
        }
        buffer_delete(_b);
    }));
    // all small sizes
    cp_then(function()
    {
        var _b = cp_data("save"), _wrong = 0, _large = 0;
        for (var _format = 0; _format < 2; _format++) for (var _n = 0; _n < 300; _n += _n < 40 ? 1 : 13)
        {
            var _packed = compress_pack(_b, 500, _n, _format), _back = compress_unpack(_packed, _n);
            if (_back < 0 || buffer_get_used_size(_back) != _n || compress_checksum(_back, 0, _n) != compress_checksum(_b, 500, _n)) _wrong++;
            if (buffer_get_size(_packed) > compress_bound(_format, _n)) _large++;
            if (_back >= 0) buffer_delete(_back);
            buffer_delete(_packed);
        }
        cp_same(_wrong, 0, "small sizes");
        cp_same(_large, 0, "bound");
        buffer_delete(_b);
        _b = cp_noise(50000);
        var _hash = cp_hash(_b);
        for (var _format = 0; _format < 2; _format++)
        {
            var _packed = compress_pack(_b, 0, 50000, _format);
            cp_ok(buffer_get_size(_packed) < 50100, "noise grows only a little");
            cp_equal(compress_unpack(_packed), _hash, "noise");
            buffer_delete(_packed);
        }
        buffer_delete(_b);
    });
}

function cp_buffers()
{
    // a part of a growing buffer, and alignments
    var _b = buffer_create(1, buffer_grow, 1);
    repeat (500) buffer_write(_b, buffer_string, "a line of text ");
    var _n = buffer_tell(_b), _packed = compress_pack(_b, 0, _n), _back = compress_unpack(_packed);
    cp_same(buffer_get_used_size(_back), _n, "grow buffer");
    cp_same(buffer_read(_back, buffer_string), "a line of text ", "reads from the start");
    buffer_delete(_back);
    // packed data in the middle of a buffer, as it comes over the network
    var _size = buffer_get_size(_packed), _net = buffer_create(_size + 20, buffer_fixed, 1);
    buffer_fill(_net, 0, buffer_u8, 77, _size + 20);
    buffer_copy(_packed, 0, _size, _net, 9);
    _back = compress_unpack(_net, -1, 0, 9, _size);
    cp_ok(_back >= 0 && buffer_get_used_size(_back) == _n, "in the middle of a buffer");
    if (_back >= 0) buffer_delete(_back);
    cp_same(compress_unpack(_net, -1, 0, 9), -1, "with bytes behind it");
    cp_error(CompressError.DamagedData, "with bytes behind it");
    // into
    var _room = compress_bound(CompressFormat.Lz4, _n), _to = buffer_create(_room + 5, buffer_fixed, 1);
    buffer_fill(_to, 0, buffer_u8, 99, _room + 5);
    _size = compress_into(_b, 0, _n, _to, 5, CompressFormat.Lz4);
    cp_ok(_size > 0 && buffer_get_used_size(_to) >= _size + 5, $"into: {_size}, used {buffer_get_used_size(_to)}");
    cp_same(buffer_peek(_to, 4, buffer_u8), 99, "into, the bytes before");
    cp_same(buffer_peek(_to, 5 + _size, buffer_u8), 99, "into, the bytes after");
    var _out = buffer_create(_n + 3, buffer_fixed, 1);
    cp_same(compress_unpack_into(_to, 5, _size, _out, 3), _n, "unpack into");
    cp_same(compress_checksum(_out, 3, _n), compress_checksum(_b, 0, _n), "unpack into, bytes");
    cp_same(compress_unpack_into(_to, 5, _size, _out, 4), CompressError.BufferTooSmall, "unpack into, a byte too few");
    cp_error(CompressError.BufferTooSmall, "unpack into, a byte too few");
    cp_same(compress_into(_b, 0, _n, _to, _room - 3), CompressError.BufferTooSmall, "into, too little room");
    cp_same(compress_into(_b, 0, 100, _b, 50), CompressError.InvalidArgument, "into itself");
    cp_ok(compress_into(_b, 0, 100, _b, 200) > 0, "into another part of the same buffer");
    buffer_delete(_out);
    buffer_delete(_to);
    buffer_delete(_net);
    buffer_delete(_packed);
    buffer_delete(_b);
    // texts
    var _text = string_repeat("Ñandú, 猫, smørrebrød. ", 200);
    for (var _format = 0; _format < 2; _format++)
    {
        var _short = compress_pack_string(_text, _format);
        cp_ok(string_length(_short) < 400, $"text: {string_length(_short)} letters");
        cp_same(compress_unpack_string(_short), _text, "text");
        cp_same(compress_unpack_string(_short, 100), undefined, "text, limit");
        cp_same(compress_unpack_string(compress_pack_string("", _format)), "", "empty text");
        cp_same(compress_unpack_string(string_copy(_short, 1, 40)), undefined, "cut text");
    }
    cp_same(compress_unpack_string("hello"), undefined, "no packed text");
}

function cp_limits()
{
    var _b = cp_data("tiles"), _n = buffer_get_size(_b);
    for (var _format = 0; _format < 2; _format++)
    {
        var _packed = compress_pack(_b, 0, _n, _format);
        cp_same(compress_unpack(_packed, _n - 1), -1, "a byte too large");
        cp_error(CompressError.TooLarge, "a byte too large");
        cp_same(compress_unpack(_packed, 0), -1, "limit 0");
        cp_error(CompressError.TooLarge, "limit 0");
        compress_set_limit(_n - 1);
        cp_same(compress_unpack(_packed), -1, "the general limit");
        cp_error(CompressError.TooLarge, "the general limit");
        compress_set_limit(_n);
        cp_equal(compress_unpack(_packed), cp_hash(_b), "exactly the general limit");
        compress_set_limit(268435456);
        var _s = compress_stream_unpack(_n - 1), _out = buffer_create(_n, buffer_fixed, 1), _at = 0, _got = 1;
        compress_stream_write(_s, _packed);
        while (_got > 0)
        {
            _got = compress_stream_read(_s, _out, _at);
            if (_got > 0) _at += _got;
        }
        cp_ok(_got == CompressError.TooLarge && _at < _n, $"stream: {_got} after {_at}");
        cp_same(compress_stream_is_finished(_s), true, "a failed stream is finished");
        cp_same(compress_stream_write(_s, _packed), CompressError.TooLarge, "a failed stream stays failed");
        compress_stream_destroy(_s);
        buffer_delete(_out);
        buffer_delete(_packed);
    }
    cp_same(compress_set_limit(0), CompressError.InvalidArgument, "limit 0 for all");
    cp_same(compress_get_limit(), 268435456, "the limit is as it was");
    buffer_delete(_b);
}

function cp_cut()
{
    var _b = cp_data("save");
    for (var _format = 0; _format < 2; _format++)
    {
        var _packed = compress_pack(_b, 0, 3000, _format), _size = buffer_get_size(_packed), _wrong = 0, _codes = 0;
        for (var _n = 0; _n < _size; _n++)
        {
            var _back = compress_unpack(_packed, -1, 0, 0, _n);
            if (_back >= 0)
            {
                _wrong++;
                buffer_delete(_back);
            }
            if (compress_last_error_code() != CompressError.CutShort) _codes++;
        }
        cp_same($"{_wrong} {_codes}", "0 0", $"every cut of {_size} bytes is noticed, as CutShort");
        var _s = compress_stream_unpack(), _out = buffer_create(4000, buffer_fixed, 1), _at = 0, _got = 1;
        compress_stream_write(_s, _packed, 0, _size - 5);
        for (_got = 1; _got > 0; _at += max(0, _got)) _got = compress_stream_read(_s, _out, _at);
        cp_same(_got, 0, "a stream without its end waits");
        cp_same(compress_stream_is_finished(_s), false, "and is not finished");
        compress_stream_finish(_s);
        cp_same(compress_stream_read(_s, _out), CompressError.CutShort, "until it is told that this was all");
        compress_stream_destroy(_s);
        buffer_delete(_out);
        buffer_delete(_packed);
    }
    buffer_delete(_b);
}

function cp_damaged()
{
    for (var _format = 0; _format < 2; _format++) cp_then(method({ format: _format }, function()
    {
        var _b = cp_data("save"), _packed = compress_pack(_b, 0, 20000, format), _size = buffer_get_size(_packed), _good = compress_checksum(_b, 0, 20000);
        var _seen = {}, _wrong = 0, _rounds = global.cp_state.web ? 600 : 1500, _out = buffer_create(20000, buffer_fixed, 1);
        repeat (_rounds)
        {
            var _at = cp_random(_size), _old = buffer_peek(_packed, _at, buffer_u8);
            buffer_poke(_packed, _at, buffer_u8, (_old + 1 + cp_random(255)) mod 256);
            var _back = compress_unpack(_packed, 100000);
            if (_back >= 0)
            {
                if (cp_hash(_back) != _good) _wrong++;
                buffer_delete(_back);
            }
            _seen[$ "e" + string(abs(compress_last_error_code()))] = true;
            compress_get_info(_packed);
            var _s = compress_stream_unpack(100000);
            compress_stream_write(_s, _packed);
            compress_stream_finish(_s);
            for (var _got = 1; _got > 0;) _got = compress_stream_read(_s, _out);
            compress_stream_destroy(_s);
            buffer_poke(_packed, _at, buffer_u8, _old);
        }
        cp_same(_wrong, 0, $"changed bytes that were not noticed, of {_rounds}");
        cp_ok(variable_struct_exists(_seen, "e8"), "DamagedData was among the errors");
        cp_equal(compress_unpack(_packed), _good, "the undamaged data still unpacks");
        buffer_delete(_out);
        buffer_delete(_packed);
        buffer_delete(_b);
    }));
    cp_then(function()
    {
        // not packed data at all
        var _noise = cp_noise(5000), _text = cp_load("compress_test/tests.json"), _zlib = buffer_compress(_text, 0, buffer_get_size(_text)), _words = cp_load("compress_test/messages.dict");
        var _list = [_noise, _text, _zlib, _words];
        for (var _i = 0; _i < 4; _i++)
        {
            cp_same(compress_unpack(_list[_i]), -1, $"other data {_i}");
            cp_error(CompressError.UnknownFormat, $"other data {_i}");
            if (_i == 2) cp_ok(string_pos("buffer_decompress", compress_last_error()) > 0, "the message names buffer_decompress");
            cp_same(compress_get_info(_list[_i]), undefined, $"info of other data {_i}");
            buffer_delete(_list[_i]);
        }
    });
}

/// Writes bytes given as hexadecimal digits
function cp_hex(_digits)
{
    var _n = string_length(_digits) div 2, _b = buffer_create(max(1, _n), buffer_fixed, 1);
    for (var _i = 0; _i < _n; _i++)
    {
        var _high = string_pos(string_char_at(_digits, _i * 2 + 1), "0123456789abcdef") - 1, _low = string_pos(string_char_at(_digits, _i * 2 + 2), "0123456789abcdef") - 1;
        buffer_write(_b, buffer_u8, _high * 16 + _low);
    }
    return _b;
}

function cp_lies()
{
    // a few bytes that say they unpack to 2^40 and to 2^62 bytes
    var _lies = ["28b52ffde0" + "0000000000010000" + "010000", "28b52ffde0" + "0000000000000040" + "010000", "04224d186c40" + "0000000000010000" + "00" + "00000000"];
    for (var _i = 0; _i < 3; _i++)
    {
        var _b = cp_hex(_lies[_i]);
        cp_same(compress_unpack(_b), -1, $"lie {_i}");
        cp_ok(compress_last_error_code() != 0, $"lie {_i}");
        cp_same(compress_unpack(_b, 9007199254740000), -1, $"lie {_i}, no limit");
        cp_ok(compress_last_error_code() != 0, $"lie {_i}, no limit");
        buffer_delete(_b);
    }
    cp_then(function()
    {
        // 30 MB in less than 1 KB
        var _bomb = cp_load("compress_test/zstd_zeros.zst");
        cp_ok(buffer_get_size(_bomb) < 1000, "the bomb is small");
        var _time = get_timer();
        cp_same(compress_unpack(_bomb, 1000000), -1, "bomb");
        cp_error(CompressError.TooLarge, "bomb");
        cp_ok(get_timer() - _time < 50000, $"refused in {get_timer() - _time} microseconds");
        var _all = compress_unpack(_bomb);
        cp_same(buffer_get_used_size(_all), 30000000, "allowed, it unpacks");
        buffer_delete(_all);
        buffer_delete(_bomb);
    });
}

/// The demo's messages: the first half (_part 0) teaches a dictionary, the second half measures it
/// _kind: 0 = only the binary ones (positions of 12 players), 1 = only the events as JSON, -1 = all
function cp_half(_part, _kind = -1)
{
    var _all = cp_data("messages"), _sizes = cp_data("sizes"), _n = buffer_get_size(_sizes) div 2, _r = { list: [], buffer: buffer_create(buffer_get_size(_all), buffer_fixed, 1), bytes: 0 }, _at = 0;
    for (var _i = 0; _i < _n; _i++)
    {
        var _size = buffer_peek(_sizes, _i * 2, buffer_u16), _json = buffer_peek(_all, _at, buffer_u8) == 123;
        if ((_i < _n div 2) == (_part == 0) && (_kind == -1 || _json == (_kind == 1)))
        {
            buffer_copy(_all, _at, _size, _r.buffer, _r.bytes);
            array_push(_r.list, _size);
            _r.bytes += _size;
        }
        _at += _size;
    }
    buffer_delete(_all);
    buffer_delete(_sizes);
    return _r;
}

function cp_dictionaries()
{
    var _m = cp_half(0), _d = compress_dictionary_train(_m.buffer, _m.list, 8192);
    cp_ok(_d > 0, "train");
    cp_ok(compress_dictionary_get_size(_d) > 256 && compress_dictionary_get_size(_d) <= 8192, $"size {compress_dictionary_get_size(_d)}");
    var _id = compress_dictionary_get_id(_d);
    cp_ok(_id > 0, $"number {_id}");
    // saved and loaded
    var _bytes = compress_dictionary_to_buffer(_d), _again = compress_dictionary_load(_bytes);
    cp_same(compress_dictionary_get_id(_again), _id, "loaded again");
    var _b = cp_data("save"), _own = compress_dictionary_load(_b, 0, 4000);
    cp_ok(_own > 0 && compress_dictionary_get_id(_own) != _id, "a piece of data as dictionary");
    for (var _format = 0; _format < 2; _format++)
    {
        var _plain = 0, _with = 0, _size = _m.list[0];
        var _p = compress_pack(_m.buffer, 0, _size, _format);
        _plain = buffer_get_size(_p);
        buffer_delete(_p);
        _p = compress_pack(_m.buffer, 0, _size, _format, undefined, _d);
        _with = buffer_get_size(_p);
        cp_ok(_with < _plain, $"format {_format}: {_with} bytes with a dictionary, {_plain} without, {_size} unpacked");
        cp_same(compress_get_info(_p).dictionary_id, _id, "the data names its dictionary");
        cp_equal(compress_unpack(_p, -1, _again), compress_checksum(_m.buffer, 0, _size), "unpacked with the loaded one");
        cp_same(compress_unpack(_p), -1, "without");
        cp_error(CompressError.WrongDictionary, "without");
        cp_ok(string_pos(string(_id), compress_last_error()) > 0, "the message says which number it needs");
        cp_same(compress_unpack(_p, -1, _own), -1, "with another");
        cp_error(CompressError.WrongDictionary, "with another");
        buffer_delete(_p);
        // streams use them too
        var _s = compress_stream_pack(_format, undefined, _d), _out = buffer_create(5000, buffer_fixed, 1);
        compress_stream_write(_s, _m.buffer, 0, _size);
        compress_stream_finish(_s);
        var _n = compress_stream_read(_s, _out);
        compress_stream_destroy(_s);
        cp_equal(compress_unpack(_out, -1, _d, 0, _n), compress_checksum(_m.buffer, 0, _size), "packed by a stream");
        buffer_delete(_out);
    }
    cp_same(compress_dictionary_train(_m.buffer, [100, 100]), CompressError.TrainingFailed, "two samples");
    cp_error(CompressError.TrainingFailed, "two samples");
    cp_same(compress_dictionary_train(_m.buffer, []), CompressError.TrainingFailed, "no samples");
    cp_same(compress_dictionary_train(_m.buffer, [100000000]), CompressError.BufferTooSmall, "samples longer than the buffer");
    cp_same(compress_dictionary_train(_m.buffer, [-5, 100]), CompressError.InvalidArgument, "a negative size");
    cp_same(compress_dictionary_train(_m.buffer, _m.list, 100), CompressError.InvalidArgument, "a dictionary of 100 bytes");
    cp_same(compress_dictionary_load(_b, 0, 7), CompressError.InvalidArgument, "7 bytes");
    buffer_fill(_bytes, 8, buffer_u8, 255, 60);
    cp_same(compress_dictionary_load(_bytes), CompressError.DamagedData, "a damaged dictionary");
    cp_same(compress_dictionary_destroy(_d), 0, "destroy");
    cp_same(compress_dictionary_destroy(_d), CompressError.InvalidHandle, "destroy twice");
    cp_same(compress_dictionary_get_id(_d), CompressError.InvalidHandle, "its number is not valid any more");
    cp_same(compress_pack(_b, 0, 100, 0, undefined, _d), -1, "packing with it");
    cp_error(CompressError.InvalidHandle, "packing with it");
    compress_dictionary_destroy(_again);
    compress_dictionary_destroy(_own);
    buffer_delete(_bytes);
    buffer_delete(_b);
    buffer_delete(_m.buffer);
}

function cp_messages()
{
    var _f = cp_load("compress_test/messages.dict"), _d = compress_dictionary_load(_f), _m = cp_half(1);
    buffer_delete(_f);
    var _p = buffer_create(2000, buffer_fixed, 1), _out = buffer_create(1000, buffer_fixed, 1);
    for (var _format = 0; _format < 2; _format++) for (var _k = 0; _k < 2; _k++)
    {
        var _words = _k == 0 ? 0 : _d, _at = 0, _total = 0, _wrong = 0, _long = 0;
        for (var _i = 0; _i < 400; _i++)
        {
            var _size = _m.list[_i], _n = compress_packet_pack(_m.buffer, _at, _size, _p, 3, _format, undefined, _words);
            if (_n > _size + 1 || _n < 1 || buffer_get_used_size(_p) < _n + 3) _long++;
            if (compress_packet_unpack(_p, 3, _n, _out, 0, _words) != _size || compress_checksum(_out, 0, _size) != compress_checksum(_m.buffer, _at, _size)) _wrong++;
            _total += _n;
            _at += _size;
        }
        cp_same($"{_wrong} {_long}", "0 0", $"400 messages, format {_format}, dictionary {_k}");
        cp_ok(_total < _at * (_k == 0 ? 1.02 : (_format == 0 ? 0.88 : 0.96)), $"{_total} of {_at} bytes, format {_format}, dictionary {_k}");
    }
    // noise: one byte more and no further
    var _noise = cp_noise(300);
    for (var _format = 0; _format < 2; _format++)
    {
        cp_same(compress_packet_pack(_noise, 0, 300, _p, 0, _format), 301, "noise");
        cp_same(compress_packet_unpack(_p, 0, 301, _out, 0), 300, "noise back");
        cp_same(compress_checksum(_out, 0, 300), compress_checksum(_noise, 0, 300), "noise, bytes");
        cp_same(compress_packet_pack(_noise, 0, 0, _p, 0, _format), 1, "an empty message");
        cp_same(compress_packet_unpack(_p, 0, 1, _out, 0), 0, "an empty message back");
    }
    // damaged ones: never outside the buffer
    buffer_fill(_out, 0, buffer_u8, 170, 1000);
    for (var _format = 0; _format < 2; _format++) repeat (global.cp_state.web ? 400 : 1500)
    {
        var _n = compress_packet_pack(_m.buffer, 0, _m.list[0], _p, 0, _format, undefined, _d);
        repeat (1 + cp_random(3)) buffer_poke(_p, cp_random(_n), buffer_u8, cp_random(256));
        if (cp_random(3) == 0) _n = 1 + cp_random(_n);
        compress_packet_unpack(_p, 0, _n, _out, 0, _d);
        buffer_poke(_out, 999, buffer_u8, 170);
    }
    cp_ok(true, "3000 damaged messages");
    var _n = compress_packet_pack(_m.buffer, 0, _m.list[0], _p, 0, CompressFormat.Zstd, undefined, _d), _small = buffer_create(_m.list[0] - 1, buffer_fixed, 1);
    cp_same(compress_packet_unpack(_p, 0, _n, _small, 0, _d), CompressError.BufferTooSmall, "a byte too few");
    cp_same(compress_packet_unpack(_p, 0, 0, _out, 0, _d), CompressError.CutShort, "0 bytes");
    buffer_poke(_p, 0, buffer_u8, 9);
    cp_same(compress_packet_unpack(_p, 0, _n, _out, 0, _d), CompressError.DamagedData, "another kind of message");
    cp_same(compress_packet_pack(_noise, 0, 300, _small, 0), CompressError.BufferTooSmall, "no room for size + 1");
    compress_dictionary_destroy(_d);
    buffer_delete(_small);
    buffer_delete(_noise);
    buffer_delete(_p);
    buffer_delete(_out);
    buffer_delete(_m.buffer);
}

function cp_streams()
{
    for (var _format = 0; _format < 2; _format++) for (var _known = 0; _known < 2; _known++) cp_then(method({ format: _format, known: _known }, function()
    {
        var _b = cp_data("pixels"), _n = buffer_get_size(_b), _what = $"format {format}, total {known}: ";
        var _s = compress_stream_pack(format, undefined, 0, true, known ? _n : -1), _packed = buffer_create(_n + 1000, buffer_fixed, 1), _at = 0, _to = 0;
        while (_at < _n)
        {
            var _piece = min(_n - _at, 1 + cp_random(90000));
            if (compress_stream_write(_s, _b, _at, _piece) != _piece) break;
            _at += _piece;
            _to += max(0, compress_stream_read(_s, _packed, _to));
        }
        cp_same(compress_stream_is_finished(_s), false, _what + "not finished yet");
        cp_same(compress_stream_finish(_s), 0, _what + "finish");
        var _ready = compress_stream_available(_s), _got = compress_stream_read(_s, _packed, _to);
        cp_same(_got, _ready, _what + "available");
        _to += _got;
        cp_same($"{compress_stream_is_finished(_s)} {compress_stream_total_in(_s)} {compress_stream_total_out(_s)}", $"{true} {_n} {_to}", _what + "totals");
        cp_same(compress_stream_write(_s, _b, 0, 10), CompressError.InvalidArgument, _what + "writing after the end");
        compress_stream_destroy(_s);
        cp_same(compress_get_info(_packed, 0, _to).unpacked_size, known ? _n : -1, _what + "the size is in the data");
        cp_equal(compress_unpack(_packed, -1, 0, 0, _to), cp_hash(_b), _what + "bytes");
        buffer_delete(_packed);
        buffer_delete(_b);
    }));
    // a connection: each message can be read on the other side after a flush, and all together pack better
    cp_then(function()
    {
        var _m = cp_half(1);
        for (var _format = 0; _format < 2; _format++)
        {
            var _a = compress_stream_pack(_format, undefined, 0, false), _b = compress_stream_unpack(), _wire = buffer_create(4000, buffer_fixed, 1), _out = buffer_create(4000, buffer_fixed, 1), _at = 0, _wrong = 0, _total = 0;
            for (var _i = 0; _i < 300; _i++)
            {
                var _size = _m.list[_i];
                compress_stream_write(_a, _m.buffer, _at, _size);
                compress_stream_flush(_a);
                var _n = compress_stream_read(_a, _wire);
                _total += _n;
                compress_stream_write(_b, _wire, 0, _n);
                if (compress_stream_read(_b, _out) != _size || compress_checksum(_out, 0, _size) != compress_checksum(_m.buffer, _at, _size)) _wrong++;
                _at += _size;
            }
            cp_same(_wrong, 0, $"a connection, format {_format}");
            cp_ok(_total < _at, $"a connection, format {_format}: {_total} of {_at} bytes");
            compress_stream_destroy(_a);
            compress_stream_destroy(_b);
            buffer_delete(_wire);
            buffer_delete(_out);
        }
        buffer_delete(_m.buffer);
        // a wrong total
        var _s = compress_stream_pack(CompressFormat.Zstd, undefined, 0, true, 100), _x = cp_noise(101);
        cp_same(compress_stream_write(_s, _x), CompressError.InvalidArgument, "more than was said");
        compress_stream_destroy(_s);
        _s = compress_stream_pack(CompressFormat.Lz4, undefined, 0, true, 102);
        compress_stream_write(_s, _x);
        cp_same(compress_stream_finish(_s), CompressError.InvalidArgument, "less than was said");
        compress_stream_destroy(_s);
        // nothing at all
        _s = compress_stream_pack();
        compress_stream_finish(_s);
        var _n = compress_stream_read(_s, _x);
        cp_ok(_n > 0, "an empty stream has a frame");
        compress_stream_destroy(_s);
        var _none = compress_unpack(_x, -1, 0, 0, _n);
        cp_ok(_none >= 0 && buffer_get_used_size(_none) == 0, "which unpacks to nothing");
        if (_none >= 0) buffer_delete(_none);
        buffer_delete(_x);
    });
}

function cp_wrong()
{
    var _b = cp_noise(100), _bad = [[-1, 10], [101, 0], [0, 101], [50, 51], [NaN, 10], [0, NaN], [infinity, 1]];
    for (var _i = 0; _i < array_length(_bad); _i++)
    {
        cp_same(compress_pack(_b, _bad[_i][0], _bad[_i][1]), -1, $"range {_bad[_i]}");
        cp_ok(compress_last_error_code() == CompressError.InvalidArgument || compress_last_error_code() == CompressError.BufferTooSmall, $"range {_bad[_i]}");
        cp_ok(compress_pack_async(_b, _bad[_i][0], _bad[_i][1]) < 0, $"range {_bad[_i]}, task");
    }
    var _all = compress_pack(_b, 40, -1);
    cp_same(compress_get_info(_all).unpacked_size, 60, "size -1 = to the end");
    buffer_delete(_all);
    cp_same(compress_pack(_b, 0, 10, 2), -1, "format 2");
    cp_error(CompressError.InvalidArgument, "format 2");
    cp_same(compress_pack(_b, 0, 10, 0, 23), -1, "level 23");
    cp_error(CompressError.InvalidArgument, "level 23");
    cp_same(compress_pack(_b, 0, 10, 1, 13), -1, "LZ4 level 13");
    cp_same(compress_pack(_b, 0, 10, 0, -101), -1, "level -101");
    cp_same(compress_pack(_b, 0, 10, 0, infinity), -1, "level infinity");
    cp_same(compress_library_version(7), "", "library 7");
    cp_same(compress_bound(0, -1), CompressError.InvalidArgument, "bound of -1");
    cp_same(compress_bound(5, 1), CompressError.InvalidArgument, "bound of format 5");
    cp_same(compress_checksum(_b, 0, 10, 5), "", "checksum 5");
    cp_same(compress_set_frame_budget(0), CompressError.InvalidArgument, "budget 0");
    cp_same(compress_set_limit(NaN), CompressError.InvalidArgument, "limit NaN");
    var _none = [0, -1, 99999999, NaN, infinity, 0.5];
    for (var _i = 0; _i < 6; _i++)
    {
        var _h = _none[_i];
        cp_same($"{compress_task_get_status(_h)} {compress_task_is_finished(_h)} {compress_task_cancel(_h)} {compress_task_destroy(_h)}", $"0 {true} {false} -1", $"task {_h}");
        cp_same(compress_task_result(_h), undefined, $"result of task {_h}");
        cp_same($"{compress_stream_write(_h, _b)} {compress_stream_read(_h, _b)} {compress_stream_finish(_h)} {compress_stream_destroy(_h)}", "-1 -1 -1 -1", $"stream {_h}");
        cp_same(compress_dictionary_destroy(_h), -1, $"dictionary {_h}");
    }
    cp_same(compress_unpack(_b, -1, 12345), -1, "dictionary 12345");
    cp_error(CompressError.InvalidHandle, "dictionary 12345");
    compress_get_limit();
    _all = compress_pack(_b, 0, 10);
    cp_error(CompressError.Ok, "a call that works clears the error");
    buffer_delete(_all);
    buffer_delete(_b);
}

/// Starts tasks on all the data; the results are checked when they came. Uses: shared.left, shared.hash, shared.order
function cp_many()
{
    var _s = global.cp_state.shared, _names = ["save", "tiles", "pixels"];
    _s.left = 0;
    _s.calls = 0;
    for (var _i = 0; _i < 3; _i++) for (var _format = 0; _format < 2; _format++)
    {
        var _b = cp_data(_names[_i]), _c = { name: $"{_names[_i]}, format {_format}", hash: cp_hash(_b), bytes: buffer_get_size(_b), task: 0 };
        _c.task = compress_pack_async(_b, 0, -1, method(_c, function(_r)
        {
            global.cp_state.shared.calls++;
            cp_ok(_r.success && _r.task == task && _r.code == 0 && _r.message == "" && _r.dictionary == 0, $"{name}: packed. {_r.message}");
            cp_ok(_r.bytes_in == bytes && _r.bytes_out == buffer_get_size(_r.buffer) && _r.bytes_out < bytes, $"{name}: {_r.bytes_out} of {_r.bytes_in} bytes");
            cp_equal(compress_unpack(_r.buffer), hash, name + ": packed in the background");
            var _u = compress_unpack_async(_r.buffer, method(self, function(_q)
            {
                global.cp_state.shared.calls++;
                global.cp_state.shared.left--;
                cp_ok(_q.success, $"{name}: unpacked. {_q.message}");
                cp_equal(_q.buffer, hash, name + ": unpacked in the background");
            }));
            cp_ok(_u > 0, name + ": started from a callback");
            buffer_delete(_r.buffer);
        }));
        cp_ok(_c.task > 0, _c.name + ": started");
        buffer_delete(_b); // the task has its own copy
        _s.left++;
    }
    cp_until(function() { return global.cp_state.shared.left == 0; });
    cp_then(function() { cp_same(global.cp_state.shared.calls, 12, "each callback came once"); });
}

function cp_tasks()
{
    cp_many();
    cp_then(function()
    {
        // without a callback
        var _b = cp_data("tiles"), _s = global.cp_state.shared;
        _s.hash = cp_hash(_b);
        _s.task = compress_pack_async(_b, 0, -1, undefined, CompressFormat.Zstd, 15);
        _s.last = 0;
        _s.back = 0;
        buffer_delete(_b);
        cp_until(function()
        {
            var _q = global.cp_state.shared, _p = compress_task_get_progress(_q.task);
            if (_p < _q.last) _q.back++;
            _q.last = _p;
            return compress_task_is_finished(_q.task);
        });
    });
    cp_then(function()
    {
        var _s = global.cp_state.shared;
        cp_same($"{compress_task_get_status(_s.task)} {compress_task_get_progress(_s.task)} {_s.back}", $"{CompressStatus.Done} 1 0", "status, progress, and it never went back");
        cp_same(compress_task_cancel(_s.task), false, "too late to cancel");
        var _r = compress_task_result(_s.task);
        cp_ok(_r.success, "its result");
        cp_equal(compress_unpack(_r.buffer), _s.hash, "its bytes");
        buffer_delete(_r.buffer);
        cp_same(compress_task_result(_s.task), undefined, "only once");
        // errors come through the callback as well
        _s.codes = [];
        var _tell = function(_q) { array_push(global.cp_state.shared.codes, $"{_q.success} {_q.code} {_q.buffer} {_q.message != ""}"); };
        var _noise = cp_noise(20000), _packed = compress_pack(_noise, 0, 20000);
        compress_unpack_async(_noise, _tell);
        compress_unpack_async(_packed, _tell, 19999);
        compress_unpack_async(_packed, _tell, -1, 0, 0, 10000);
        buffer_poke(_packed, 9000, buffer_u8, buffer_peek(_packed, 9000, buffer_u8) ^ 85);
        compress_unpack_async(_packed, _tell);
        buffer_delete(_noise);
        buffer_delete(_packed);
        cp_until(function() { return array_length(global.cp_state.shared.codes) == 4; });
    });
    cp_then(function()
    {
        var _c = global.cp_state.shared.codes, _no = string(false), _yes = string(true);
        array_sort(_c, true);
        var _want = [ $"{_no} -10 -1 {_yes}", $"{_no} -12 -1 {_yes}", $"{_no} -8 -1 {_yes}", $"{_no} -9 -1 {_yes}"];
        for (var _i = 0; _i < 4; _i++) cp_same(_c[_i], _want[_i], $"error {_i}");
        // waiting
        var _b = cp_data("save"), _task = compress_pack_async(_b, 0, -1), _done = compress_task_wait(_task, 20000);
        if (global.cp_state.web && compress_get_state().web_workers > 0) cp_same(_done, false, "a browser worker can't be waited for");
        else cp_same($"{_done} {compress_task_get_status(_task)}", $"{true} {CompressStatus.Done}", "wait");
        cp_same(compress_task_destroy(_task), 0, "destroy");
        cp_same(compress_task_get_status(_task), CompressStatus.None, "gone");
        buffer_delete(_b);
    });
}

function cp_slices()
{
    cp_same(compress_set_threads(0), 0, "no threads");
    compress_set_frame_budget(8);
    cp_many();
    cp_then(function()
    {
        compress_set_frame_budget(4);
        var _n = compress_set_threads(-1);
        cp_ok(_n > 0 || global.cp_state.web, $"threads again: {_n}");
    });
}

function cp_cancelling()
{
    var _s = global.cp_state.shared, _b = cp_data("pixels");
    _s.ended = [];
    _s.tasks = [];
    for (var _i = 0; _i < 12; _i++) array_push(_s.tasks, compress_pack_async(_b, 0, -1, function(_r)
    {
        array_push(global.cp_state.shared.ended, _r.code);
        if (_r.buffer >= 0) buffer_delete(_r.buffer);
    }, CompressFormat.Zstd, 18));
    buffer_delete(_b);
    var _cancelled = 0;
    for (var _i = 3; _i < 10; _i++) if (compress_task_cancel(_s.tasks[_i])) _cancelled++;
    cp_same(_cancelled, 7, "cancelled");
    cp_same(compress_task_destroy(_s.tasks[10]) + compress_task_destroy(_s.tasks[11]), 0, "destroyed");
    cp_until(function() { return array_length(global.cp_state.shared.ended) >= 10; });
    cp_then(function()
    {
        var _e = global.cp_state.shared.ended, _no = 0;
        for (var _i = 0; _i < array_length(_e); _i++) if (_e[_i] == CompressError.Cancelled) _no++;
        cp_same($"{array_length(_e)} {_no}", "10 7", "callbacks, and those that say Cancelled");
    });
}

function cp_training()
{
    var _m = cp_half(0), _s = global.cp_state.shared;
    _s.result = undefined;
    var _task = compress_dictionary_train_async(_m.buffer, _m.list, function(_r) { global.cp_state.shared.result = _r; }, 8192);
    cp_ok(_task > 0, "started");
    _s.twin = compress_dictionary_train(_m.buffer, _m.list, 8192);
    buffer_delete(_m.buffer);
    cp_until(function() { return global.cp_state.shared.result != undefined; });
    cp_then(function()
    {
        var _q = global.cp_state.shared, _r = _q.result;
        cp_ok(_r.success && _r.dictionary > 0 && _r.buffer == -1, $"trained. {_r.message}");
        var _a = compress_dictionary_to_buffer(_r.dictionary), _b = compress_dictionary_to_buffer(_q.twin);
        cp_same(cp_hash(_a), cp_hash(_b), "the same as at once");
        buffer_delete(_a);
        buffer_delete(_b);
        compress_dictionary_destroy(_r.dictionary);
        compress_dictionary_destroy(_q.twin);
    });
}

function cp_files()
{
    var _s = global.cp_state.shared;
    if (global.cp_state.web)
    {
        cp_same(compress_file_pack_async("compress_test/raw.dict", "x.zst"), CompressError.NotSupported, "a browser has no files");
        cp_error(CompressError.NotSupported, "a browser has no files");
        cp_same(compress_file_unpack_async("compress_test/zstd_1.zst", "x"), CompressError.NotSupported, "a browser has no files");
        return;
    }
    // 12 MB of different data in the save folder
    var _b = buffer_create(12000000, buffer_fixed, 1), _tiles = cp_data("tiles"), _pixels = cp_data("pixels");
    for (var _at = 0; _at + 2000000 <= 12000000; _at += 2000000)
    {
        buffer_copy(_tiles, 0, 1048576, _b, _at);
        buffer_copy(_pixels, 0, 921600, _b, _at + 1048576);
    }
    buffer_delete(_tiles);
    buffer_delete(_pixels);
    buffer_set_used_size(_b, 12000000);
    _s.hash = cp_hash(_b);
    buffer_save(_b, "gmcompress_test/big.bin");
    buffer_delete(_b);
    _s.results = [];
    _s.tell = function(_r) { array_push(global.cp_state.shared.results, _r); };
    for (var _format = 0; _format < 2; _format++)
    {
        // the second one waits for the first: it needs its file
        cp_ok(compress_file_pack_async("gmcompress_test/big.bin", $"gmcompress_test/big{_format}.packed", _s.tell, _format) > 0, "pack a file");
        cp_ok(compress_file_unpack_async($"gmcompress_test/big{_format}.packed", $"gmcompress_test/big{_format}.out", _s.tell) > 0, "unpack it");
    }
    var _included = "compress_test/zstd_1.zst";
    if (os_type == os_android) // there, only GameMaker's own functions reach included files
    {
        var _copy = buffer_load(_included);
        _included = "gmcompress_test/included.zst";
        buffer_save(_copy, _included);
        buffer_delete(_copy);
    }
    cp_ok(compress_file_unpack_async(_included, "gmcompress_test/included.json", _s.tell) > 0, "an included file");
    cp_until(function() { return array_length(global.cp_state.shared.results) == 5; });
    cp_then(function()
    {
        var _q = global.cp_state.shared;
        for (var _i = 0; _i < 5; _i++) cp_ok(_q.results[_i].success && _q.results[_i].buffer == -1 && _q.results[_i].bytes_out > 0, $"file {_i}: {_q.results[_i].message}");
        for (var _format = 0; _format < 2; _format++)
        {
            var _out = buffer_load($"gmcompress_test/big{_format}.out"), _packed = buffer_load($"gmcompress_test/big{_format}.packed");
            cp_equal(_out, _q.hash, $"format {_format}: the same file");
            cp_equal(compress_unpack(_packed), _q.hash, $"format {_format}: the packed file in memory");
            cp_same(compress_get_info(_packed).unpacked_size, 12000000, "it says its size");
            buffer_delete(_packed);
        }
        var _json = buffer_load("gmcompress_test/included.json");
        cp_equal(_json, "39212891f01cb82f", "the included file");
        // what goes wrong leaves the old file as it was, and nothing beside it
        _q.results = [];
        var _packed = buffer_load("gmcompress_test/big0.packed");
        buffer_poke(_packed, buffer_get_size(_packed) - 2, buffer_u8, buffer_peek(_packed, buffer_get_size(_packed) - 2, buffer_u8) ^ 1);
        buffer_save(_packed, "gmcompress_test/damaged.zst");
        buffer_save_ext(_packed, "gmcompress_test/cut.zst", 0, buffer_get_size(_packed) - 1000);
        buffer_delete(_packed);
        compress_file_unpack_async("gmcompress_test/damaged.zst", "gmcompress_test/included.json", _q.tell);
        compress_file_unpack_async("gmcompress_test/cut.zst", "gmcompress_test/included.json", _q.tell);
        compress_file_unpack_async("gmcompress_test/big0.packed", "gmcompress_test/included.json", _q.tell, 11999999);
        compress_file_unpack_async("gmcompress_test/big.bin", "gmcompress_test/included.json", _q.tell);
        compress_file_pack_async("gmcompress_test/nowhere.bin", "gmcompress_test/included.json", _q.tell);
        var _stop = compress_file_pack_async("gmcompress_test/big.bin", "gmcompress_test/included.json", _q.tell, CompressFormat.Zstd, 19);
        compress_task_cancel(_stop);
        cp_same(compress_file_pack_async("", "x", _q.tell), CompressError.InvalidArgument, "no name");
        cp_same(compress_file_pack_async("gmcompress_test/big.bin", "gmcompress_test/big.bin", _q.tell), CompressError.InvalidArgument, "onto itself");
        cp_until(function() { return array_length(global.cp_state.shared.results) == 6; });
    });
    cp_then(function()
    {
        var _q = global.cp_state.shared, _codes = "", _want = [CompressError.DamagedData, CompressError.CutShort, CompressError.TooLarge, CompressError.UnknownFormat, CompressError.FileNotFound, CompressError.Cancelled];
        array_sort(_q.results, function(_a, _b) { return _a.task - _b.task; });
        for (var _i = 0; _i < 6; _i++)
        {
            cp_same(_q.results[_i].code, _want[_i], $"error {_i}: {_q.results[_i].message}");
            cp_same(_q.results[_i].success, false, $"error {_i}");
        }
        cp_equal(buffer_load("gmcompress_test/included.json"), "39212891f01cb82f", "the old file is as it was");
        cp_same(file_find_first("gmcompress_test/*.part", fa_none), "", "no half file is left");
        file_find_close();
        directory_destroy("gmcompress_test");
    });
}

/// Files for tests/crosscheck.py, which gives them to the official programs; and their checksums for the platforms that can't
/// hand over files: bytes that are the same need no second check
function cp_outgoing()
{
    var _names = ["save", "tiles", "pixels", "messages"], _f = cp_load("compress_test/messages.dict"), _d = compress_dictionary_load(_f);
    buffer_delete(_f);
    for (var _i = 0; _i < 4; _i++)
    {
        var _b = cp_data(_names[_i]), _n = buffer_get_size(_b);
        for (var _k = 0; _k < 8; _k++)
        {
            var _format = _k < 5 ? CompressFormat.Zstd : CompressFormat.Lz4, _level = [-5, 3, 9, 16, 3, -5, 0, 9][_k], _words = _k == 4 ? _d : 0;
            var _packed = compress_pack(_b, 0, _n, _format, _level, _words), _name = $"gmcompress_autotest_{_names[_i]}_{_k}{_words > 0 ? "_dict" : ""}.{_format == 0 ? "zst" : "lz4"}";
            cp_ok(_packed >= 0, _name);
            cp_log($"  out {_name} {buffer_get_size(_packed)} {cp_hash(_packed)}");
            if (!global.cp_state.web) buffer_save(_packed, _name);
            buffer_delete(_packed);
        }
        // and one from a stream
        for (var _format = 0; _format < 2; _format++)
        {
            var _s = compress_stream_pack(_format), _out = buffer_create(_n + 1000, buffer_fixed, 1), _to = 0;
            for (var _at = 0; _at < _n; _at += 60000)
            {
                compress_stream_write(_s, _b, _at, min(60000, _n - _at));
                if (_at mod 180000 == 0) compress_stream_flush(_s);
                _to += compress_stream_read(_s, _out, _to);
            }
            compress_stream_finish(_s);
            _to += compress_stream_read(_s, _out, _to);
            compress_stream_destroy(_s);
            var _name = $"gmcompress_autotest_{_names[_i]}_stream.{_format == 0 ? "zst" : "lz4"}";
            cp_ok(_to > 0, _name);
            cp_log($"  out {_name} {_to} {compress_checksum(_out, 0, _to)}");
            if (!global.cp_state.web) buffer_save_ext(_out, _name, 0, _to);
            buffer_delete(_out);
        }
        buffer_delete(_b);
    }
    compress_dictionary_destroy(_d);
}

function cp_shutdown()
{
    var _b = cp_data("pixels"), _s = global.cp_state.shared;
    _s.called = 0;
    for (var _i = 0; _i < 6; _i++) compress_pack_async(_b, 0, -1, function(_r) { global.cp_state.shared.called++; }, CompressFormat.Zstd, 19);
    compress_stream_pack();
    compress_stream_unpack();
    compress_dictionary_load(_b, 0, 1000);
    if (!global.cp_state.web)
    {
        buffer_save(_b, "gmcompress_end.bin");
        compress_file_pack_async("gmcompress_end.bin", "gmcompress_end.zst");
    }
    _s.hash = cp_hash(_b);
    compress_shutdown();
    var _c = compress_get_state();
    cp_same($"{_c.tasks} {_c.streams} {_c.dictionaries}", "0 0 0", "nothing is left");
    if (!global.cp_state.web)
    {
        var _z = buffer_load("gmcompress_end.zst");
        cp_ok(_z >= 0, "the file was finished");
        if (_z >= 0)
        {
            cp_equal(compress_unpack(_z), _s.hash, "the file's bytes");
            buffer_delete(_z);
        }
        file_delete("gmcompress_end.zst");
        file_delete("gmcompress_end.bin");
    }
    // and it goes on working
    var _p = compress_pack(_b, 0, 1000);
    cp_ok(_p >= 0, "packs after the shutdown");
    buffer_delete(_p);
    _s.task = compress_pack_async(_b, 0, -1);
    buffer_delete(_b);
    cp_until(function() { return compress_task_is_finished(global.cp_state.shared.task); });
    cp_then(function()
    {
        var _r = compress_task_result(global.cp_state.shared.task);
        cp_ok(_r != undefined && _r.success, "a task after the shutdown");
        if (_r != undefined && _r.buffer >= 0) buffer_delete(_r.buffer);
        cp_same(global.cp_state.shared.called, 0, "no callbacks from before");
    });
}

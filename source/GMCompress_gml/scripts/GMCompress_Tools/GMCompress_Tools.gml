// GMCompress: the functions most games use, on top of GMCompress_API. Copy this script with the extension.
//
// Everywhere: format = CompressFormat.Zstd (small) or .Lz4 (fast); level = undefined for the default one; dictionary = 0 for none.
// Functions that fail return a negative number (or undefined where a text or struct is expected), and compress_last_error()
// says why.

// Runs the tasks' housekeeping every frame, also while the game is paused, from the moment the game starts
global.__compress_ticker = time_source_create(time_source_global, 1, time_source_units_frames, function() { __compress_frame(); }, [], -1);
time_source_start(global.__compress_ticker);
if (os_type == os_android || os_type == os_ios || os_type == os_tvos) __compress_set_save_area(game_save_id);

/// @ignore
/// A new buffer with the bytes that the extension holds ready. _size: what the function before this one returned
function __compress_take(_size)
{
    if (_size < 0) return -1;
    var _buffer = buffer_create(max(1, _size), buffer_fixed, 1);
    if (_size > 0) __compress_held_read(_buffer);
    buffer_set_used_size(_buffer, _size); // the extension's writes don't move it
    return _buffer;
}

// ------------------------------------------------------------------------------------------------------------------ at once

/// @func compress_pack(buffer, offset, size, [format], [level], [dictionary], [checksum])
/// @desc Packs bytes of a buffer, like buffer_compress.
/// @param {Id.Buffer} buffer
/// @param {Real} offset in bytes
/// @param {Real} size in bytes; -1 = to the end of the buffer
/// @param {Real} [format] a CompressFormat
/// @param {Real} [level] higher = smaller and slower
/// @param {Real} [dictionary]
/// @param {Bool} [checksum] 4 bytes more, and damage is noticed for certain
/// @returns {Id.Buffer} a new buffer of exactly the packed size (delete it with buffer_delete), or -1
function compress_pack(_buffer, _offset, _size, _format = CompressFormat.Zstd, _level = undefined, _dictionary = 0, _checksum = true)
{
    return __compress_take(__compress_hold_packed(_buffer, _offset, _size, _format, _level ?? -1000, _dictionary, _checksum));
}

/// @func compress_unpack(buffer, [max_size], [dictionary], [offset], [size])
/// @desc Unpacks what compress_pack made, or the programs zstd and lz4. It finds out by itself which format it is.
/// @param {Id.Buffer} buffer
/// @param {Real} [max_size] more unpacked bytes than this are refused; -1 = compress_get_limit()
/// @param {Real} [dictionary] the one it was packed with
/// @param {Real} [offset] in bytes
/// @param {Real} [size] in bytes; -1 = to the end of the buffer
/// @returns {Id.Buffer} a new buffer of exactly the unpacked size (delete it with buffer_delete), or -1
function compress_unpack(_buffer, _max_size = -1, _dictionary = 0, _offset = 0, _size = -1)
{
    return __compress_take(__compress_hold_unpacked(_buffer, _offset, _size, _max_size, _dictionary));
}

/// @func compress_into(buffer, offset, size, destination, destination_offset, [format], [level], [dictionary], [checksum])
/// @desc Like compress_pack, into a buffer that you have already: nothing is created. compress_bound tells how much room is
///       enough in every case.
/// @param {Id.Buffer} buffer
/// @param {Real} offset
/// @param {Real} size
/// @param {Id.Buffer} destination it doesn't grow
/// @param {Real} destination_offset
/// @param {Real} [format] a CompressFormat
/// @param {Real} [level]
/// @param {Real} [dictionary]
/// @param {Bool} [checksum]
/// @returns {Real} the bytes written, or a negative CompressError
function compress_into(_buffer, _offset, _size, _destination, _destination_offset, _format = CompressFormat.Zstd, _level = undefined, _dictionary = 0, _checksum = true)
{
    var _n = __compress_into(_buffer, _offset, _size, _destination, _destination_offset, _format, _level ?? -1000, _dictionary, _checksum);
    if (_n >= 0) buffer_set_used_size(_destination, _destination_offset + _n);
    return _n;
}

/// @func compress_unpack_into(buffer, offset, size, destination, destination_offset, [dictionary])
/// @desc Like compress_unpack, into a buffer that you have already. Its size is the limit.
/// @param {Id.Buffer} buffer
/// @param {Real} offset
/// @param {Real} size
/// @param {Id.Buffer} destination it doesn't grow
/// @param {Real} destination_offset
/// @param {Real} [dictionary]
/// @returns {Real} the bytes written, or a negative CompressError
function compress_unpack_into(_buffer, _offset, _size, _destination, _destination_offset, _dictionary = 0)
{
    var _n = __compress_unpack_into(_buffer, _offset, _size, _destination, _destination_offset, _dictionary);
    if (_n >= 0) buffer_set_used_size(_destination, _destination_offset + _n);
    return _n;
}

/// @func compress_get_info(buffer, [offset], [size])
/// @desc What packed data says about itself, without unpacking it.
/// @param {Id.Buffer} buffer
/// @param {Real} [offset]
/// @param {Real} [size]
/// @returns {Struct.CompressInfo} undefined if it isn't packed data
function compress_get_info(_buffer, _offset = 0, _size = -1) { return __compress_inspect(_buffer, _offset, _size); }

/// @func compress_pack_string(text, [format], [level])
/// @desc Packs a text into a shorter one of letters and digits (base64), for an ini file, JSON or a web request.
/// @param {String} text
/// @param {Real} [format] a CompressFormat
/// @param {Real} [level]
/// @returns {String} undefined if it failed
function compress_pack_string(_text, _format = CompressFormat.Zstd, _level = undefined)
{
    var _bytes = string_byte_length(_text), _buffer = buffer_create(max(1, _bytes), buffer_fixed, 1);
    buffer_write(_buffer, buffer_text, _text);
    var _packed = compress_pack(_buffer, 0, _bytes, _format, _level);
    buffer_delete(_buffer);
    if (_packed < 0) return undefined;
    var _result = buffer_base64_encode(_packed, 0, buffer_get_size(_packed));
    buffer_delete(_packed);
    return _result;
}

/// @func compress_unpack_string(text, [max_size])
/// @desc The text that compress_pack_string was given.
/// @param {String} text
/// @param {Real} [max_size] in bytes; -1 = compress_get_limit()
/// @returns {String} undefined if it is damaged
function compress_unpack_string(_text, _max_size = -1)
{
    var _packed = buffer_base64_decode(_text);
    if (_packed < 0) return undefined;
    var _buffer = compress_unpack(_packed, _max_size);
    buffer_delete(_packed);
    if (_buffer < 0) return undefined;
    var _size = buffer_get_used_size(_buffer), _result = _size > 0 ? buffer_read(_buffer, buffer_text) : "";
    buffer_delete(_buffer);
    return _result;
}

/// @func compress_checksum(buffer, offset, size, [kind])
/// @desc A very fast checksum, to notice changed data. Not for security: whoever wants to can make data that fits it.
/// @param {Id.Buffer} buffer
/// @param {Real} offset
/// @param {Real} size -1 = to the end of the buffer
/// @param {Real} [kind] a CompressChecksum
/// @returns {String} in hexadecimal digits
function compress_checksum(_buffer, _offset, _size, _kind = CompressChecksum.XXH64) { return __compress_checksum(_buffer, _offset, _size, _kind); }

// --------------------------------------------------------------------------------------------------------- network messages

/// @func compress_packet_pack(buffer, offset, size, destination, destination_offset, [format], [level], [dictionary])
/// @desc Packs one small message with as few extra bytes as possible: 1. The result is never longer than size + 1, also when
///       the message can't be packed. Only compress_packet_unpack reads it.
/// @param {Id.Buffer} buffer
/// @param {Real} offset
/// @param {Real} size at most 16 MB
/// @param {Id.Buffer} destination with room for size + 1 bytes
/// @param {Real} destination_offset
/// @param {Real} [format] a CompressFormat
/// @param {Real} [level]
/// @param {Real} [dictionary] strongly advised: without one, small messages hardly get smaller
/// @returns {Real} the bytes written, or a negative CompressError
function compress_packet_pack(_buffer, _offset, _size, _destination, _destination_offset, _format = CompressFormat.Zstd, _level = undefined, _dictionary = 0)
{
    var _n = __compress_packet_pack(_buffer, _offset, _size, _destination, _destination_offset, _format, _level ?? -1000, _dictionary);
    if (_n >= 0) buffer_set_used_size(_destination, _destination_offset + _n);
    return _n;
}

/// @func compress_packet_unpack(buffer, offset, size, destination, destination_offset, [dictionary])
/// @desc Unpacks a message of compress_packet_pack. A damaged one gives an error or wrong bytes, so check what you read; it
///       never writes outside the destination.
/// @param {Id.Buffer} buffer
/// @param {Real} offset
/// @param {Real} size exactly what compress_packet_pack returned
/// @param {Id.Buffer} destination its size is the limit
/// @param {Real} destination_offset
/// @param {Real} [dictionary] the same as for packing
/// @returns {Real} the bytes written, or a negative CompressError
function compress_packet_unpack(_buffer, _offset, _size, _destination, _destination_offset, _dictionary = 0)
{
    var _n = __compress_packet_unpack(_buffer, _offset, _size, _destination, _destination_offset, _dictionary);
    if (_n >= 0) buffer_set_used_size(_destination, _destination_offset + _n);
    return _n;
}

// ------------------------------------------------------------------------------------------------------------- dictionaries

/// @func compress_dictionary_load(buffer, [offset], [size])
/// @desc Makes a dictionary from the bytes of compress_dictionary_to_buffer or "zstd --train", or from a typical piece of your own
///       data (at least 8 bytes, the most common parts at the end).
/// @param {Id.Buffer} buffer
/// @param {Real} [offset]
/// @param {Real} [size] -1 = to the end of the buffer
/// @returns {Real} its number, or a negative CompressError
function compress_dictionary_load(_buffer, _offset = 0, _size = -1) { return __compress_dictionary_load(_buffer, _offset, _size); }

/// @func compress_dictionary_train(buffer, sizes, [max_size], [level])
/// @desc Learns what many small messages have in common. Do it while you develop, save the result and ship it with the game: both
///       sides need the same one. It can take seconds; compress_dictionary_train_async does it in the background.
/// @param {Id.Buffer} buffer all samples, one after the other
/// @param {Array<Real>} sizes of each sample, in bytes. Some hundreds are good, at least 8 bytes each
/// @param {Real} [max_size] of the dictionary: 256 bytes to 16 MB. The samples should be about 100 times as many bytes
/// @param {Real} [level] that the dictionary will be used with
/// @returns {Real} its number, or a negative CompressError
function compress_dictionary_train(_buffer, _sizes, _max_size = 16384, _level = undefined) { return __compress_dictionary_train(_buffer, _sizes, _max_size, _level ?? -1000); }

/// @func compress_dictionary_to_buffer(dictionary)
/// @desc Its bytes, to save them with buffer_save or to send them.
/// @param {Real} dictionary
/// @returns {Id.Buffer} a new buffer, or -1
function compress_dictionary_to_buffer(_dictionary) { return __compress_take(__compress_hold_dictionary(_dictionary)); }

// ------------------------------------------------------------------------------------------------------------------ streams

/// @func compress_stream_pack([format], [level], [dictionary], [checksum], [total])
/// @desc Packs data that comes in pieces: compress_stream_write, compress_stream_read, at last compress_stream_finish.
/// @param {Real} [format] a CompressFormat
/// @param {Real} [level]
/// @param {Real} [dictionary]
/// @param {Bool} [checksum]
/// @param {Real} [total] bytes that will come, if you know it: the result then says its size. -1 = unknown
/// @returns {Real} its number, or a negative CompressError. Free it with compress_stream_destroy
function compress_stream_pack(_format = CompressFormat.Zstd, _level = undefined, _dictionary = 0, _checksum = true, _total = -1)
{
    return __compress_stream_pack(_format, _level ?? -1000, _dictionary, _checksum, _total);
}

/// @func compress_stream_unpack([max_size], [dictionary])
/// @desc Unpacks data that comes in pieces, in both formats.
/// @param {Real} [max_size] more unpacked bytes than this are refused; -1 = compress_get_limit()
/// @param {Real} [dictionary]
/// @returns {Real} its number, or a negative CompressError. Free it with compress_stream_destroy
function compress_stream_unpack(_max_size = -1, _dictionary = 0) { return __compress_stream_unpack(_max_size, _dictionary); }

/// @func compress_stream_write(stream, buffer, [offset], [size])
/// @desc The next bytes. It takes all of them.
/// @param {Real} stream
/// @param {Id.Buffer} buffer
/// @param {Real} [offset]
/// @param {Real} [size] -1 = to the end of the buffer
/// @returns {Real} their number, or a negative CompressError
function compress_stream_write(_stream, _buffer, _offset = 0, _size = -1) { return __compress_stream_write(_stream, _buffer, _offset, _size); }

/// @func compress_stream_read(stream, buffer, [offset], [size])
/// @desc Fetches bytes of the result.
/// @param {Real} stream
/// @param {Id.Buffer} buffer it doesn't grow
/// @param {Real} [offset]
/// @param {Real} [size] at most so many; -1 = to the end of the buffer
/// @returns {Real} the bytes read (0 = it needs more input, or it is finished), or a negative CompressError
function compress_stream_read(_stream, _buffer, _offset = 0, _size = -1)
{
    var _n = __compress_stream_read(_stream, _buffer, _offset, _size);
    if (_n >= 0) buffer_set_used_size(_buffer, _offset + _n);
    return _n;
}

// ---------------------------------------------------------------------------------------------------------- in the background
//
// These return a number above 0, or a negative CompressError (then no callback comes). The data is copied at once: the buffer
// can be changed or deleted right away. callback(result) comes once, in a later frame, with a struct:
//     task         the number
//     success      false: code (a CompressError) and message say why
//     buffer       the new buffer of compress_pack_async and compress_unpack_async: delete it yourself. -1 for the others
//     dictionary   of compress_dictionary_train_async. 0 for the others
//     bytes_in, bytes_out
// Without a callback, ask compress_task_is_finished and fetch the same struct with compress_task_result.

/// @func compress_pack_async(buffer, offset, size, [callback], [format], [level], [dictionary], [checksum])
/// @param {Id.Buffer} buffer
/// @param {Real} offset
/// @param {Real} size -1 = to the end of the buffer
/// @param {Function} [callback]
/// @param {Real} [format] a CompressFormat
/// @param {Real} [level]
/// @param {Real} [dictionary]
/// @param {Bool} [checksum]
/// @returns {Real} a task, or a negative CompressError
function compress_pack_async(_buffer, _offset, _size, _callback = undefined, _format = CompressFormat.Zstd, _level = undefined, _dictionary = 0, _checksum = true)
{
    return __compress_task_pack(_buffer, _offset, _size, _format, _level ?? -1000, _dictionary, _checksum, __compress_finish(_callback));
}

/// @func compress_unpack_async(buffer, [callback], [max_size], [dictionary], [offset], [size])
/// @param {Id.Buffer} buffer
/// @param {Function} [callback]
/// @param {Real} [max_size] more unpacked bytes than this are refused; -1 = compress_get_limit()
/// @param {Real} [dictionary]
/// @param {Real} [offset]
/// @param {Real} [size] -1 = to the end of the buffer
/// @returns {Real} a task, or a negative CompressError
function compress_unpack_async(_buffer, _callback = undefined, _max_size = -1, _dictionary = 0, _offset = 0, _size = -1)
{
    return __compress_task_unpack(_buffer, _offset, _size, _max_size, _dictionary, __compress_finish(_callback));
}

/// @func compress_file_pack_async(source, destination, [callback], [format], [level], [dictionary], [checksum])
/// @desc From file to file, piece by piece: also files larger than the memory. The destination appears, or is replaced, only when
///       all went well. Not on HTML5, which has no files.
/// @param {String} source an included file or one in the save folder
/// @param {String} destination in the save folder
/// @param {Function} [callback]
/// @param {Real} [format] a CompressFormat
/// @param {Real} [level]
/// @param {Real} [dictionary]
/// @param {Bool} [checksum]
/// @returns {Real} a task, or a negative CompressError
function compress_file_pack_async(_source, _destination, _callback = undefined, _format = CompressFormat.Zstd, _level = undefined, _dictionary = 0, _checksum = true)
{
    return __compress_task_file_pack(_source, _destination, _format, _level ?? -1000, _dictionary, _checksum, __compress_finish(_callback));
}

/// @func compress_file_unpack_async(source, destination, [callback], [max_size], [dictionary])
/// @param {String} source
/// @param {String} destination
/// @param {Function} [callback]
/// @param {Real} [max_size] a larger unpacked file is refused; -1 = compress_get_limit()
/// @param {Real} [dictionary]
/// @returns {Real} a task, or a negative CompressError
function compress_file_unpack_async(_source, _destination, _callback = undefined, _max_size = -1, _dictionary = 0)
{
    return __compress_task_file_unpack(_source, _destination, _max_size, _dictionary, __compress_finish(_callback));
}

/// @func compress_dictionary_train_async(buffer, sizes, [callback], [max_size], [level])
/// @desc compress_dictionary_train in the background. It can't show its progress, and cancelling waits for its end.
/// @param {Id.Buffer} buffer
/// @param {Array<Real>} sizes
/// @param {Function} [callback]
/// @param {Real} [max_size]
/// @param {Real} [level]
/// @returns {Real} a task, or a negative CompressError
function compress_dictionary_train_async(_buffer, _sizes, _callback = undefined, _max_size = 16384, _level = undefined)
{
    return __compress_task_train(_buffer, _sizes, _max_size, _level ?? -1000, __compress_finish(_callback));
}

/// @func compress_task_result(task)
/// @desc The struct that a callback gets, for a task that was started without one. It forgets the task: call it once.
/// @param {Real} task
/// @returns {Struct} undefined while it isn't finished, or if it isn't known
function compress_task_result(_task)
{
    var _status = compress_task_get_status(_task);
    if (_status < CompressStatus.Done) return undefined;
    var _result = { task: _task, success: _status == CompressStatus.Done, code: __compress_task_error_code(_task), message: __compress_task_error(_task), buffer: -1, dictionary: 0, bytes_in: __compress_task_bytes(_task, false), bytes_out: __compress_task_bytes(_task, true) };
    if (_result.success)
    {
        var _kind = __compress_task_kind(_task);
        if (_kind <= 1) _result.buffer = __compress_take(__compress_hold_task(_task));
        if (_kind == 4) _result.dictionary = __compress_task_dictionary(_task);
        if ((_kind <= 1 && _result.buffer < 0) || (_kind == 4 && _result.dictionary <= 0))
        {
            _result.success = false;
            _result.code = compress_last_error_code();
            _result.message = compress_last_error();
        }
    }
    compress_task_destroy(_task);
    return _result;
}

/// @ignore
function __compress_finish(_callback)
{
    if (_callback == undefined) return undefined;
    return method({ callback: _callback }, function(_task, _status, _message)
    {
        var _f = callback, _result = compress_task_result(_task);
        _f(_result);
    });
}

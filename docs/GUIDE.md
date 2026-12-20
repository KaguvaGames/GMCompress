# GMCompress: the guide

1. [Pack and unpack](#1-pack-and-unpack)
2. [Which format, which level](#2-which-format-which-level)
3. [Data you don't trust](#3-data-you-dont-trust)
4. [In the background](#4-in-the-background)
5. [Files](#5-files)
6. [Network messages and dictionaries](#6-network-messages-and-dictionaries)
7. [Streams: data in pieces](#7-streams-data-in-pieces)
8. [Errors](#8-errors)
9. [All functions](#9-all-functions)
10. [Platforms](#10-platforms)

Words used here: to *pack* is to compress, to *unpack* is to decompress. *Zstandard* and *LZ4* are the two formats.

## 1. Pack and unpack

```gml
// pack
var _b = buffer_create(1024, buffer_grow, 1);
buffer_write(_b, buffer_text, json_stringify(global.save));
var _packed = compress_pack(_b, 0, buffer_tell(_b));
buffer_save(_packed, "save.zst");
buffer_delete(_packed);
buffer_delete(_b);

// unpack
var _packed = buffer_load("save.zst"), _b = compress_unpack(_packed);
buffer_delete(_packed);
if (_b < 0) show_debug_message(compress_last_error());   // damaged, cut short, too large...
else
{
    global.save = json_parse(buffer_read(_b, buffer_text));
    buffer_delete(_b);
}
```

- The new buffer has exactly the size of the result, and reading starts at its beginning.
- For a growing buffer give `buffer_tell` as the size: such a buffer is larger than what you wrote.
- `compress_unpack` finds out by itself whether it is Zstandard or LZ4. It doesn't read what `buffer_compress` made, and says so: keep `buffer_decompress` for old saves.
- `compress_into` and `compress_unpack_into` write into a buffer that you already have, so nothing is created or deleted. `compress_bound` tells how much room packing can need.
- Short texts for an ini file, JSON or a web address: `compress_pack_string` and `compress_unpack_string`.

**HTML5:** some browsers need a moment for the WebAssembly at the start of the game. Wait until `compress_is_ready()` is true. It is always true on the other platforms.

## 2. Which format, which level

| You want | Take |
|---|---|
| small results, quickly | Zstandard, the default (level 3) |
| the smallest result; packing may take long (data you ship, or save in the background) | Zstandard, level 15 to 19. 20 to 22 need much memory |
| the least time, above all for unpacking | LZ4 |
| LZ4, packed once and unpacked often | LZ4, level 9 to 12 |

- A higher level changes the time for **packing** only. Unpacking takes about the same for all levels.
- Levels below 0 pack faster than level 1 and give larger results.
- Pictures (PNG, JPG), sounds (OGG) and everything else that is already packed don't get smaller.

## 3. Data you don't trust

A file that a player changed, or a message from the network, can say that it unpacks to a terabyte, or really do so: 30 MB of zeros fit in 1 KB. So every unpacking has a limit. What is larger gives `CompressError.TooLarge`, and the memory is never filled first.

```gml
compress_set_limit(20000000);                     // for everything: your largest save has 5 MB
var _b = compress_unpack(_packet_data, 65536);    // or for this one call
```

- The limit is 256 MB at the start. Set it to what your game's data can reach.
- `compress_unpack_into` and `compress_packet_unpack` use the size of your buffer.
- Packed data ends with a checksum (XXH32 or XXH64), so damage is noticed. Without it (`checksum` = false) the result is 4 bytes smaller and some damage gives wrong bytes instead of an error. In both cases nothing is ever written outside the buffers.
- **A checksum is no protection against cheats.** Whoever changes a save can work out the right one. Use a keyed hash for that.

## 4. In the background

Functions ending in `_async` return at once and do the work on another thread.

```gml
task = compress_pack_async(buffer, 0, buffer_tell(buffer), function(_r)
{
    if (!_r.success) return show_debug_message(_r.message);
    buffer_save(_r.buffer, "save.zst");
    buffer_delete(_r.buffer);          // it is yours
});
buffer_delete(buffer);                 // allowed: the task has its own copy

// while it runs
draw_text(10, 10, $"Saving {round(compress_task_get_progress(task) * 100)} %");
```

The callback gets one struct:

| | |
|---|---|
| `task` | the number that the function returned |
| `success`, `code`, `message` | whether it worked, the `CompressError`, and the reason in words |
| `buffer` | the result. Delete it when you are done. -1 for files, trainings and failures |
| `dictionary` | the result of `compress_dictionary_train_async`, or 0 |
| `bytes_in`, `bytes_out` | sizes before and after |

- It is called exactly once, in a later frame, also after an error or `compress_task_cancel`. Never after `compress_task_destroy`.
- Without a callback, look at `compress_task_is_finished(task)` and fetch the same struct with `compress_task_result(task)`. Do that for every such task, or call `compress_task_destroy`: until then its result stays in memory.
- There are up to 4 threads, and one less than the processor has. `compress_set_threads` changes that. With 0 the work is done in slices on the game's thread, `compress_set_frame_budget` milliseconds in each frame.
- `compress_task_wait` stops the game until the task is done, for a save just before the game ends.

## 5. Files

```gml
compress_file_pack_async("replay.bin", "replay.zst", function(_r) { show_debug_message(_r.success ? "done" : _r.message); });
compress_file_unpack_async("level.zst", "level.bin", undefined, 50000000);
```

- It works in pieces, so the file may be larger than the memory. Other people's files need a limit too: the disk can fill as well.
- The new file gets its name at the very end. After an error, a cancel or a crash the old file is still there, whole.
- Tasks that use the same file run in the order you started them: you may pack a file and unpack the result in the next line.
- At the end of the game, files being written are finished (for up to 10 seconds).
- Relative names work as in GameMaker: first the save folder, then the included files. **Android:** included files stay inside the APK. Save a copy first (`buffer_load`, `buffer_save`). **HTML5** has no files: `CompressError.NotSupported`.

## 6. Network messages and dictionaries

A message of 50 bytes holds too little to find repetitions in. A **dictionary** solves this: it knows beforehand what your messages look like.

**While you develop**, collect messages and train:

```gml
// wherever you send, for some minutes of play
buffer_copy(message, 0, _size, samples, samples_size);
samples_size += _size;
array_push(sizes, _size);

// at the end
var _d = compress_dictionary_train(samples, sizes, 8192), _bytes = compress_dictionary_to_buffer(_d);
buffer_save(_bytes, "messages.dict");        // add this file to the Included Files
```

**In the game**, on both sides:

```gml
var _f = buffer_load("messages.dict");
words = compress_dictionary_load(_f);
buffer_delete(_f);

// send
var _n = compress_packet_pack(message, 0, _size, wire, 0, CompressFormat.Zstd, undefined, words);
network_send_udp_raw(socket, ip, port, wire, _n);

// receive
var _n = compress_packet_unpack(async_load[? "buffer"], 0, async_load[? "size"], message, 0, words);
if (_n < 0) exit;   // not one of ours
```

- `compress_packet_pack` adds one byte, and never more: what can't be packed is sent as it is. `wire` needs room for `_size + 1` bytes.
- These messages have no checksum, to save bytes. A damaged one gives an error or wrong bytes, so check the values that you read, as with any message.
- Both sides need **the same** dictionary. Ship a new one only together with a new version of the protocol.
- Good training: some hundred messages or more, about 100 times as many bytes as the dictionary, from different situations. 4 to 16 KB is a good size.
- It is the same with many small save parts or chunks: `compress_pack` takes a dictionary too.
- Any typical piece of your data can be a dictionary as well: `compress_dictionary_load(buffer)`. It helps less than a trained one, and Zstandard data doesn't say that it needs it, so a forgotten one shows as `DamagedData` instead of `WrongDictionary`.

Two messages in one network package need a size in front of each: `compress_packet_unpack` wants exactly the size that `compress_packet_pack` returned.

## 7. Streams: data in pieces

For data that is made or arrives bit by bit, and when the whole doesn't fit in the memory.

```gml
stream = compress_stream_pack();
compress_stream_write(stream, piece);                       // as often as you like
var _n = compress_stream_read(stream, out);                 // 0 = nothing is ready yet
...
compress_stream_finish(stream);
while (!compress_stream_is_finished(stream)) { _n = compress_stream_read(stream, out); /* use them */ }
compress_stream_destroy(stream);
```

`compress_stream_unpack` is the other way round, with a limit for all of its output together.

- A stream keeps what it is given until you read it. Read often.
- **A connection** where nothing gets lost (TCP, WebSocket) can be one long stream: write a message, call `compress_stream_flush`, read, send. Each message then profits from all before it.
- `total`: if you know the size beforehand, the packed data will say it.

## 8. Errors

Functions that fail return a negative number (`undefined` where a text or a struct is expected). `compress_last_error()` says why in words and `compress_last_error_code()` gives the number, both about the last call.

| CompressError | | |
|---|---|---|
| `Ok` | 0 | |
| `InvalidHandle` | -1 | no such task, stream or dictionary, or not any more |
| `InvalidArgument` | -2 | a value that makes no sense |
| `OutOfMemory` | -3 | |
| `NotFinished` | -4 | the task has no result yet |
| `NotSupported` | -5 | not on this platform |
| `FileNotFound` | -6 | |
| `FileFailed` | -7 | it can't be read or written |
| `DamagedData` | -8 | |
| `CutShort` | -9 | the data ends too early |
| `TooLarge` | -10 | unpacked, it is larger than the limit |
| `WrongDictionary` | -11 | it needs a dictionary, or another one |
| `UnknownFormat` | -12 | neither Zstandard nor LZ4 |
| `BufferTooSmall` | -13 | |
| `Cancelled` | -14 | |
| `TrainingFailed` | -15 | too few samples, or they have nothing in common |

## 9. All functions

`[ ]` may be left out. `size` -1 = to the end of the buffer. `format` is `CompressFormat.Zstd` or `.Lz4`. `level` `undefined` = the default one. `dictionary` 0 = none. `max_size` -1 = `compress_get_limit()`.

**At once**

| | Returns |
|---|---|
| `compress_pack(buffer, offset, size, [format], [level], [dictionary], [checksum])` | a new buffer, or -1 |
| `compress_unpack(buffer, [max_size], [dictionary], [offset], [size])` | a new buffer, or -1 |
| `compress_into(buffer, offset, size, destination, destination_offset, [format], [level], [dictionary], [checksum])` | bytes written |
| `compress_unpack_into(buffer, offset, size, destination, destination_offset, [dictionary])` | bytes written |
| `compress_get_info(buffer, [offset], [size])` | a struct: `format`, `unpacked_size` (-1 = it doesn't say), `packed_size`, `checksum`, `dictionary_id`, `frames` |
| `compress_pack_string(text, [format], [level])` | a text |
| `compress_unpack_string(text, [max_size])` | the text |
| `compress_checksum(buffer, offset, size, [kind])` | a text of hexadecimal digits: `CompressChecksum.XXH64` (the default) or `.XXH32` |
| `compress_bound(format, size)` | the most bytes that `compress_into` can write |

**Messages and dictionaries**

| | Returns |
|---|---|
| `compress_packet_pack(buffer, offset, size, destination, destination_offset, [format], [level], [dictionary])` | bytes written |
| `compress_packet_unpack(buffer, offset, size, destination, destination_offset, [dictionary])` | bytes written |
| `compress_dictionary_train(buffer, sizes, [max_size], [level])` | a dictionary |
| `compress_dictionary_load(buffer, [offset], [size])` | a dictionary |
| `compress_dictionary_to_buffer(dictionary)` | a new buffer |
| `compress_dictionary_get_id(dictionary)` | the number that packed data names |
| `compress_dictionary_get_size(dictionary)` | bytes |
| `compress_dictionary_destroy(dictionary)` | 0. Tasks and streams that use it go on |

**In the background**

| | Returns |
|---|---|
| `compress_pack_async(buffer, offset, size, [callback], [format], [level], [dictionary], [checksum])` | a task |
| `compress_unpack_async(buffer, [callback], [max_size], [dictionary], [offset], [size])` | a task |
| `compress_file_pack_async(source, destination, [callback], [format], [level], [dictionary], [checksum])` | a task |
| `compress_file_unpack_async(source, destination, [callback], [max_size], [dictionary])` | a task |
| `compress_dictionary_train_async(buffer, sizes, [callback], [max_size], [level])` | a task. No progress, and a cancel waits for its end |
| `compress_task_result(task)` | the struct of section 4, once; `undefined` before |
| `compress_task_get_status(task)` | a `CompressStatus`: `None`, `Waiting`, `Running`, `Done`, `Failed`, `Cancelled` |
| `compress_task_is_finished(task)` | true or false |
| `compress_task_get_progress(task)` | 0 to 1 |
| `compress_task_cancel(task)` | false = it had already finished |
| `compress_task_destroy(task)` | 0. No callback comes any more |
| `compress_task_wait(task, milliseconds)` | true = finished. -1 = as long as it takes |

**Streams**

| | Returns |
|---|---|
| `compress_stream_pack([format], [level], [dictionary], [checksum], [total])` | a stream |
| `compress_stream_unpack([max_size], [dictionary])` | a stream |
| `compress_stream_write(stream, buffer, [offset], [size])` | the bytes taken: all of them |
| `compress_stream_read(stream, buffer, [offset], [size])` | bytes read |
| `compress_stream_available(stream)` | bytes that can be read now |
| `compress_stream_flush(stream)` | 0. All that was written can now be read |
| `compress_stream_finish(stream)` | 0. No more will be written |
| `compress_stream_is_finished(stream)` | true = all was read, or it failed |
| `compress_stream_total_in(stream)`, `compress_stream_total_out(stream)` | bytes so far |
| `compress_stream_destroy(stream)` | 0 |

**The rest**

| | |
|---|---|
| `compress_set_limit(bytes)`, `compress_get_limit()` | the largest unpacked size |
| `compress_level_min(format)`, `compress_level_max(format)`, `compress_level_default(format)` | |
| `compress_set_threads(count)` | -1 = automatic, 0 = none. Returns the number in use |
| `compress_set_frame_budget(milliseconds)` | without threads, the time that tasks may take in a frame. Default 4 |
| `compress_get_state()` | a struct: `threads`, `web_workers`, `tasks`, `streams`, `dictionaries` in use. Good for finding what you forgot to free |
| `compress_is_ready()` | see section 1 |
| `compress_last_error()`, `compress_last_error_code()` | |
| `compress_get_version()`, `compress_library_version(format)` | texts |
| `compress_shutdown()` | ends and frees everything. It runs by itself at the end of the game, and the extension can be used again afterwards |

## 10. Platforms

- Packed data is the same on all platforms, byte for byte, and can be unpacked on every other.
- **HTML5:** tasks run in Web Workers where the page allows them, and else in slices. A worker answers between two frames, so `compress_task_wait` returns false at once. No special server headers are needed.
- The official programs read the results: `zstd -d save.zst`, `lz4 -d save.lz4`, with `-D messages.dict` for a dictionary. Only the messages of `compress_packet_pack` have a format of their own: one byte that says how it was packed, the size if needed, and a block of Zstandard or LZ4.

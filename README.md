# GMCompress

Zstandard and LZ4 for GameMaker: smaller saves, levels and network messages, packed in a fraction of the time that `buffer_compress` needs. Every function starts with `compress_`.

- **Buffers:** whole or a part, with levels from very fast to very small.
- **In the background:** on other threads, with progress, cancel and a callback.
- **Network messages:** a dictionary that learned from your messages makes even tiny ones smaller, and only one byte is added.
- **Streams and files:** piece by piece, also larger than the memory.
- **Safe with bad data:** a limit for the unpacked size, checksums, and clear errors. A few bytes from a stranger can't fill your memory.
- **Packed here, unpacked there:** Windows, macOS, Linux, Android, iOS and HTML5 read each other's data. The programs `zstd` and `lz4` read it too.

```gml
// like buffer_compress
var _packed = compress_pack(buffer, 0, buffer_tell(buffer));
var _back = compress_unpack(_packed);
if (_back < 0) show_debug_message(compress_last_error());

// a save game, without a hitch
compress_pack_async(buffer, 0, buffer_tell(buffer), function(_r)
{
    if (_r.success) buffer_save(_r.buffer, "save.zst");
    if (_r.buffer >= 0) buffer_delete(_r.buffer);
});

// data from another player: never more than 64 KB
var _level = compress_unpack(received, 65536);

// a network message, with a dictionary that both sides have
var _n = compress_packet_pack(message, 0, _size, wire, 0, CompressFormat.Zstd, undefined, words);
```

![Size and speed beside buffer_compress](docs/pictures/compare.png)

[The guide](docs/GUIDE.md) explains every function. [Notes for developers](docs/HANDOFF.md) say how it is built and tested.

## When to use it

**A good choice for:**

- Packing big saves or levels without a pause: 0.5 ms against 3.7 ms with buffer_compress for 210 KB on a Pixel 9.
- Web games, where GameMaker's own buffer_compress is slow: 1.1 ms against 48 ms for the same save.
- Many small text messages with a shared dictionary, and data from strangers, thanks to a size limit.

**Better with something else:**

- A save of up to about 100 KB now and then: buffer_compress is built in, takes a few milliseconds and packs about as small.
- Many tiny messages one by one on Android: each call costs 0.14 to 0.19 ms there, so buffer_compress is quicker.
- Zip or 7z archives: this packs single files and buffers, so for desktop games look at ICompression.

## Is buffer_compress good enough?

Often, yes. It is part of GameMaker and needs no extension.

**Stay with `buffer_compress` when** you pack up to some 100 KB now and then, such as a save at a checkpoint: that takes a few milliseconds, and the result is about as small.

**GMCompress is worth it when**

- you pack often or much, and it must not cost a frame: Zstandard level 3 packs 5 to 12 times as fast, for a result that is 4 to 18 % larger. Level 9 takes about as long as `buffer_compress` or less, and its result is as small or up to 9 % smaller. And the background functions take none of the game's time;
- you send many small messages as text: `buffer_compress` makes messages of 50 to 100 bytes *larger*, a dictionary halves them. Binary messages that are already tight gain little (10 % here), because positions and angles look like chance. A call to an extension has its price too: one tiny message unpacks in about 4 microseconds here and in 1 with `buffer_decompress`;
- your game runs in a browser: `buffer_compress` is JavaScript there and slow. The save below took it 48 ms, and Zstandard level 3 just 1.1 ms;
- data comes from other people: `buffer_decompress` has no limit for the size;
- you ship or download data that should be as small as possible: level 19 takes 3 to 26 times as long to pack as `buffer_compress`, but the result is 6 to 27 % smaller and unpacks quickly;
- the data must be read or made by other programs or servers.

### Measured

The save is JSON text, the tile map has 4 bytes a tile, the pixels are a picture with 4 bytes each. The messages are packed one by one. Times are the best of several tries in the demo (VM build), with buffers made and deleted as a game would.

Windows and HTML5 (headless Edge) ran on a laptop from 2017 with an i7-7700HQ; macOS, the Android emulator and the iOS simulator on a Mac mini M1; Linux in a virtual machine on another PC. So compare inside one table, not between platforms. On Windows and HTML5 nothing else of ours ran meanwhile; the other machines may have been busy with other work.

**Packed size** (part of the raw size, smaller is better)

| | Save (JSON)<br>210,310 bytes | Tile map<br>1,048,576 bytes | Pixels<br>921,600 bytes | Binary messages<br>68,400 bytes | JSON messages<br>12,124 bytes |
|---|---:|---:|---:|---:|---:|
| buffer_compress | 15.1 % | 6.2 % | 60.3 % | 108.0 % | 109.8 % |
| LZ4 | 26.5 % | 13.6 % | 83.5 % | 100.9 % | 101.8 % |
| LZ4 level 9 | 17.8 % | 6.6 % | 70.8 % | 100.9 % | 101.8 % |
| Zstandard 1 | 16.9 % | 7.4 % | 68.3 % | 100.9 % | 101.8 % |
| Zstandard 3 | 17.7 % | 7.4 % | 62.6 % | 100.9 % | 101.8 % |
| Zstandard 9 | 13.8 % | 5.8 % | 60.2 % | 100.9 % | 101.8 % |
| Zstandard 19 | 12.3 % | 4.5 % | 56.4 % | 100.9 % | 101.8 % |
| Zstandard 3 + dictionary | | | | 90.0 % | 47.4 % |
| LZ4 + dictionary | | | | 99.3 % | 41.2 % |

**Time to pack / unpack**, in milliseconds

| Windows | Save (JSON) | Tile map | Pixels |
|---|---:|---:|---:|
| buffer_compress | 6.08 / 0.56 | 25.0 / 3.97 | 50.5 / 5.88 |
| LZ4 | 0.43 / 0.13 | 1.33 / 0.85 | 2.39 / 0.93 |
| LZ4 level 9 | 8.06 / 0.12 | 81.3 / 0.79 | 35.0 / 1.15 |
| Zstandard 1 | 0.68 / 0.36 | 2.20 / 1.52 | 3.90 / 2.20 |
| Zstandard 3 | 0.89 / 0.36 | 2.44 / 1.53 | 10.9 / 2.71 |
| Zstandard 9 | 6.25 / 0.28 | 15.4 / 1.17 | 27.1 / 2.74 |
| Zstandard 19 | 138 / 0.30 | 530 / 0.87 | 217 / 4.16 |

| macOS | Save (JSON) | Tile map | Pixels |
|---|---:|---:|---:|
| buffer_compress | 2.87 / 0.15 | 12.1 / 0.54 | 26.8 / 1.95 |
| LZ4 | 0.25 / 0.11 | 0.94 / 0.50 | 1.20 / 0.39 |
| LZ4 level 9 | 4.00 / 0.09 | 42.8 / 0.38 | 17.0 / 0.55 |
| Zstandard 1 | 0.31 / 0.17 | 1.10 / 0.63 | 1.65 / 0.86 |
| Zstandard 3 | 0.38 / 0.17 | 1.16 / 0.63 | 3.74 / 1.09 |
| Zstandard 9 | 2.76 / 0.13 | 7.57 / 0.44 | 10.1 / 1.09 |
| Zstandard 19 | 61.4 / 0.13 | 238 / 0.33 | 92.5 / 1.75 |

| Linux | Save (JSON) | Tile map | Pixels |
|---|---:|---:|---:|
| buffer_compress | 5.72 / 0.60 | 23.7 / 2.38 | 51.3 / 6.28 |
| LZ4 | 0.48 / 0.16 | 1.53 / 0.82 | 2.42 / 0.71 |
| LZ4 level 9 | 8.51 / 0.15 | 89.1 / 0.71 | 37.2 / 0.89 |
| Zstandard 1 | 0.69 / 0.31 | 2.16 / 1.25 | 3.27 / 1.51 |
| Zstandard 3 | 0.88 / 0.31 | 2.53 / 1.25 | 10.8 / 1.98 |
| Zstandard 9 | 5.90 / 0.26 | 16.5 / 1.04 | 30.9 / 2.02 |
| Zstandard 19 | 148 / 0.31 | 606 / 0.92 | 287 / 3.40 |

| Android emulator | Save (JSON) | Tile map | Pixels |
|---|---:|---:|---:|
| buffer_compress | 3.01 / 0.29 | 13.4 / 0.95 | 27.6 / 3.38 |
| LZ4 | 0.40 / 0.23 | 1.08 / 0.61 | 1.36 / 0.50 |
| LZ4 level 9 | 4.23 / 0.22 | 45.3 / 0.54 | 18.6 / 0.65 |
| Zstandard 1 | 0.46 / 0.27 | 1.28 / 0.72 | 1.84 / 0.99 |
| Zstandard 3 | 0.53 / 0.27 | 1.34 / 0.73 | 4.16 / 1.16 |
| Zstandard 9 | 2.95 / 0.25 | 8.10 / 0.59 | 11.2 / 1.15 |
| Zstandard 19 | 66.8 / 0.27 | 256 / 0.51 | 123 / 1.71 |

| iOS simulator | Save (JSON) | Tile map | Pixels |
|---|---:|---:|---:|
| buffer_compress | 3.27 / 0.21 | 15.6 / 1.00 | 29.5 / 2.20 |
| LZ4 | 0.30 / 0.14 | 1.04 / 0.62 | 1.36 / 0.49 |
| LZ4 level 9 | 4.36 / 0.13 | 51.4 / 0.54 | 18.7 / 0.67 |
| Zstandard 1 | 0.36 / 0.21 | 1.22 / 0.77 | 1.90 / 1.03 |
| Zstandard 3 | 0.44 / 0.21 | 1.30 / 0.77 | 4.20 / 1.29 |
| Zstandard 9 | 3.16 / 0.18 | 8.33 / 0.58 | 17.0 / 1.31 |
| Zstandard 19 | 82.4 / 0.19 | 309 / 0.45 | 175 / 2.01 |

| HTML5 | Save (JSON) | Tile map | Pixels |
|---|---:|---:|---:|
| buffer_compress | 48.4 / 3.60 | 974 / 12.7 | 558 / 40.6 |
| LZ4 | 1.00 / 0.40 | 2.60 / 1.40 | 4.20 / 1.20 |
| LZ4 level 9 | 18.8 / 0.40 | 198 / 2.20 | 69.2 / 1.50 |
| Zstandard 1 | 0.90 / 0.60 | 2.70 / 1.70 | 8.40 / 3.70 |
| Zstandard 3 | 1.10 / 0.50 | 3.20 / 1.80 | 15.4 / 3.40 |
| Zstandard 9 | 17.5 / 0.80 | 36.3 / 1.30 | 144 / 4.70 |
| Zstandard 19 | 452 / 1.30 | 1524 / 1.30 | 657 / 8.80 |

**Time to pack / unpack one message**, in microseconds (JSON, 56 bytes on average)

| | Windows | macOS | Linux | Android emulator | iOS simulator | HTML5 |
|---|---:|---:|---:|---:|---:|---:|
| buffer_compress | 9.1 / 1.1 | 4.2 / 0.5 | 12.3 / 1.9 | 4.4 / 0.6 | 25.7 / 1.5 | 211.0 / 53.0 |
| LZ4 | 4.6 / 3.6 | 2.1 / 1.6 | 11.6 / 9.0 | 108.7 / 119.7 | 12.1 / 11.5 | 10.5 / 3.2 |
| Zstandard 3 + dictionary | 6.6 / 4.3 | 2.5 / 1.7 | 16.5 / 11.2 | 139.6 / 125.5 | 21.8 / 17.5 | 8.7 / 6.8 |
| LZ4 + dictionary | 4.6 / 3.7 | 2.1 / 1.6 | 12.5 / 9.8 | 136.2 / 132.1 | 33.4 / 29.3 | 7.3 / 3.6 |

**What one call costs**, in microseconds, with 32 bytes

| | Windows | macOS | Linux | Android emulator | iOS simulator | HTML5 |
|---|---:|---:|---:|---:|---:|---:|
| `compress_get_limit` | 0.18 | 0.09 | 0.52 | 2.12 | 11.32 | 0.20 |
| `buffer_compress` | 6.36 | 3.11 | 9.21 | 3.79 | 26.42 | 211.80 |
| `buffer_decompress` | 1.07 | 0.64 | 2.38 | 0.60 | 1.50 | 33.70 |
| `compress_pack` Zstandard | 7.61 | 3.01 | 18.05 | 168.88 | 33.55 | 10.90 |
| `compress_pack` LZ4 | 6.36 | 2.83 | 16.64 | 169.16 | 37.88 | 8.80 |
| `compress_unpack` Zstandard | 5.87 | 2.54 | 15.18 | 168.06 | 34.89 | 7.40 |
| `compress_packet_pack` LZ4 | 4.29 | 1.95 | 11.35 | 122.66 | 24.29 | 2.80 |
| `compress_packet_unpack` LZ4 | 3.61 | 1.59 | 9.16 | 126.70 | 16.10 | 2.20 |

### On real phones

An iPhone 13 (iOS) and a Pixel 9 (Android), each running the demo's self-test.

| iPhone 13 | Save (JSON) | Tile map | Pixels |
|---|---:|---:|---:|
| buffer_compress | 2.90 / 0.18 | 12.1 / 0.81 | 26.4 / 1.90 |
| LZ4 | 0.28 / 0.14 | 0.94 / 0.56 | 1.14 / 0.44 |
| LZ4 level 9 | 3.86 / 0.12 | 41.6 / 0.44 | 16.6 / 0.59 |
| Zstandard 1 | 0.33 / 0.19 | 1.09 / 0.68 | 1.65 / 0.91 |
| Zstandard 3 | 0.39 / 0.19 | 1.14 / 0.68 | 3.69 / 1.14 |
| Zstandard 9 | 2.73 / 0.15 | 7.45 / 0.49 | 9.89 / 1.14 |
| Zstandard 19 | 58.0 / 0.16 | 228 / 0.40 | 85.0 / 1.84 |

| Pixel 9 | Save (JSON) | Tile map | Pixels |
|---|---:|---:|---:|
| buffer_compress | 3.69 / 0.19 | 15.2 / 0.75 | 28.7 / 2.74 |
| LZ4 | 0.39 / 0.26 | 1.20 / 0.71 | 1.46 / 0.62 |
| LZ4 level 9 | 4.36 / 0.27 | 50.3 / 0.64 | 17.9 / 0.83 |
| Zstandard 1 | 0.48 / 0.29 | 1.38 / 0.80 | 1.97 / 1.02 |
| Zstandard 3 | 0.52 / 0.29 | 1.42 / 0.78 | 4.46 / 1.32 |
| Zstandard 9 | 3.22 / 0.30 | 8.88 / 0.69 | 15.2 / 1.40 |
| Zstandard 19 | 66.5 / 0.33 | 260 / 0.81 | 131 / 1.93 |

**Time to pack / unpack one message**, in microseconds (JSON, 56 bytes on average)

| | iPhone 13 | Pixel 9 |
|---|---:|---:|
| buffer_compress | 19.0 / 0.9 | 5.3 / 0.7 |
| LZ4 | 16.6 / 15.9 | 140.0 / 138.5 |
| Zstandard 3 + dictionary | 15.6 / 14.7 | 136.6 / 135.3 |
| LZ4 + dictionary | 15.0 / 14.6 | 137.0 / 135.4 |

**What one call costs**, in microseconds, with 32 bytes

| | iPhone 13 | Pixel 9 |
|---|---:|---:|
| `compress_get_limit` | 5.60 | 3.51 |
| `buffer_compress` | 11.36 | 4.96 |
| `buffer_decompress` | 0.60 | 0.66 |
| `compress_pack` Zstandard | 21.42 | 183.47 |
| `compress_pack` LZ4 | 21.22 | 188.64 |
| `compress_unpack` Zstandard | 20.96 | 190.68 |
| `compress_packet_pack` LZ4 | 15.29 | 138.69 |
| `compress_packet_unpack` LZ4 | 14.87 | 142.19 |

`buffer_compress` is written in JavaScript in HTML5 games and makes other sizes there; LZ4's fast levels do too, see [Limits](#limits).

`python tools/data/tables.py` makes these tables from the logs of the self-test, which the demo writes on your own device.

## Results of the tests

The demo tests itself: good and damaged data, cut data, lies about the size, wrong arguments, dictionaries, streams, tasks, files, cancelling and shutting down.

| Platform | Checks passed | Failed | Where |
|---|---:|---:|---|
| Windows x64 | 1017 | 0 | a real PC |
| macOS arm64 | 1017 | 0 | a real Mac |
| Linux x64 | 1017 | 0 | Ubuntu in a virtual machine |
| Android arm64 | 1017 | 0 | the emulator |
| iOS | 1017 | 0 | the simulator |
| iOS | 1017 | 0 | a real iPhone 13 |
| Android arm64 | 1017 | 0 | a real Pixel 9 (Android 17) |
| HTML5 | 985 | 0 | Edge without a window; fewer checks, because there are no files |

- **Against the official programs:** the self-test unpacks files made by `zstd` 1.6.0 and `lz4` 1.11.1, and those programs unpacked the 40 files that the self-test packed on Windows, macOS, Linux and in the browser, without a difference. The files from Android and iOS (emulator, simulator, Pixel 9 and iPhone 13) have the same checksums as those from Windows.
- **The C++ alone:** more than 25,000 checks with random damage, with the address, undefined behaviour and thread sanitizers.

**Never tried:** a tablet, an Intel Mac, 32-bit and x86 Android, Firefox, Safari and Chrome, and games compiled with YYC.

## Install

Copy these into your project: the extensions `GMCompress` and `ExtensionCore`, and the scripts `GMCompress_API`, `GMCompress_Tools`, `ExtensionCore_api` and `ExtensionCore_exports`. GameMaker 2024.14.

With the game, give the text of [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt).

It adds to a game:

| | |
|---|---|
| Windows | 0.75 MB |
| macOS (Intel and Apple) | 2.15 MB |
| Linux | 1.33 MB |
| Android, for each kind of processor | 1.35 to 1.81 MB |
| HTML5 | 0.24 MB, 0.17 MB as it is sent (gzip) |

## Limits

- On Android, GameMaker sends every call with a buffer through Java. That cost 0.14 to 0.19 ms a call on a Pixel 9 (0.12 to 0.17 ms on the emulator), whatever the size; on an iPhone 13 it is 0.02 ms. For saves and levels it makes no difference. With many tiny messages per frame, put them in one buffer and pack that.
- Don't compare packed data between platforms, compare the unpacked data. LZ4's fast levels pack the same input into slightly different bytes in a browser (and on 32-bit devices), because the library works with other word sizes there. All of them unpack everywhere to the same data. Zstandard and LZ4 level 9 gave the same bytes on every platform tested.
- A dictionary trained in a browser can differ a little from one trained elsewhere from the same messages. Train once and give every player that one.
- It doesn't read what `buffer_compress` made. Keep `buffer_decompress` for old saves.
- The data is packed, not encrypted, and the checksum doesn't stop cheaters.
- A buffer holds 2 GB at most. `compress_packet_pack` takes 16 MB.
- `compress_dictionary_train_async` has no progress, and a cancel waits until it ends.
- An untrained dictionary (a piece of your own data) has no number in Zstandard's data. A wrong one then shows as `DamagedData`.
- LZ4's old "legacy" format and Zstandard's formats from before version 0.8 are refused.
- HTML5: no files. Each task on a Web Worker copies its data there and back. `compress_task_wait` can't wait for a worker.
- Android: included files must be copied to the save folder before `compress_file_*` can read them.

## Other extensions

- [gm-zstd](https://github.com/NordLandeW/gm-zstd) (MIT): Zstandard for whole buffers, Windows only.
- [ICompression](https://github.com/mionumbra/ICompression) (MIT): many formats, among them gzip, bzip2 and xz, and archives such as zip and 7z; Windows, macOS and Linux. Take it if you need archives.
- YoYo Games has none of its own (December 2026).

## Demo

[source/GMCompress_gml/GMCompress.yyp](source/GMCompress_gml/GMCompress.yyp)

| | |
|---|---|
| ![Network messages](docs/pictures/messages.png) | ![In the background](docs/pictures/background.png) |
| ![Damaged data](docs/pictures/damage.png) | ![Self-test](docs/pictures/tests.png) |

## Support

GMCompress is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

[LICENSE](LICENSE). Zstandard and LZ4 are used under their BSD licences: [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt). Their authors have nothing to do with GMCompress and don't recommend it.

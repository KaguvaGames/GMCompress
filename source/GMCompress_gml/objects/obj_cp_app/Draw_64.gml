draw_clear(DEMO_BACK);
if (page != undefined)
{
    page.draw();
    if (page != undefined)
    {
        demo_text(DEMO_W / 2, 14, page.title, DEMO_TEXT, 30, fa_center);
        if (demo_button(12, 8, 210, 50, "< Back to menu")) open_page("menu");
    }
    exit;
}
demo_text(DEMO_W / 2, 26, "GMCompress", c_white, 64, fa_center);
demo_text(DEMO_W / 2, 124, "Zstandard and LZ4 for GameMaker: smaller saves, levels and network messages, in less time", DEMO_SOFT, 26, fa_center);
var _cards = [
    ["compare", "Size and speed", "Beside buffer_compress, on a save,\na tile map, a picture and messages"],
    ["messages", "Network messages", "A dictionary makes\neven tiny messages smaller"],
    ["background", "In the background", "Packs 12 MB of pixels\nwhile the game goes on"],
    ["damage", "Damaged data", "Refused with a clear message,\nalso a bomb of 30 MB in 1 KB"],
    ["tests", "Self-test", "Unpacks files of the programs zstd and lz4,\nand damages thousands"]];
var _go = "";
for (var _i = 0; _i < 5; _i++)
{
    var _x = 70 + (_i mod 2) * 580, _y = 186 + (_i div 2) * 156;
    if (_i == 4) _x = 360;
    var _over = demo_mouse_in(_x, _y, 560, 142);
    demo_round(_x, _y, 560, 142, _over ? #2c3a55 : DEMO_PANEL, 24);
    demo_round(_x, _y + 22, 8, 98, demo_color(_i * 2), 6);
    demo_text(_x + 32, _y + 12, _cards[_i][1], c_white, 36);
    demo_text(_x + 32, _y + 62, _cards[_i][2], DEMO_SOFT, 24);
    if (_over && mouse_check_button_pressed(mb_left) && !autotest) _go = _cards[_i][0];
}
var _ready = compress_is_ready();
demo_text(DEMO_W / 2, 668, _ready ? $"{compress_get_version()} with Zstandard {compress_library_version(CompressFormat.Zstd)} and LZ4 {compress_library_version(CompressFormat.Lz4)}" : "One moment...", DEMO_SOFT, 20, fa_center);
if (_go != "" && _ready) open_page(_go);

/// The demo's controller: the menu, one page at a time, and the autotest
page = undefined;
tested = false;
page_w = 0;
page_h = 0;
draw_set_circle_precision(24);
display_set_gui_size(DEMO_W, DEMO_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(DEMO_W, DEMO_H);

// Unattended run: GMCOMPRESS_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser. Tests, then pictures of every
// page, then the log file, and the game ends
autotest = DEMO_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMCOMPRESS_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
order = ["tests", "compare", "menu", "messages", "background", "damage"];
turn = -1;
frames = 0;
shot = "";

open_page = function(_name)
{
    if (page != undefined) page.clean();
    page = undefined;
    switch (_name)
    {
        case "compare": page = new DemoComparePage(autotest); break;
        case "messages": page = new DemoMessagesPage(); break;
        case "background": page = new DemoBackgroundPage(); break;
        case "damage": page = new DemoDamagePage(); break;
        case "tests": page = new DemoTestsPage(); break;
    }
};

if (autotest) exception_unhandled_handler(function(_e)
{
    show_debug_message($"GCP: exception {_e.longMessage}");
    if (os_browser == browser_not_a_browser)
    {
        var _f = file_text_open_write("gmcompress_autotest_log.txt");
        if (variable_global_exists("cp_state")) for (var _i = 0; _i < array_length(global.cp_state.lines); _i++) file_text_write_string(_f, global.cp_state.lines[_i] + "\n");
        file_text_write_string(_f, $"{_e.longMessage}\nRESULT=FAIL\n");
        file_text_close(_f);
    }
    return 1;
});

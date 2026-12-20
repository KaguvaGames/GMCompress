"""Writes the demo's .yy files and GMCompress.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMCompress_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_0": (0, 8), "Draw_64": (64, 8), "Draw_75": (75, 8), "CleanUp_0": (0, 12)}
d = os.path.join(G, 'objects', 'obj_cp_app')
write(os.path.join(d, 'obj_cp_app.yy'), object_yy('obj_cp_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["scr_cp_demo", "scr_cp_pages", "scr_cp_tests"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
write(os.path.join(G, 'rooms', 'rm_cp_demo', 'rm_cp_demo.yy'), room_yy('rm_cp_demo', ['obj_cp_app']))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMCompress", "extensions/GMCompress/GMCompress.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMCompress_API", "GMCompress_Tools"] + SCRIPTS]
res += [("obj_cp_app", "objects/obj_cp_app/obj_cp_app.yy"), ("rm_cp_demo", "rooms/rm_cp_demo/rm_cp_demo.yy")]
res += [(f, f"fonts/{f}/{f}.yy") for f in ["fnt_cp", "fnt_cp_mono"]]  # tools/make_fonts.py
files = [(f, n) for f in ["compress_demo", "compress_test"] for n in sorted(os.listdir(os.path.join(G, 'datafiles', f)))]
write(os.path.join(G, 'GMCompress.yyp'), project_yy('GMCompress', res, ['rm_cp_demo'], files))
print('ok', len(res), 'resources')

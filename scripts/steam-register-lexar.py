#!/usr/bin/env python3
"""Add the Lexar library to Steam's libraryfolders.vdf (both copies) and move
app entries whose manifests now live on the Lexar. Run only while Steam is closed."""
import os, re, glob

STEAM = os.path.expanduser("~/.local/share/Steam")
LEX = "/var/mnt/lexar/SteamLibrary"
FILES = [f"{STEAM}/steamapps/libraryfolders.vdf", f"{STEAM}/config/libraryfolders.vdf"]

def manifests(lib):
    out = {}
    for m in glob.glob(f"{lib}/steamapps/appmanifest_*.acf"):
        t = open(m).read()
        appid = re.search(r'"appid"\s+"(\d+)"', t).group(1)
        size = re.search(r'"SizeOnDisk"\s+"(\d+)"', t)
        out[appid] = size.group(1) if size else "0"
    return out

main_apps = manifests(STEAM)
lex_apps = manifests(LEX)
contentid = re.search(r'"contentid"\s+"(\d+)"', open(f"{LEX}/libraryfolder.vdf").read()).group(1)

def block(idx, path, label, cid, apps, extra=""):
    lines = [f'\t"{idx}"', "\t{", f'\t\t"path"\t\t"{path}"', f'\t\t"label"\t\t"{label}"',
             f'\t\t"contentid"\t\t"{cid}"', '\t\t"totalsize"\t\t"0"']
    if extra:
        lines.append(extra)
    lines += ['\t\t"apps"', "\t\t{"] + [f'\t\t\t"{a}"\t\t"{s}"' for a, s in apps.items()] + ["\t\t}", "\t}"]
    return "\n".join(lines)

for f in FILES:
    t = open(f).read()
    cid0 = re.search(r'"contentid"\s+"(\d+)"', t).group(1)
    extra = "\n".join(re.findall(r'\t\t"(?:update_clean_bytes_tally|time_last_update_verified)"\t\t"\d+"', t))
    new = "\n".join(['"libraryfolders"', "{",
                     block(0, STEAM, "", cid0, main_apps, extra),
                     block(1, LEX, "Lexar", contentid, lex_apps), "}", ""])
    tmp = f + ".tmp"
    open(tmp, "w").write(new)
    os.replace(tmp, f)
    print(f"wrote {f}: main={len(main_apps)} lexar={len(lex_apps)}")

#!/usr/bin/env python3
"""Set Steam launch options per app in localconfig.vdf. Run only while Steam is closed.
Backs up the file first. Usage: steam-set-launch-options.py <localconfig.vdf>"""
import os, re, sys, shutil, time

PREP = os.path.expanduser("~/.local/bin/bc250-game-prep")
OPTI = 'WINEDLLOVERRIDES=\\"dxgi=n,b\\"'   # escaped as Steam stores it
OPTIONS = {
    "945360":  f"{PREP} %command%",                                   # Among Us
    "379720":  f"{PREP} %command% +com_skipIntroVideo 1",             # DOOM (2016)
    "286690":  f"{PREP} %command%",                                   # Metro 2033 Redux (HelixSR direct, no override)
    "597820":  f"{OPTI} {PREP} %command%",                            # BIOMUTANT (OptiScaler)
    "1486630": f"{PREP} %command%",                                   # Intravenous
    "1324780": f"{PREP} %command%",                                   # Easy Red 2
    "108600":  f"{PREP} mangohud %command%",                          # Project Zomboid (kept mangohud)
    "1144200": f"{OPTI} {PREP} %command% -dx12 -USEALLAVAILABLECORES",# Ready or Not (OptiScaler)
    "1245620": f"{OPTI} {PREP} %command%",                            # ELDEN RING (OptiScaler, existing)
    "2221490": f"{PREP} %command%",                                   # The Division 2 (EAC: no injection)
    "236390":  f"{PREP} %command%",                                   # War Thunder (native)
    "292030":  f"{OPTI} {PREP} %command% --launcher-skip -dx12",      # Witcher 3 (OptiScaler is in x64_dx12)
    "365590":  f"{OPTI} {PREP} %command%",                            # The Division (OptiScaler)
    "460930":  f"{OPTI} {PREP} %command%",                            # Wildlands (OptiScaler)
    "730":     f"{PREP} %command%",                                   # CS2 (native)
}

path = sys.argv[1]
shutil.copy2(path, f"{path}.bak-{time.strftime('%Y%m%d-%H%M%S')}")
t = open(path, encoding="utf-8").read()
s = t.find('"apps"', t.find('\t\t"Steam"'))
assert s > 0, "Steam/apps section not found"
# end of the apps block: matching brace
depth, i = 0, t.index("{", s)
while True:
    if t[i] == "{": depth += 1
    elif t[i] == "}":
        depth -= 1
        if depth == 0: break
    i += 1
apps_end = i
apps = t[s:apps_end]
ind = re.search(r'\n(\t+)"\d+"\n', apps).group(1)  # indentation of app keys

for appid, opt in OPTIONS.items():
    m = re.search(rf'\n{ind}"{appid}"\n{ind}\{{(.*?)\n{ind}\}}', apps, re.S)
    if m:
        body = m.group(1)
        if re.search(r'"LaunchOptions"', body):
            nb = re.sub(r'("LaunchOptions"\s+")(?:[^"\\]|\\.)*(")', lambda x: x.group(1) + opt + x.group(2), body)
        else:
            nb = body + f'\n{ind}\t"LaunchOptions"\t\t"{opt}"'
        apps = apps[:m.start(1)] + nb + apps[m.end(1):]
        print(f"set   {appid}: {opt}")
    else:
        apps += f'\t"{appid}"\n{ind}{{\n{ind}\t"LaunchOptions"\t\t"{opt}"\n{ind}}}\n{ind[:-1]}'
        print(f"added {appid}: {opt}")

open(path, "w", encoding="utf-8").write(t[:s] + apps + t[apps_end:])

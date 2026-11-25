#!/usr/bin/env python3
"""Round 2: in-game settings written to config files (4K60 TV, no VRR, 1080p output, locked 60)."""
import re, shutil, time
P = "/var/mnt/lexar/SteamLibrary/steamapps/compatdata"
U = "pfx/drive_c/users/steamuser"
stamp = time.strftime("%Y%m%d-%H%M%S")

def edit(path, enc, subs, append=None):
    shutil.copy2(path, f"{path}.bak-{stamp}")
    t = open(path, encoding=enc, newline="").read()
    for pat, rep in subs:
        t, n = re.subn(pat, rep, t)
        print(f"  {'ok ' if n else 'MISS'} {pat[:60]} -> {rep}")
    if append:
        t = t.rstrip("\r\n") + "\n" + append
        print(f"  appended: {append.strip()!r}")
    open(path, "w", encoding=enc, newline="").write(t)

def ini(key, val):  # key=value at line start (UE ini)
    return (rf"(?m)^{re.escape(key)}=[^\r\n]*", f"{key}={val}")

def lua(key, val):  # Division 2: [ "key" ] = v,  or key = v,
    k = re.escape(key)
    return (rf'(\[\"{k}\"\]|(?<![\w"]){k}) = [^,\r\n]+,', rf"\g<1> = {val},")

print("Ready or Not (High, not Epic; 1080p; V-Sync; 60 cap; motion blur off)")
R = f"{P}/1144200/{U}/AppData/Local/ReadyOrNot/Saved/Config/Windows/GameUserSettings.ini"
edit(R, "utf-8", [ini(k, v) for k, v in [
    ("sg.GlobalIlluminationQuality", 2), ("sg.ReflectionQuality", 2), ("sg.FoliageQuality", 2), ("sg.ShadingQuality", 2),
    ("ViewDistanceQuality", 3), ("AntiAliasingQuality", 3), ("ShadowQuality", 2), ("PostProcessQuality", 2),
    ("TextureQuality", 3), ("EffectsQuality", 2), ("GlobalIlluminationQuality", 2), ("ReflectionQuality", 2),
    ("bMotionBlur", "False"), ("bUseVSync", "True"), ("bFrameLimitEnabled", "True"), ("FrameRateLimit", "60.000000"),
    ("ResolutionSizeX", 1920), ("ResolutionSizeY", 1080),
    ("LastUserConfirmedResolutionSizeX", 1920), ("LastUserConfirmedResolutionSizeY", 1080),
    ("DesiredScreenWidth", 1920), ("DesiredScreenHeight", 1080),
    ("LastUserConfirmedDesiredScreenWidth", 1920), ("LastUserConfirmedDesiredScreenHeight", 1080),
]])

print("The Division 2 (High-level settings, 100% resolution, DX12, 1080p fullscreen, 60 cap)")
D = f"{P}/2221490/{U}/Documents/My Games/Tom Clancy's The Division 2"
edit(f"{D}/graphic settings.cfg", "utf-8", [lua(k, v) for k, v in [
    ("preset", '"High"'), ("view scale", 1), ("customFPSLimit", 60), ("presentInterval", 1),
    ("shadow quality2", 2), ("particle quality", 2), ("vegetation quality", 1), ("water quality", 1),
    ("ssao quality 2", 1), ("reflections", 2), ("ss reflection3", 2), ("reflected objects quality", 2),
    ("object detail", 0), ("anisotropy quality", 2),
]])
edit(f"{D}/settings.cfg", "utf-8", [
    (r"dx12 = \w+,", "dx12 = true,"),
    (r"(fullscreenSettings = \{.*?height = )\d+", r"\g<1>1080"),
    (r"(fullscreenSettings = \{.*?width = )\d+", r"\g<1>1920"),
])
for p in [(r"(fullscreenSettings = \{.*?height = )\d+",), ]: pass

print("DOOM (Vulkan renderer, V-Sync on)")
edit(f"{P}/379720/{U}/Saved Games/id Software/DOOM/base/DOOMConfig.cfg", "utf-8", [],
     append='r_renderAPI "1"\nr_swapInterval "1"\n')

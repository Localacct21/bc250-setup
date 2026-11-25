#!/usr/bin/env python3
"""Write deduced BC-250 settings (4K60 TV, 1080p output) into game config files. Backs up each file first."""
import re, shutil, time
P = "/var/mnt/lexar/SteamLibrary/steamapps/compatdata"
U = "pfx/drive_c/users/steamuser"
stamp = time.strftime("%Y%m%d-%H%M%S")

def edit(path, enc, subs, newline=None):
    shutil.copy2(path, f"{path}.bak-{stamp}")
    t = open(path, encoding=enc, newline="").read()
    for pat, rep in subs:
        t, n = re.subn(pat, rep, t)
        print(f"  {'ok ' if n else 'MISS'} {pat} -> {rep}")
    open(path, "w", encoding=enc, newline="").write(t)

print("Elden Ring")
edit(f"{P}/1245620/{U}/AppData/Roaming/EldenRing/GraphicsConfig.xml", "utf-16-le", [
    (r"<ScreenMode>\w+</ScreenMode>", "<ScreenMode>FULLSCREEN</ScreenMode>"),
    (r"(<Resolution-FullScreenWidth>)\d+", r"\g<1>1920"),
    (r"(<Resolution-FullScreenHeight>)\d+", r"\g<1>1080"),
    (r"(<Resolution-BorderlessScreenWidth>)\d+", r"\g<1>1920"),
    (r"(<Resolution-BorderlessScreenHeight>)\d+", r"\g<1>1080"),
    (r"<Auto-detectBestRenderingSettings>\w+<", "<Auto-detectBestRenderingSettings>OFF<"),
    (r"<MotionBlur>\w+<", "<MotionBlur>LOW<"),
])
print("The Division")
edit(f"{P}/365590/{U}/Documents/My Games/Tom Clancy's The Division/GFXSettings.TheDivision.exe.xml", "utf-16-le", [
    (r'<RESOLUTION Width="\d+" Height="\d+" RefreshRate="\d+"', '<RESOLUTION Width="1920" Height="1080" RefreshRate="60"'),
    (r'(Name="DirectX 12" Registered="True" Type="Bool" Value=")\w+', r"\g<1>true"),
])
print("Wildlands")
edit(f"{P}/460930/{U}/Documents/My Games/Ghost Recon Wildlands/GRW.ini", "utf-8", [
    (r"(?m)^DisplayWidth=\d+", "DisplayWidth=1920"),
    (r"(?m)^DisplayHeight=\d+", "DisplayHeight=1080"),
    (r"(?m)^RefreshRate=\d+", "RefreshRate=60"),
    (r"(?m)^VSync=\d+", "VSync=1"),
])
print("Witcher 3")
edit(f"{P}/292030/{U}/Documents/The Witcher 3/dx12user.settings", "utf-8", [
    (r'Resolution="\d+x\d+"', 'Resolution="1920x1080"'),
])

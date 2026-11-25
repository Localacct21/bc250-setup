# 7. MangoHud overlay

MangoHud 0.8.4 (preinstalled on Bazzite).

## On for every Steam game (desktop mode)

- Steam autostarts as `app-steam@autostart.service`; a drop-in sets `MANGOHUD=1`: [`user/config/systemd/user/app-steam@autostart.service.d/mangohud.conf`](../user/config/systemd/user/app-steam@autostart.service.d/mangohud.conf).
- `~/.local/share/applications/steam.desktop` is a copy of the packaged file with `env MANGOHUD=1` (it won't follow package updates).
- Game Mode is left alone (it has its own overlay).
- OpenGL games (Project Zomboid) also need `mangohud %command%` in launch options.

Toggle: **Right Shift + F12**.

## Two configs

| Compact | Detailed |
|---|---|
| ![compact](../screenshots/mangohud-compact-bar.png) | <img src="../screenshots/mangohud-full-hud.png" width="300"> |

| File | Look |
|---|---|
| [`MangoHud.conf`](../user/config/MangoHud/MangoHud.conf) | **Current.** Compact one-line horizontal HUD: FPS (colored at 50/59), frametime, GPU/CPU load + temp, VRAM, RAM. Font 12, because games render at 1080p and the 4K TV doubles it. |
| [`MangoHud-full.conf`](../user/config/MangoHud/MangoHud-full.conf) | Detailed: 4 columns, clocks, **VRM watts/volts/temps**, swap, process memory, FPS avg + 1% low, frametime graph, GPU load/temp + CPU temp graphs. |

Use the full one for a single game:
```
MANGOHUD_CONFIGFILE=$HOME/.config/MangoHud/MangoHud-full.conf mangohud %command%
```

## VRM rows: `bc250-vrm-hud`

MangoHud `exec=` lines run through one shared `sh` that **waits only 50 ms** and keeps the last line. Reading the VRM over I²C takes about 70 ms, so a direct read shows blanks or lands in the wrong cell.

[`bc250-vrm-hud`](../user/bin/bc250-vrm-hud) fixes that: it answers from a 2-second cache using only bash builtins (≤10 ms) and refreshes the cache in the background (with a lock in `$XDG_RUNTIME_DIR`; works inside Steam's container runtime too). Tested by replaying MangoHud's protocol under full CPU load: **0 bad cells out of 280**. Exec runs off the render thread, so it doesn't cause stutter.

```
exec=~/.local/bin/bc250-vrm-hud gpu w     # also: gpu mv, gpu temp, cpu w|mv|temp, vin
```

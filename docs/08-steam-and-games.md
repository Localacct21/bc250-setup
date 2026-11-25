# 8. Steam and games

Community page: [gaming/compatibility](https://github.com/elektricM/amd-bc250-docs/blob/main/docs/gaming/compatibility.md).

## Display target

The TV is 4K60 with **no VRR**, and the BC-250 can't drive modern games at 4K. So:

- KDE scaling is **200%** (it was 250%, which capped X11/Proton games at 1536×864). Games now get a clean **1920×1080**, which the TV upscales exactly 2×.
- Games run at **1080p, V-Sync on, locked 60 FPS**.

## Second Steam library on the Lexar SSD

- [`scripts/lexar-setup.sh`](../scripts/lexar-setup.sh): formats the Lexar ext4 and adds it to `/etc/fstab` **by UUID** with `nofail` (the kernel name changes between `sda`/`sdd` from boot to boot). See [`system/etc/fstab-lexar.line`](../system/etc/fstab-lexar.line).
- [`scripts/steam-move-to-lexar.sh`](../scripts/steam-move-to-lexar.sh) + [`steam-register-lexar.py`](../scripts/steam-register-lexar.py): moved all 15 games to `/var/mnt/lexar/SteamLibrary` and registered the library in Steam's VDF files (backups `*.bak-20261122`). Proton and the runtimes stay on the NVMe.

## Launch options

[`scripts/steam-set-launch-options.py`](../scripts/steam-set-launch-options.py) writes them into `localconfig.vdf`. **Run only with Steam fully closed**, or Steam overwrites them. It makes a backup first.

Every game starts with `bc250-game-prep` (frees memory from Ollama). Games using **OptiScaler** (FSR4 INT8 upscaling) also need `WINEDLLOVERRIDES="dxgi=n,b"` so Wine loads OptiScaler's `dxgi.dll`.

| Game | App ID | Launch options | Notes |
|---|---|---|---|
| Among Us | 945360 | `bc250-game-prep %command%` | |
| DOOM (2016) | 379720 | `… %command% +com_skipIntroVideo 1` | Vulkan renderer, V-Sync |
| Metro 2033 Redux | 286690 | `… %command%` | upscaling through [HelixSR](https://github.com/lonewolf0622/HelixSR) direct route, no override |
| BIOMUTANT | 597820 | OptiScaler + prep | |
| Intravenous | 1486630 | prep | |
| Easy Red 2 | 1324780 | prep | |
| Project Zomboid | 108600 | `… mangohud %command%` | native OpenGL, needs mangohud explicitly |
| Ready or Not | 1144200 | OptiScaler + `-dx12 -USEALLAVAILABLECORES` | High (not Epic), motion blur off |
| ELDEN RING | 1245620 | prep only for now | OptiScaler disabled, see below |
| The Division 2 | 2221490 | prep | EasyAntiCheat: **no injection** |
| War Thunder | 236390 | prep | native |
| The Witcher 3 | 292030 | OptiScaler + `--launcher-skip -dx12` | OptiScaler lives in `bin/x64_dx12`; the game hides DLSS under Wine, so pick **XeSS or FSR** in-game and OptiScaler turns it into FSR4 |
| The Division | 365590 | OptiScaler + prep | DX12 forced |
| Ghost Recon Wildlands | 460930 | OptiScaler + prep | |
| Counter-Strike 2 | 730 | prep | native Vulkan |

## In-game settings written to config files

[`game-settings-apply.py`](../scripts/game-settings-apply.py) and [`game-settings-apply2.py`](../scripts/game-settings-apply2.py) edit the games' own config files (each backed up first as `*.bak-<time>`):

- **Elden Ring:** fullscreen 1920×1080, auto-detect off, motion blur low
- **The Division:** 1080p60, DX12
- **Wildlands:** 1080p60, V-Sync
- **Witcher 3:** 1920×1080 (DX12)
- **Ready or Not:** High preset (not Epic), V-Sync, 60 cap, no motion blur, 1080p
- **The Division 2:** High, 100% resolution scale, DX12, 1080p fullscreen, 60 cap
- **DOOM:** Vulkan renderer (`r_renderAPI 1`), V-Sync

## Other notes

- Gamemode is **not** installed. `split_lock_mitigate=0`, BBR TCP and Wi-Fi power-save off were already set by Bazzite.
- **Elden Ring:** OptiScaler's `dxgi.dll` crashed the game at launch after Proton 11.0-3, so it's renamed to `dxgi.dll.off`. Stock Mesa was tried for it and didn't help with a freeze; it's back on the patched driver.
- Change launch options only with Steam closed, or in Steam's own UI.

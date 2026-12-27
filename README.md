# My AMD BC-250 setup (Bazzite)

Everything I've done to my **AMD BC-250** (Cyan Skillfish / GFX1013, the PS5-derived mining blade) to turn it into a living-room gaming and local-AI box on **Bazzite**: every config file, script, systemd unit, overclock test log and a write-up of why each change was made.

Main community reference: [elektricM/amd-bc250-docs](https://github.com/elektricM/amd-bc250-docs).

## What this shows

- **Hardware bring-up:** unlocking CPU cores and GPU compute units on undocumented hardware, with A/B and soak test logs for every overclock step
- **Linux administration:** rpm-ostree kernel arguments, systemd units, zram and swap tuning, SELinux fixes
- **Drivers:** building and loading a VRM sensor kernel module (DKMS) on a read-only OS
- **Documentation:** a full troubleshooting log and a rebuild-from-scratch guide

> ⚠️ These are copies of **my** machine's files. Overclock values, CU masks and voltages are specific to my board, and scripts assume my Bazzite home-folder layout. Read anything before you run it, and find your own OC numbers.

## At a glance

| | Stock BC-250 | This box |
|---|---|---|
| CPU cores | 6c / 12t @ 3.5 GHz | **8c / 16t @ 4.0 GHz** (scale -29, tested stable) |
| GPU compute units | 24 | **40** |
| GPU clock | fixed | **1000–1850 MHz** governor with a voltage curve |
| Async compute (Vulkan) | disabled in Mesa | **on** (patched RADV, 4 ACE queues pass tests) |
| GPU-usable memory | ~8 GB | **16 GiB TTM limit** + zram + disk swap fallback |
| Sensors | basic | fan PWM + **VRM power/voltage/temp** in MangoHud and Control Center |
| Games | n/a | 15 games on a second SSD, 1080p60 on a 4K TV, FSR4 through OptiScaler |
| AI | n/a | Ollama (64K context) + llama.cpp + FLUX + Whisper, all on the GPU over Vulkan |

**OS:** Bazzite deck 44 (rpm-ostree), kernel 7.2.9-ogc3.1, Mesa 26.2.1, BC250 Control Center 1.22.10.

## MangoHud overlay

**Everyday HUD** ([`MangoHud.conf`](user/config/MangoHud/MangoHud.conf)): one compact line for the 4K TV.

![Compact MangoHud bar](screenshots/mangohud-compact-bar.png)

**Detailed HUD** ([`MangoHud-full.conf`](user/config/MangoHud/MangoHud-full.conf)): CPU at 3992 MHz (overclock), live **VRM** watts / millivolts / temps for GPU and CPU, 12 V input, memory, FPS + 1% lows, and graphs.

<p align="center"><img src="screenshots/mangohud-full-hud.png" alt="Detailed MangoHud with VRM readings" width="420"></p>

<details><summary>Full window</summary>

![Detailed MangoHud on vkcube](screenshots/mangohud-full-window.png)

</details>

<sub>Shown on vkcube on the desktop, which always reads about 20 FPS there (compositor, not the GPU). How the VRM rows work: [docs/07-mangohud.md](docs/07-mangohud.md).</sub>

## Documentation

Start at **[docs/](docs/README.md)**:

1. [Hardware and OS](docs/01-hardware-and-os.md)
2. [GPU driver: async compute](docs/02-gpu-driver-async-compute.md)
3. [40-CU unlock and GPU governor](docs/03-cu-unlock-and-governor.md)
4. [CPU core unlock and overclock](docs/04-cpu-overclock.md): full test results
5. [Memory, swap and TTM](docs/05-memory-and-swap.md)
6. [Sensors, fans and VRM](docs/06-sensors-fans-vrm.md)
7. [MangoHud](docs/07-mangohud.md)
8. [Steam and games](docs/08-steam-and-games.md): per-game launch options
9. [Local AI](docs/09-ai-local-llms.md)
10. [Troubleshooting log](docs/10-troubleshooting.md)
11. [Rebuild from scratch](docs/11-rebuild-from-scratch.md)
12. [Inference engines survey](docs/12-inference-engines.md): PreonStar, q36, llama.cpp-bc250 and Moraine, not benchmarked (credit [hojnikb](https://github.com/hojnikb))
- [Timeline](docs/timeline.md)

## Repository layout

```
system/
  kernel-args.txt                 rpm-ostree kernel arguments
  etc/                            files from /etc
    environment.d/                async-compute RADV switch
    bc250-cu-live-manager.conf    40-CU masks
    bc250-smu-oc.conf             CPU OC (4000 / -29 / 90 °C)
    cyan-skillfish-governor-smu/  GPU governor config
    modprobe.d/ modules-load.d/   nct6687 fan driver, btusb
    systemd/                      zram + all BC-250 services
    fstab-lexar.line              second-SSD mount (UUID removed)
  usr-local/                      /usr/local scripts and units
user/
  bin/                            ~/.local/bin helpers (game-prep, vrm-hud, ai-*)
  config/                         MangoHud, Ollama Quadlet, Steam/MangoHud drop-in
gpu/                              async-compute ACE test result
overclock/                        A/B + soak test scripts, logs, final profile
vrm-sensors/                      VRM driver installer for read-only Bazzite + my patch
scripts/                          Steam library move, launch options, game settings, BT
ai/                               AI helper notes
screenshots/                      MangoHud screenshots
docs/                             the write-up
```

## Credits


Built on the work of the BC-250 community:
[amd-bc250-docs](https://github.com/elektricM/amd-bc250-docs) ·
[akandr/bc250](https://github.com/akandr/bc250) ·
[BC250 Control Center](https://github.com/movacx/bc250-control-center) ·
[bc250_smu_oc](https://github.com/bc250-collective/bc250_smu_oc) ·
[bc250-vrm-dkms](https://github.com/Hexxeh/bc250-vrm-dkms) ·
[nct6687d](https://github.com/Fred78290/nct6687d) ·
[bc250-40cu-unlock](https://github.com/duggasco/bc250-40cu-unlock) ·
[bc250-gfx1013-fix](https://github.com/DryhoppedIPA/bc250-gfx1013-fix) ·
[DirectMesh](https://github.com/lonewolf0622/bc250meshtaskwork) ·
[HelixSR](https://github.com/lonewolf0622/HelixSR) ·
[OptiScaler](https://github.com/optiscaler/OptiScaler) ·
[Bazzite](https://github.com/ublue-os/bazzite).

Third-party scripts under `system/usr-local/` and `system/etc/systemd/` belong to their authors and keep their original licenses. My own scripts and docs are free to reuse.

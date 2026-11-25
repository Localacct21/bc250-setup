# 10. Troubleshooting log

Problems I actually hit on this box, with the fix. Community pages: [troubleshooting/](https://github.com/elektricM/amd-bc250-docs/blob/main/docs/troubleshooting).

### No sound, only "Dummy Output"
- **Symptom:** `wpctl status` shows only Dummy Output; `wireplumber` failed with *Could not locate configuration file 'wireplumber.conf'*.
- **Cause:** Bazzite's `wireplumber-workaround.service` copies `/usr/share/wireplumber` to `/usr/local/share/.wireplumber` **only if that folder doesn't exist**, then bind-mounts it over the original. The folder existed but was **empty** (probably a restart cut the copy short).
- **Check:** `grep wireplumber /proc/self/mountinfo` and `ls /usr/local/share/.wireplumber`
- **Fix:**
  ```bash
  sudo systemctl restart wireplumber-workaround.service && systemctl --user reset-failed wireplumber && systemctl --user restart wireplumber
  ```
  (The separate DP-audio kernel bug in [troubleshooting/audio](https://github.com/elektricM/amd-bc250-docs/blob/main/docs/troubleshooting/audio.md) is already fixed in kernel 7.2.)

### Games stuck on a black screen before the first frame
- Happened with Ubisoft games (The Division, Wildlands) on 2026-11-21. A reboot fixed it, and Metro 2033 etc. ran fine afterwards.
- If it comes back, suspect, in this order: the async-compute RADV (try stock Mesa for that game, see [GPU driver](02-gpu-driver-async-compute.md)), then the 40-CU unlock.

### Hard freeze during an overclock test
- Expected when a voltage scale is too low (4000/-33 and 3950/-30 froze). Power-cycle. The next boot comes up at stock because the test had disabled the boot OC.
- After a hard power-off, the core unlock reboots once by itself (it sees mask `0x77`).
- `x86/amd: Previous system reset reason ... a parity error occurred` in the next boot's log is how such a freeze shows up.

### Elden Ring crashes at launch
- OptiScaler's `dxgi.dll` crashed it after Proton 11.0-3 → renamed to `dxgi.dll.off`.
- A separate freeze was not fixed by stock Mesa; memory pressure (Ollama + game) and the sound problem happened at the same time. Check `free -h` and sound first.

### MangoHud VRM cells blank or in the wrong place
- MangoHud `exec=` waits only 50 ms. Use the cached [`bc250-vrm-hud`](../user/bin/bc250-vrm-hud), never a direct `sensors` call. See [MangoHud](07-mangohud.md).

### Games capped at 1536×864
- KDE scaling at 250% limits X11/Proton games. Use 200% on a 4K screen to get 1920×1080.

### Lexar drive not mounted / wrong device name
- `/dev/sda` vs `/dev/sdd` changes between boots. Always mount by **UUID**, with `nofail` so a missing drive doesn't stop the boot.

### VRM driver won't load
- After a kernel update, `bc250-vrm-load` rebuilds it; check `journalctl -u bc250-vrm`.
- "port busy": the image's nct6687 kmod is older than `ec29441`; the loader sets `shared_ec_port0=1` for that.
- SELinux denial: run [`vrm-sensors/fix-selinux.sh`](../vrm-sensors/fix-selinux.sh).

### Desktop vkcube shows only 20 FPS
- Not a problem; it's the desktop compositor, with or without MangoHud. Test with a real game.

### Diagnostic report
BC250 Control Center can write a full diagnostic report (kernel, previous-boot crash lines, sensors, services, configs). Its black-box service (`bc250-black-box.service`) keeps a GPU log for the next report.

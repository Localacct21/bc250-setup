# 11. Rebuilding this setup from scratch

Order matters: each step assumes the earlier ones work. **Reboot and test after each big step** so you know what broke something.

Read the community [quick start](https://github.com/elektricM/amd-bc250-docs/blob/main/docs/getting-started/quick-start.md) and [Bazzite page](https://github.com/elektricM/amd-bc250-docs/blob/main/docs/linux/bazzite.md) first (BIOS, VRAM split, power).

1. **Install Bazzite** (deck image), update, then pin the working deployment: `sudo ostree admin pin 0`.
2. **Layer packages:**
   ```bash
   rpm-ostree install umr rocm-smi stress git dkms
   ```
   Install BC250 Control Center from its releases (RPM), then reboot.
3. **Kernel arguments** (TTM 16 GiB etc.): see [`system/kernel-args.txt`](../system/kernel-args.txt) and [Memory](05-memory-and-swap.md).
4. **Fans/sensors:** let Control Center set up `nct6687` (the `/etc/modprobe.d` and `modules-load.d` files here). Check `sensors`.
5. **CPU core unlock** (Control Center), then check that `nproc` = 16.
6. **40-CU unlock:** install `bc250-cu-live-manager`, copy [`bc250-cu-live-manager.conf`](../system/etc/bc250-cu-live-manager.conf), enable the service, check `status` shows 40/40.
7. **GPU governor:** layer `cyan-skillfish-governor-smu`, copy [`config.toml`](../system/etc/cyan-skillfish-governor-smu/config.toml).
8. **VRM sensors:** clone [bc250-vrm-dkms](https://github.com/Hexxeh/bc250-vrm-dkms), apply [`shared-ec-port0.patch`](../vrm-sensors/shared-ec-port0.patch) if your nct6687 kmod is older than 2026-10-18, build, then `sudo ./install.sh` and `sudo ./fix-selinux.sh` from [`vrm-sensors/`](../vrm-sensors) (edit `REPO=` first).
9. **CPU overclock:** **don't copy my numbers.** Find your own with [`overclock/bc250-oc-ab.sh`](../overclock/bc250-oc-ab.sh), keep 2 scale steps of margin, soak with [`bc250-oc-soak.sh`](../overclock/bc250-oc-soak.sh), then set it in Control Center.
10. **Async-compute RADV** (optional, see the risks in [GPU driver](02-gpu-driver-async-compute.md)): build/install from [bc250-gfx1013-fix](https://github.com/DryhoppedIPA/bc250-gfx1013-fix), copy the [`environment.d`](../system/etc/environment.d) file, re-login, run the ACE test.
11. **Second drive:** [`lexar-setup.sh`](../scripts/lexar-setup.sh) (⚠️ it **formats** the drive; check the device name first), then move games.
12. **User stuff:** copy [`user/bin`](../user/bin) → `~/.local/bin`, [`user/config`](../user/config) → `~/.config`, then `systemctl --user daemon-reload`.
13. **Ollama:** build the Vulkan image, put the Quadlet in `~/.config/containers/systemd/`, `systemctl --user start ollama`.
14. **Steam:** close Steam, run [`steam-set-launch-options.py`](../scripts/steam-set-launch-options.py) `~/.local/share/Steam/userdata/<id>/config/localconfig.vdf`, set KDE scale to 200%.

## Paths to change

Scripts use your own home folder (`$HOME`, or the home of the user who ran `sudo`). Check the Lexar mount point, the SSD serial and any UUIDs before using them.

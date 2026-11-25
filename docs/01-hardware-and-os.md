# 1. Hardware and OS

## The board

| Part | Details |
|---|---|
| Board | AMD BC-250 (crypto-mining blade, PS5-derived APU) |
| CPU | 8 Zen 2 cores / 16 threads (6 enabled from the factory, the other 2 unlocked: see [CPU overclock](04-cpu-overclock.md)) |
| GPU | Cyan Skillfish, RDNA 1.5, **GFX1013**, 40 CUs (24 enabled from the factory, all 40 unlocked: see [CU unlock](03-cu-unlock-and-governor.md)) |
| Memory | 16 GB GDDR6, **shared** between CPU and GPU (about 14 GB shows up as system RAM) |
| Boot drive | Crucial P2 1 TB NVMe (OS, Proton, runtimes) |
| Game drive | Lexar 2 TB SATA SSD, ext4, mounted at `/var/mnt/lexar` |
| Display | Vizio 4K60 TV on DisplayPort (no VRR) |
| Audio | HDMI/DP audio to the TV |

Community reference: [hardware/specifications](https://github.com/elektricM/amd-bc250-docs/blob/main/docs/hardware/specifications.md).

## Operating system

- **Bazzite**, deck image (`ghcr.io/ublue-os/bazzite-deck:stable`), Fedora 44 based, version 44.20261012.1.
- Kernel **7.2.9-ogc3.1** (Bazzite's kernel; it has BC-250 support built in).
- Mesa **26.2.1** (stock) plus a patched copy of RADV (see [GPU driver](02-gpu-driver-async-compute.md)).
- Bazzite is an **rpm-ostree** (image-based) system: `/usr` is read-only. Everything custom lives in `/etc`, `/usr/local` (which is really `/var/usrlocal`) or the home folder, or is layered as an RPM.
- The working deployment is **pinned**, so an update that breaks things can be rolled back:
  ```bash
  rpm-ostree status
  sudo ostree admin pin 0
  ```

### Layered packages

```
cyan-skillfish-governor-smu dkms git rocm-smi stress umr
LocalPackages: bc250-control-center-1.22.10-3.noarch
```

- `cyan-skillfish-governor-smu`: GPU clock/voltage governor.
- `umr`: AMD register tool; the 40-CU unlock uses it.
- `rocm-smi`: only so `btop` can show a GPU panel (ROCm compute itself does not support this chip).
- `stress`, `git`, `dkms`: tools used for testing and building.
- **BC250 Control Center** ([movacx/bc250-control-center](https://github.com/movacx/bc250-control-center)): GUI + daemon for fans, CPU OC, governor, sensors, swap and TV control.

### Kernel arguments

See [`system/kernel-args.txt`](../system/kernel-args.txt):

| Argument | Why |
|---|---|
| `ttm.pages_limit=4194304 ttm.page_pool_size=4194304` | Lets the GPU use up to 16 GiB of the shared memory (the default is about half). Needed for big games and LLMs. |
| `zswap.enabled=0` | zram is used instead (see [memory](05-memory-and-swap.md)). |
| `mitigations=off` | CPU security mitigations off, for speed. It's a home gaming box; remove it if that worries you. |
| `bluetooth.disable_ertm=1` | Better Bluetooth controller compatibility (Xbox pads). |

Add them with:
```bash
rpm-ostree kargs --append=ttm.pages_limit=4194304 --append=ttm.page_pool_size=4194304
```

# 6. Sensors, fans and VRM readings

Community page: [system/sensors](https://github.com/elektricM/amd-bc250-docs/blob/main/docs/system/sensors.md), [hardware/cooling](https://github.com/elektricM/amd-bc250-docs/blob/main/docs/hardware/cooling.md).

## Fan / board sensors: nct6687

The board's Nuvoton super-I/O chip needs the out-of-tree [nct6687d](https://github.com/Fred78290/nct6687d) driver for fan PWM control.

- `nct6683` (in-kernel, wrong driver) is blacklisted, and `nct6687` is loaded with `force=true`: [`system/etc/modprobe.d/`](../system/etc/modprobe.d), [`modules-load.d/`](../system/etc/modules-load.d).
- `nct6687-load.service` → [`bc250-load-nct6687`](../system/usr-local/sbin/bc250-load-nct6687) builds and loads the module for each kernel (Control Center).
- `bc250-fan-pwm-restore.service` puts the fan curve back after boot.

## VRM telemetry (CPU/GPU power, voltage, temperature)

[Hexxeh/bc250-vrm-dkms](https://github.com/Hexxeh/bc250-vrm-dkms) reads the VRM controllers **through the NCT6687 chip**, so no extra wires are needed. Bazzite's `/usr` is read-only and DKMS can't install there, so I install it by hand: [`vrm-sensors/`](../vrm-sensors).

| File | What it does |
|---|---|
| [`install.sh`](../vrm-sensors/install.sh) | One-time install: source to `/usr/local/src/bc250-vrm`, module to `/usr/local/lib/bc250-vrm/<kernel>/`, enables the service |
| [`bc250-vrm-load`](../vrm-sensors/bc250-vrm-load) | Runs at boot; **rebuilds the module automatically when the kernel changes** (with GCC; the README says LLVM=1, which is wrong on Bazzite) |
| [`bc250-vrm.service`](../vrm-sensors/bc250-vrm.service) | Runs the loader after `nct6687-load.service` |
| [`fix-selinux.sh`](../vrm-sensors/fix-selinux.sh) | Labels the module `modules_object_t` so SELinux lets it load from `/usr/local` |
| [`shared-ec-port0.patch`](../vrm-sensors/shared-ec-port0.patch) | **My patch:** adds a `shared_ec_port0` parameter. Bazzite's kmod-nct6687d (20260916git) reserves EC port 0 while really using port 1, so the VRM driver couldn't get the port. Fixed upstream in nct6687d `ec29441` (2026-10-18); the loader turns the option on only for older kmods. |
| [`update.sh`](../vrm-sensors/update.sh) | Install the patched module (with `shared_ec_port0`) and reload it |

Read it:
```bash
sensors 'bc250_vrm-*'
```

BC250 Control Center reads the `bc250_vrm` hwmon natively, and its fan curves can use a "vrm" sensor.

## Bluetooth

[`scripts/bt-no-autosuspend.sh`](../scripts/bt-no-autosuspend.sh) stops the USB Bluetooth adapter from autosuspending (`btusb enable_autosuspend=0`), which fixed controller lag and dropouts.

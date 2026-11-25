# 2. GPU driver: patched RADV with async compute

## What and why

Stock Mesa **turns off the async compute queue** on the BC-250, because the community docs list it as broken ([drivers/radv](https://github.com/elektricM/amd-bc250-docs/blob/main/docs/drivers/radv.md)). Many modern games (DX12 through VKD3D-Proton, UE4/5) use async compute, and without it they get slower or fall back to other code paths.

[DryhoppedIPA/bc250-gfx1013-fix](https://github.com/DryhoppedIPA/bc250-gfx1013-fix) has a RADV patch that turns it back on safely. I installed **only the Mesa part**:

- Driver: `/usr/local/lib/bc250-radv` (Mesa 26.2.1 + patch)
- Source and README: `/usr/local/share/bc250-async-compute`
- Switch: [`system/etc/environment.d/95-bc250-async-compute.conf`](../system/etc/environment.d/95-bc250-async-compute.conf) points `VK_DRIVER_FILES` at the patched driver for **every** session (desktop, Game Mode, Steam).

> ⚠️ Upstream says the Mesa patch should go with **3 amdgpu kernel patches**, or it may hang. My kernel (7.2.9-ogc3.1) does not have them. Upstream tested only on 7.2.0-ogc4.1 / ogc6.1. It has worked for me, but if you see GPU hangs, this is the first thing to turn off.

## Commands

```bash
bc250-async-compute status            # what driver is active
bc250-async-compute always disable    # back to stock Mesa (after re-login)
```

Use stock Mesa for **one game only** (Steam launch options):
```
VK_DRIVER_FILES=/usr/share/vulkan/icd.d/radeon_icd.x86_64.json:/usr/share/vulkan/icd.d/radeon_icd.i686.json %command%
```

## Proof it works

- [`gpu/async-compute-ace-test.txt`](../gpu/async-compute-ace-test.txt): the Vulkan test sees **4 dedicated compute (ACE) queues** and passes fill, copy, dispatch, large dispatch and all-queue tests.
- `bc250-game-trace %command%` (in [`system/usr-local/bin`](../system/usr-local/bin)) runs a game and reads the amdgpu `drm-engine-compute` counter from `/proc/<pid>/fdinfo`, so it shows whether the game **really** used async compute. `bc250-trace-report` summarises the result.

## DirectMesh (mesh shaders), optional

[DirectMesh v1.4](https://github.com/lonewolf0622/bc250meshtaskwork) adds mesh/task shader support for games that require it. Installed in `~/.local/share/directmesh`, built inside a Fedora 44 toolbox. It's per game only, and those games lose the async-compute driver:
```
VK_DRIVER_FILES=$HOME/.local/share/directmesh/share/vulkan/icd.d/radeon_icd.x86_64.json %command%
```
or `directmesh-run <program>`. None of my current games need it.

Install note: the installer's `dnf` line is broken (multi-line package list), so install the build packages by hand first.

# 4. CPU core unlock and overclock

## Core unlock (6 → 8 cores)

`bc250-core-unlock.service` enables the 2 disabled cores at boot, giving 8 cores / 16 threads. Community page: [system/8core-unlock](https://github.com/elektricM/amd-bc250-docs/blob/main/docs/system/8core-unlock.md).

After a **hard power-off** the unlock sees core mask `0x77` and reboots once by itself. That's normal.

## Overclock

Applied at boot by `bc250-smu-oc.service` (BC250 Control Center) using [bc250-collective/bc250_smu_oc](https://github.com/bc250-collective/bc250_smu_oc).

**Final setting** ([`system/etc/bc250-smu-oc.conf`](../system/etc/bc250-smu-oc.conf)):

| Frequency | Voltage scale | Temp limit |
|---|---|---|
| **4000 MHz** | **-29** | 90 °C |

Stock is 3500 MHz. Before tuning, the box ran 3850/-36.

## How it was tested

### Round 1: tuning (2026-11-17), [`bc250-oc-tuning.log`](../overclock/logs/bc250-oc-tuning.log)

Shader-compile stress on all 16 threads, raising frequency and lowering voltage step by step:

| Setting | Est. Vcore | Result |
|---|---|---|
| 3700 / 0 | 1287 mV | pass |
| 3700 / -8 | 1239 mV | pass |
| 3800 / -20 | 1231 mV | pass |
| 3900 / -26 | 1260 mV | pass |
| **4000 / -33** | 1283 mV | **FROZE** |
| 3900 / -24, 15 min | 1274 mV | pass |
| 3950 / -28, 15 min | 1282 mV | pass |
| 4000 / -31, 15 min | 1298 mV | pass |
| **4000 / -29**, CPU+GPU 10 min | 1312 mV | **pass → chosen** (2 steps of margin over -31) |

Lesson learned: one run used only 12 of 16 threads because the core unlock wasn't active yet. Always check `nproc` before trusting a pass.

### Round 2: A/B (2026-11-22), [`bc250-oc-ab.log`](../overclock/logs/bc250-oc-ab.log)

[`bc250-oc-ab.sh`](../overclock/bc250-oc-ab.sh): 10 minutes each of **combined** load: CPU = xz compress/decompress round trips with a SHA-256 check (catches silent errors, not just crashes), GPU = Ollama inference. VRM sensors log the real Vcore.

| Candidate | Avg MHz | Vcore (VRM) | Max Tctl | CPU errors | GPU fails | Result |
|---|---|---|---|---|---|---|
| **4000 / -29** | 3990 | 1.271 V | 89.4 °C | 0 / 491 | 0 / 133 | **PASS (kept)** |
| 3950 / -28 | 3941 | 1.250 V | 90.0 °C | 0 / 487 | 0 / 135 | pass, but only 2 steps from failure |
| 3950 / -30 | n/a | n/a | n/a | n/a | n/a | **HARD FROZE** |

Samples: [`overclock/logs/`](../overclock/logs).

### Round 3: soak, [`bc250-oc-soak.log`](../overclock/logs/bc250-oc-soak.log)

[`bc250-oc-soak.sh`](../overclock/bc250-oc-soak.sh) at 4000/-29: 8 verify workers + 8 `stress` workers + GPU. **65 minutes clean**: 0 errors in 1701 verified iterations, 852/852 GPU runs OK. Under this worst-case load it is **thermally limited**: Tctl reaches 90 °C in about 20 s and it throttles to about 3620 MHz average. Real games don't load all 16 threads like that, so they stay near 4 GHz.

VRM-measured Vcore under all-core load: 1.21–1.27 V, about 53 W.

### Benchmark run, [`bc250-bench-20261117-2104.csv`](../overclock/logs/bc250-bench-20261117-2104.csv)

30 minutes, sampled every 2 s: CPU avg 70 °C / max 90 °C, GPU avg 65 °C / max 86 °C, GPU power avg 83 W / peak 148 W, fan about 5200 RPM.

## Profile pinned in Control Center

[`overclock/profiles/`](../overclock/profiles) holds the boot config. Control Center's own CPU presets only store frequency + VID limit and re-run detection, so they **can't pin a voltage scale**. I set it by importing a profile JSON (`bc250-control-center-cli profiles import`) with `cpu_oc_*` = 4000 / -29 / 90.

## Use these scripts carefully

- Run as root: `sudo CANDIDATES="4000:-29" DUR=600 ./bc250-oc-ab.sh`
- They contain my username/paths (`/var/home/Russ`); edit `U=` first.
- **Freezing is the expected way a candidate fails.** Save your work first. Every log line is `sync`ed, so the last line shows what froze.

# 12. BC-250 inference engines: PreonStar, q36, llama.cpp-bc250, Moraine

Survey done 2026-12-27. **Credit: [hojnikb](https://github.com/hojnikb)**, who pointed to these four projects in a
comment on r/BC250Gaming and is the author of Moraine and llama.cpp-bc250.

> **I did not benchmark any of these.** No models were downloaded. Every speed below is the project's own figure.
> What I checked myself is only that three engines build or start and detect the board.

## What I checked

Board: AMD BC-250 on Bazzite, kernel 7.2.9-ogc3.1. Each engine ran in a Fedora 44 Podman container with
`/dev/dri` passed in, no network, and stock Mesa 26.3.2 RADV (not the patched async-compute RADV on the host).

| Project | Commit / release | Check | Result |
|---|---|---|---|
| [PreonStar](https://github.com/Trecto34/PreonStar) (AGPL-3.0) | release v2026.12.25 | archive checksum, `p36 --version`, `p36 --doctor` | 10 passed, 3 warnings (glslang older than it wants for building shaders, governor not visible in a container, no model), 0 failed |
| [q36 / QuarkStar](https://github.com/Ninnix/q36) (MIT) | `81eafcd` | `make` from source, `q36 --help` | builds and starts |
| [llama.cpp-bc250](https://github.com/hojnikb/llama.cpp-bc250) (MIT) | release r42 | `llama-cli --version`, `llama-bench --list-devices` | starts, lists the BC-250 (RADV GFX1013), 14949 MiB free |
| [Moraine](https://github.com/hojnikb/moraine) (MIT) | README at `33b5d94` | read only | **not run**: it is a whole Alpine-based OS that boots from USB or M.2 |

No model was loaded, so these checks say nothing about speed, output quality or stability.

## Published figures (the projects' own)

| Engine | Model | Decode tok/s | With speculative decoding | Download | Conditions they state |
|---|---|---|---|---|---|
| PreonStar | Qwen4-35B-A3B BCQ-M | 105.3 | about 149-198 | about 26 GB | one BC-250, SMU governor, `p36-bench` 2048-token prefill, greedy |
| q36 | Qwen4-35B-A3B UD-IQ2_XXS | 61.6 | 114.8 | 33.6 GB | 65,536-token context, resident weights, repeated story prompt; CU count not confirmed |
| PreonStar | Inkling-2-Mini | 79-85 | about 121-127 (4 requests at once) | 11-14 GB | they report 77.1 against llama.cpp's 47.1 under matching settings |
| llama.cpp-bc250 | NemoChonk-Nano 95B, IQ3_XXS | 28-29 balanced, 18-25 quality | not used (slower) | 41.4 GB | NVMe mode plus a second copy of the model on a USB drive |
| llama.cpp-bc250 | Qwen3.8 Flash-Next 125B | about 16 balanced, 10.3 quality | n/a | 68-84 GB | NVMe mode plus USB copy |

The PreonStar and q36 Qwen4 rows are **not a fair head-to-head**: different weight formats, context lengths and test methods.

## My take

- **For speed on a model that fits:** PreonStar publishes the highest numbers. It is marked Alpha and only loads
  the models and formats it lists.
- **For models bigger than memory:** llama.cpp-bc250 is the one built for it. It trades speed, and some quality in the
  faster presets, for size. Its best figures need a USB drive holding a second copy of the model.
- **q36** is the project PreonStar was forked from, and builds here with just gcc, make and glslang.
- **Moraine** makes sense for a board used only as an AI server. This one is also a gaming PC, so I did not try it.
- All of these are young projects. Ollama stays as the everyday setup here ([9. Local AI](09-ai-local-llms.md)).

## If testing further

Qwen4-35B-A3B on PreonStar and q36 needs about 60 GB of downloads together; NemoChonk adds 41 GB. Close games
and browsers first, since the models share the 16 GB with everything else.

# 5. Memory, swap and TTM

The 16 GB is **shared** by the CPU, the GPU, games and local AI models, so memory settings matter more than on a normal PC.

| Setting | Value | Where |
|---|---|---|
| GPU-usable memory (TTM) | 16 GiB (`ttm.pages_limit=4194304`, `ttm.page_pool_size=4194304`) | kernel args |
| zram | zstd, `min(ram / 2, 16384)` MB | [`system/etc/systemd/zram-generator.conf`](../system/etc/systemd/zram-generator.conf) |
| zswap | off (`zswap.enabled=0`) | kernel args |
| Disk swap fallback | `/var/swap/bc250-zswap.swap`, priority -2 (used only after zram) | [`var-swap-bc250\\x2dzswap.swap.swap`](../system/etc/systemd/system/) (made by Control Center) |

History: TTM was first raised to 12 GiB (2026-11-17), then to 16 GiB (2026-11-22) following the [akandr/bc250](https://github.com/akandr/bc250) guide §3.3.

Check after a reboot (Control Center can rewrite it):
```bash
cat /sys/module/ttm/parameters/pages_limit    # should be 4194304
```

## Games vs AI

Ollama keeps a model in memory for 30 minutes, and an 8B model at 64K context takes about 10 GB. Every Steam game therefore starts through [`bc250-game-prep`](../user/bin/bc250-game-prep), which unloads the models through the Ollama API first (2 s timeout, never blocks the launch). See [AI](09-ai-local-llms.md).

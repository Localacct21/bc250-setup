# 9. Local AI on the BC-250 GPU

ROCm doesn't support GFX1013, so everything runs on the GPU through **Vulkan**.

## Ollama (always on)

A Podman **Quadlet** user service: [`user/config/containers/systemd/ollama.container`](../user/config/containers/systemd/ollama.container).

- Image `localhost/ollama-vk-fedora` (Ollama built with Vulkan), `/dev/dri/renderD128` passed in.
- `OLLAMA_VULKAN=1`, flash attention on, **KV cache q8_0** (kept on purpose, following a correction in the [akandr/bc250](https://github.com/akandr/bc250) guide).
- `OLLAMA_CONTEXT_LENGTH=65536`, `OLLAMA_GPU_OVERHEAD=0`, `OLLAMA_MAX_QUEUE=4`, 1 model loaded at a time, kept 30 min.
- Verified: an 8B model loads with full 64K context on the GPU, about 10 GB.
- Listens on port 11434 on all interfaces (so other machines on the LAN can use it). Change `OLLAMA_HOST` to `127.0.0.1:11434` if you don't want that.

```bash
systemctl --user status ollama
podman exec -it ollama ollama ps
```

## llama.cpp / stable-diffusion.cpp / whisper.cpp helpers

Vulkan builds in `~/.local/opt`, wrapped by scripts in [`user/bin`](../user/bin). Models come from a network share (`/mnt/ai_drive`) or `~/AI/models`. Details: [`ai/README.md`](../ai/README.md).

| Command | What |
|---|---|
| `ai-chat [model]` | llama-server web UI + OpenAI-compatible API on :8080 (Qwen2.5-7B by default, `vision` = MiniCPM-V) |
| `ai-image "prompt"` | FLUX.1 Schnell Q4, about 45 s at 768×768 |
| `ai-transcribe file` | Whisper large-v3-turbo → `.txt` + `.srt` |

Measured (stock 8 GB VRAM split, before the 40-CU unlock):

| Model | Prompt | Generation |
|---|---|---|
| Llama 3.2 3B Q4 | 1398 tok/s | 137 tok/s |
| Llama 3.1 8B Q4 | 618 tok/s | 68 tok/s |
| Qwen2.5 14B Q4 | 316 tok/s | 37 tok/s |

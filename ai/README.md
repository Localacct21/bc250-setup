# AI on the BC250

Everything runs on the BC250 GPU through **Vulkan**. ROCm doesn't support this chip.
Models are read from the Pi 5's `ai_drive` share, which auto-mounts at **`/mnt/ai_drive`**.

## Quick commands (type in a terminal)

| Command | What it does |
|---|---|
| `ai-chat` | Chat with Qwen2.5-7B. Then open http://localhost:8080 |
| `ai-chat llama-3.1` | Chat with any model whose name contains this text |
| `ai-chat coder` | Qwen2.5-Coder-7B |
| `ai-chat vision` | MiniCPM-V 2.6: attach images in the web UI |
| `ai-chat list` | Show all chat models |
| `ai-image "a prompt"` | FLUX.1 Schnell image (~45 s at 768x768). Saved in `~/AI/outputs` |
| `ai-transcribe file.mp3` | Whisper speech-to-text. Writes `.txt` + `.srt` next to the file |

The `ai-chat` server also exposes an OpenAI-compatible API at `http://localhost:8080/v1`,
for apps such as Open WebUI, Continue or SillyTavern.

## Measured speed (stock 8 GB VRAM split)

| Model | Prompt reading | Generation |
|---|---|---|
| Llama 3.2 3B Q4 | 1,398 tok/s | 137 tok/s |
| Llama 3.1 8B Q4 | 618 tok/s | 68 tok/s |
| Qwen2.5 14B Q4 | 316 tok/s | 37 tok/s |
| FLUX Schnell 768² (4 steps) | | ~47 s per image |
| Whisper large-v3-turbo | | 20 s of audio in ~4.7 s |

## Where things live

- Programs: `~/.local/opt/{llama.cpp,stable-diffusion.cpp,whisper.cpp}`, linked into `~/.local/bin`
- Local copies, for speed: `~/AI/models/` (FLUX, FLUX text encoders + VAE, Whisper)
- Build container for whisper.cpp: distrobox `ai-build`
- Share mount: `/etc/fstab` entry, with the login in `/etc/samba/credentials/ai_drive` (readable by root only)

## Tips

- Loading a model over Wi-Fi runs at about 30 MB/s, so a 5 GB model takes about 3 minutes the first time.
  Copy favourites to `~/AI/models/` and `ai-chat` will find them there too.
- The SDXL GGUF on the drive is only the UNet. It also needs SDXL text encoders and a VAE, which aren't on the drive.
- PyTorch models (XTTS, Kokoro, CogVideoX, LivePortrait, MuseTalk, Real-ESRGAN) are not set up.
  They need ROCm, which doesn't officially support the BC250's GPU (gfx1013).

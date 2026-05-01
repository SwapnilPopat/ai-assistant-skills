---
name: local-llm-setup
description: Install and run local LLMs on your own hardware using Ollama, LM Studio, llama.cpp, or vLLM. Use when setting up a local inference stack as a fallback for paid copilots, for offline work, or for privacy-sensitive prompts.
source: self
date_added: 2026-05-01
---

# Local LLM Setup

Stand up a reliable local inference stack you can drive from a terminal, an IDE plugin, or any OpenAI-compatible client.

## When to Use

- You ran out of premium copilot tokens and need a working fallback today
- You want a private, offline assistant for proprietary code or regulated data
- You need a stable OpenAI-compatible HTTP endpoint on `localhost` for tools like Continue, Cline, Aider, or custom scripts
- You want to compare quality and latency of multiple local models on the same prompts

## Pick A Runner

| Runner | Best For | OpenAI-Compatible API | Notes |
| --- | --- | --- | --- |
| Ollama | Fastest path on Windows/macOS/Linux, CLI + daemon | Yes (`/v1`) on `:11434` | One-command model pulls, GGUF under the hood |
| LM Studio | GUI for browsing/quantizing/serving models | Yes, toggleable server | Good for non-CLI users; same GGUF runtime |
| llama.cpp (`llama-server`) | Maximum control, latest quant formats, embeddings | Yes (`/v1`) | Build from source for newest CPU/GPU kernels |
| vLLM | Multi-user serving, high throughput, GPU only | Yes | Use when you have a real GPU and concurrent clients |
| TGI (HF) | Production HF model hosting | OpenAI-compat shim | Heavier; mostly for shared servers |

Default recommendation for an individual developer: **Ollama** for daily use, **llama.cpp** when you need a feature Ollama lags on, **vLLM** if you have a 16GB+ GPU and want concurrency.

## Quick Start: Ollama

```bash
# Install (Windows: winget install Ollama.Ollama; macOS: brew install ollama; Linux: curl -fsSL https://ollama.com/install.sh | sh)
ollama serve            # starts the daemon on :11434
ollama pull qwen2.5-coder:7b-instruct
ollama run qwen2.5-coder:7b-instruct "write a python function to debounce a callback"
```

Use it from any OpenAI client by pointing `base_url` at `http://localhost:11434/v1` and using any non-empty API key.

## Quick Start: llama.cpp Server

```bash
# Build with GPU support (CUDA example)
cmake -B build -DGGML_CUDA=ON && cmake --build build --config Release -j

# Serve a GGUF model with an OpenAI-compatible endpoint
./build/bin/llama-server \
  -m models/qwen2.5-coder-7b-instruct-q4_k_m.gguf \
  -c 16384 -ngl 999 --host 0.0.0.0 --port 8080
```

## Hardware Reality Check

Before pulling a model, verify it will fit. Approximate VRAM (or RAM if CPU-only) for a dense model at common quantizations:

- `Q8_0` ≈ 1.05 × params (GB)
- `Q5_K_M` ≈ 0.70 × params
- `Q4_K_M` ≈ 0.58 × params
- `Q3_K_M` ≈ 0.45 × params

Add ~1–3 GB for KV cache at 8k context, more for longer contexts. If the math says you have ~10% headroom or less, drop one quant level or one model size.

See `local-llm-model-selection` for choosing a specific model and quant for your machine, and `local-llm-performance-tuning` for squeezing more out of it.

## Operational Hygiene

- Pin model versions (`qwen2.5-coder:7b-instruct-q4_K_M`, not just `qwen2.5-coder`) so behavior is reproducible.
- Keep the daemon bound to `127.0.0.1` unless you intentionally share it on a trusted LAN; never expose it to the public internet without auth in front.
- Store models on a fast SSD; cold-load times dominate first-token latency on spinning disks.
- Log prompts/outputs locally only when you actually need them, and exclude that directory from any cloud sync.

## Verification Checklist

- [ ] `curl http://localhost:<port>/v1/models` returns the expected model id
- [ ] A 200-token completion returns in a sane time (rule of thumb: > 10 tok/s on a modern laptop CPU for a 7B Q4 model, > 40 tok/s on a midrange GPU)
- [ ] System stays responsive under load (no swap thrash, GPU memory not pegged at 100%)
- [ ] Restart of the runner brings the same model back without reconfiguration

## References

- Ollama docs: <https://github.com/ollama/ollama>
- llama.cpp: <https://github.com/ggerganov/llama.cpp>
- vLLM: <https://github.com/vllm-project/vllm>
- LM Studio: <https://lmstudio.ai>

# atomic_llama_turbo

A lightweight unified `zsh` wrapper for serving local GGUF models via **Atomic Chat**'s bundled `llama.cpp` backends (upstream and TurboQuant) on Apple Silicon Macs (tested on MacBook Air M5, 16 GB unified memory), tuned for **Hermes Agent**.

## Prerequisites

* macOS on Apple Silicon (ARM64)
* `zsh`
* [Atomic Chat](https://atomic.chat/) installed with:
  * **TurboQuant backend** (`b10298-2.1.1`) under `~/Library/Application Support/Atomic Chat/data/llamacpp/backends/`
  * **Upstream backend** (`b13742`) under `~/Library/Application Support/Atomic Chat/data/llamacpp-upstream/backends/`
* Models downloaded under `~/Library/Application Support/Atomic Chat/data/llamacpp/models/`:
  * `unsloth/gpt-oss-20b-Q4_K_M/model.gguf`
  * `openbmb/MiniCPM5-15B-A2_5B-Q4_K_M/model.gguf`
  * `JetBrains/Mellum2_1-12B-A2_5B-Thinking-Q4_K_M/model.gguf`

## Setup

Make the script executable:

```zsh
chmod +x serve.zsh
```

## Usage

```zsh
./serve.zsh <gpt|minicpm|mellum> [extra llama-server args...]
```

### Examples

```zsh
# Serve GPT-OSS 20B (Q4_K_M)
./serve.zsh gpt

# Serve MiniCPM5 15B A2.5B (Q4_K_M)
./serve.zsh minicpm

# Serve Mellum 2.1 12B A2.5B Thinking (Q4_K_M) with TurboQuant KV cache
./serve.zsh mellum

# Pass extra ad-hoc flags to llama-server
./serve.zsh gpt -v
./serve.zsh minicpm -c 32768
```

The server binds to port `1337` with `--no-webui` enabled by default.

## Model Profiles

| Argument | Model | Backend | Context (`-c`) | KV Cache (`-ctk` / `-ctv`) | Extra Flags |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `gpt` | `unsloth/gpt-oss-20b-Q4_K_M` | Upstream (`b13742`) | `65536` | `q8_0` | `-lm none` |
| `minicpm` | `openbmb/MiniCPM5-15B-A2_5B-Q4_K_M` | Upstream (`b13742`) | `131072` | `q8_0` | — |
| `mellum` | `JetBrains/Mellum2_1-12B-A2_5B-Thinking-Q4_K_M` | TurboQuant (`b10298-2.1.1`) | `131072` | `turbo4` | — |

### Shared Defaults

* **Batch size:** `-b 1024`
* **Sampling:** `--min-p 0 --temp 1.0 --repeat-penalty 1.05`
* **Slots:** `-np 1` (without `--kv-unified`)
* **UI:** `--no-webui`
* **Port:** `--port 1337`

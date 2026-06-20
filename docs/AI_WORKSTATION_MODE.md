# Local AI Workstation Mode

A future profile for running local models, notebooks, and AI agent tooling. This document is a foundation spec; the full implementation is queued.

## Goals

- Run local LLMs with Ollama or llama.cpp.
- Provide Python ML/data-science basics.
- Detect and document GPU capabilities (ROCm/CUDA).
- Offer manual-auth guidance for cloud AI providers.
- Define a local model storage policy.

## Planned packages

| Category | Tools |
|---|---|
| Local LLMs | `ollama` or `llama.cpp` |
| Python ML | `python3` with `numpy`, `pandas`, `matplotlib`, `jupyterlab`, `torch` (CPU or ROCm) |
| Notebooks | JupyterLab or VS Code notebooks |
| GPU detection | `rocm-smi`, `nvidia-smi`, `vulkaninfo` |
| Agent CLI notes | Kimi Code, OpenCode, Codex, Claude Code, Gemini CLI (manual install/auth) |

## GPU capability checker (planned)

A future `lennert-hw-scan` enhancement will report:

- ROCm/CUDA-capable GPUs
- Available VRAM
- Vulkan compute support
- Recommended runtime (CPU, ROCm, CUDA)

## Manual auth for cloud providers

No cloud AI credentials belong in the repo. Authenticate each CLI manually:

- **OpenAI**: `openai api` or official CLI after API key setup
- **Anthropic**: Claude Code `claude auth login`
- **Google**: Gemini CLI `gcloud auth application-default login`
- **Kimi**: follow the Kimi Code desktop/cli onboarding

## Local model storage policy

- Store models under `~/Models/` or a dedicated data drive.
- Exclude model weights from backups and sync (they are large and reproducible).
- Use Ollama's default `~/.ollama/models` or a symlink to the data drive.

## Current status

- `ai-agent-workstation` profile is a stub in `modules/profiles/default.nix`.
- Open-source runtimes (Python, Node.js, Rust) are already installed in `modules/devtools/agents.nix`.
- Ollama, ROCm/CUDA tools, and Jupyter are not installed yet.
- Next step: add Ollama and a GPU detection helper, then verify inside the VM (CPU path) and on bare metal (GPU path).

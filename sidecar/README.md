# Code-embedding sidecar (nomic-embed-code)

`nomic-embed-code` does not run in Ollama (its GGUF crashes llama.cpp's last-token pooling). This is a
small Python service that serves it via `sentence-transformers` (its supported runtime), exposing an
Ollama-compatible `/api/embed` endpoint so the Rails app's generic `OllamaAdapter` can call it unchanged.

## Setup

```bash
cd sidecar
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
```

## Run

For sustained workloads (imports, reindexing) use the supervisor, which auto-restarts the server:

```bash
nohup bash sidecar/run.sh >/dev/null 2>&1 & disown
```

The supervisor logs to `claude-project-data/rails-on-rails/logs/sidecar.log` and sets
`PYTORCH_ENABLE_MPS_FALLBACK=1`. PyTorch's MPS allocator can segfault under sustained inference (the
`MPSHeapAllocatorImpl::release_available_cached_buffers` crash); `embed_server.py` calls
`torch.mps.empty_cache()` after every request to keep the buffer cache from accumulating, and the
supervisor restarts the server if it still dies. Sustained embedding can also exhaust MPS unified memory,
which surfaces as a caught `RuntimeError: MPS backend out of memory` rather than a process death; on that
error `embed_server.py` calls `os._exit(1)` so the supervisor reloads a fresh model with clean memory
instead of the server wedging into a state where every request returns 500. Clients should retry a failed
batch with enough backoff (30-60s) to outwait the reload. Set `SIDECAR_DEVICE=cpu` to avoid MPS entirely
(stable but much slower).

A bare server (no auto-restart) is fine for single queries:

```bash
cd sidecar
.venv/bin/uvicorn embed_server:app --host 127.0.0.1 --port 8081
```

First start downloads `nomic-ai/nomic-embed-code` (~14GB) from Hugging Face and loads it on Apple Silicon
(`mps`). The Rails code-embedding path points at `http://localhost:8081` via `RAG_CODE_EMBED_BASE`.

## Contract

- `POST /api/embed  {"input": ["..."], "input_type": "document"|"query"}` -> `{"embeddings": [[...]]}`.
  Queries get nomic's `prompt_name="query"` prefix; documents do not.
- `GET /api/tags` -> `{"models": [{"name": ..., "digest": <hf commit>}]}` (used as the stored
  `embed_model_version`).

Override the model with `SIDECAR_MODEL`, device with `SIDECAR_DEVICE`.

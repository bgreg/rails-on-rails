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

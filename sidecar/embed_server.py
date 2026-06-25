import hashlib
import os

import torch
from fastapi import FastAPI
from pydantic import BaseModel
from sentence_transformers import SentenceTransformer

MODEL_NAME = os.environ.get("SIDECAR_MODEL", "nomic-ai/nomic-embed-code")
DEVICE = os.environ.get("SIDECAR_DEVICE", "mps")
MAX_SEQ_LENGTH = int(os.environ.get("SIDECAR_MAX_SEQ_LEN", "2048"))

app = FastAPI()
model = SentenceTransformer(MODEL_NAME, trust_remote_code=True, device=DEVICE)
model.max_seq_length = MAX_SEQ_LENGTH


def release_device_cache():
    if DEVICE == "mps" and hasattr(torch, "mps"):
        torch.mps.empty_cache()
    elif DEVICE == "cuda" and torch.cuda.is_available():
        torch.cuda.empty_cache()


def model_version(name):
    repo = "models--" + name.replace("/", "--")
    ref = os.path.expanduser(f"~/.cache/huggingface/hub/{repo}/refs/main")
    try:
        with open(ref) as handle:
            return handle.read().strip()[:19]
    except OSError:
        return hashlib.sha256(name.encode()).hexdigest()[:19]


VERSION = model_version(MODEL_NAME)


class EmbedRequest(BaseModel):
    model: str | None = None
    input: list[str] | str
    input_type: str | None = "document"


@app.post("/api/embed")
def embed(request: EmbedRequest):
    texts = request.input if isinstance(request.input, list) else [request.input]
    try:
        with torch.inference_mode():
            if request.input_type == "query":
                vectors = model.encode(texts, prompt_name="query", normalize_embeddings=True)
            else:
                vectors = model.encode(texts, normalize_embeddings=True)
    except RuntimeError as exc:
        if "out of memory" in str(exc).lower():
            release_device_cache()
            os._exit(1)
        raise
    embeddings = [vector.tolist() for vector in vectors]
    release_device_cache()
    return {"embeddings": embeddings}


@app.get("/api/tags")
def tags():
    return {"models": [{"name": MODEL_NAME, "digest": VERSION}]}

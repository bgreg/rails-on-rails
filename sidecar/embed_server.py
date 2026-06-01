import hashlib
import os

from fastapi import FastAPI
from pydantic import BaseModel
from sentence_transformers import SentenceTransformer

MODEL_NAME = os.environ.get("SIDECAR_MODEL", "nomic-ai/nomic-embed-code")
DEVICE = os.environ.get("SIDECAR_DEVICE", "mps")

app = FastAPI()
model = SentenceTransformer(MODEL_NAME, trust_remote_code=True, device=DEVICE)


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
    if request.input_type == "query":
        vectors = model.encode(texts, prompt_name="query", normalize_embeddings=True)
    else:
        vectors = model.encode(texts, normalize_embeddings=True)
    return {"embeddings": [vector.tolist() for vector in vectors]}


@app.get("/api/tags")
def tags():
    return {"models": [{"name": MODEL_NAME, "digest": VERSION}]}

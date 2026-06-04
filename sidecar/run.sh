#!/usr/bin/env bash
set -u

cd "$(dirname "$0")"

export PYTORCH_ENABLE_MPS_FALLBACK="${PYTORCH_ENABLE_MPS_FALLBACK:-1}"
export SIDECAR_DEVICE="${SIDECAR_DEVICE:-mps}"
export TOKENIZERS_PARALLELISM="${TOKENIZERS_PARALLELISM:-false}"

PORT="${SIDECAR_PORT:-8081}"
HOST="${SIDECAR_HOST:-127.0.0.1}"
LOG="${SIDECAR_LOG:-$HOME/Workspace/claude-project-data/rails-on-rails/logs/sidecar.log}"
mkdir -p "$(dirname "$LOG")"

while true; do
  echo "[$(date -u +%FT%TZ)] starting sidecar device=$SIDECAR_DEVICE host=$HOST port=$PORT" >>"$LOG"
  .venv/bin/uvicorn embed_server:app --host "$HOST" --port "$PORT" >>"$LOG" 2>&1
  code=$?
  echo "[$(date -u +%FT%TZ)] sidecar exited code=$code; restarting in 2s" >>"$LOG"
  sleep 2
done

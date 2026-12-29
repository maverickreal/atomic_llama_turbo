#!/usr/bin/env zsh

set -euo pipefail

SERVER_TQ="$HOME/Library/Application Support/Atomic Chat/data/llamacpp/backends/b10298-2.1.1/macos-arm64/build/bin/llama-server"
SERVER_US="$HOME/Library/Application Support/Atomic Chat/data/llamacpp-upstream/backends/b13742/macos-arm64/build/bin/llama-server"

GPT_LABEL="unsloth/gpt-oss-20b-Q4_K_M"
MINICPM_LABEL="openbmb/MiniCPM5-15B-A2_5B-Q4_K_M"
MELLUM_LABEL="JetBrains/Mellum2_1-12B-A2_5B-Thinking-Q4_K_M"

usage() {
  echo "Usage: ${0:t} <gpt|minicpm|mellum> [extra llama-server args...]" >&2
  exit 1
}

[[ $# -ge 1 ]] || usage

TARGET="${(L)1}"
shift

typeset -a EXTRA_FLAGS=()

case "$TARGET" in
  gpt)
    SERVER="$SERVER_US"
    MODEL_SELECTED="$GPT_LABEL"
    CTX=65536
    KV_TYPE="q8_0"
    EXTRA_FLAGS=(-lm none)
    ;;
  minicpm)
    SERVER="$SERVER_US"
    MODEL_SELECTED="$MINICPM_LABEL"
    CTX=131072
    KV_TYPE="q8_0"
    ;;
  mellum)
    SERVER="$SERVER_TQ"
    MODEL_SELECTED="$MELLUM_LABEL"
    CTX=131072
    KV_TYPE="turbo4"
    ;;
  *)
    echo "Unknown model: $TARGET" >&2
    usage
    ;;
esac

MODEL_PATH="$HOME/Library/Application Support/Atomic Chat/data/llamacpp/models/$MODEL_SELECTED/model.gguf"

exec "$SERVER" \
  -m "$MODEL_PATH" \
  -a "$MODEL_SELECTED" \
  -c "$CTX" \
  -b 1024 \
  --port 1337 \
  --min-p 0 \
  --temp 1.0 \
  --repeat-penalty 1.05 \
  --no-webui \
  -ctk "$KV_TYPE" \
  -ctv "$KV_TYPE" \
  -np 1 \
  "${EXTRA_FLAGS[@]}" \
  "$@"

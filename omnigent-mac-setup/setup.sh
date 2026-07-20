#!/usr/bin/env bash
# 仅向 ~/.omnigent/config.yaml 注册 Grok Build + Reasonix ACP agents
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OMNIGENT_CONFIG="${HOME}/.omnigent/config.yaml"

mkdir -p "${HOME}/.omnigent"
python3 "${SCRIPT_DIR}/scripts/merge_omnigent_config.py" \
  "${SCRIPT_DIR}/templates/omnigent-config.snippet.yaml" \
  "${OMNIGENT_CONFIG}"

echo "OK: Grok Build + Reasonix 已写入 ${OMNIGENT_CONFIG}"

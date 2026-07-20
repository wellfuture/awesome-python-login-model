#!/usr/bin/env bash
# 注册 Grok Build + Reasonix（含默认模型）到 Omnigent / Grok / Reasonix 配置
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OMNIGENT_CONFIG="${HOME}/.omnigent/config.yaml"

mkdir -p "${HOME}/.omnigent" "${HOME}/.grok" "${HOME}/.reasonix"

python3 "${SCRIPT_DIR}/scripts/merge_omnigent_config.py" \
  "${SCRIPT_DIR}/templates/omnigent-config.snippet.yaml" \
  "${OMNIGENT_CONFIG}"

# Grok 默认模型（不覆盖已有 config.toml，仅在没有时创建）
if [[ ! -f "${HOME}/.grok/config.toml" ]]; then
  cp "${SCRIPT_DIR}/templates/grok-models.toml" "${HOME}/.grok/config.toml"
fi

# Reasonix 默认模型（不覆盖已有 config.toml，仅在没有时创建）
if [[ ! -f "${HOME}/.reasonix/config.toml" ]]; then
  cp "${SCRIPT_DIR}/templates/reasonix-models.toml" "${HOME}/.reasonix/config.toml"
fi

echo "OK: Grok (grok-build) + Reasonix (MiniMax-M3) 已写入配置"

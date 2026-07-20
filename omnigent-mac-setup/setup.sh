#!/usr/bin/env bash
# Omnigent Mac 一键配置：MiniMax + Grok + Reasonix + Kimi
# 用法: bash setup.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OMNIGENT_DIR="${HOME}/.omnigent"
OMNIGENT_CONFIG="${OMNIGENT_DIR}/config.yaml"
ENV_FILE="${OMNIGENT_DIR}/.env"

echo "==> Omnigent Mac 配置脚本"
echo "    配置目录: ${OMNIGENT_DIR}"
mkdir -p "${OMNIGENT_DIR}"

# ---------------------------------------------------------------------------
# 1. API Keys（从环境变量读取，或提示用户输入）
# ---------------------------------------------------------------------------
if [[ -z "${MINIMAX_API_KEY:-}" ]]; then
  read -rsp "请输入 MiniMax API Key (sk-cp-...): " MINIMAX_API_KEY
  echo
fi

if [[ -z "${XAI_API_KEY:-}" ]]; then
  read -rsp "请输入 xAI API Key (可选，Grok 用，直接回车跳过): " XAI_API_KEY || true
  echo
fi

# ---------------------------------------------------------------------------
# 2. 安装 CLI（若缺失）
# ---------------------------------------------------------------------------
install_if_missing() {
  local cmd="$1"
  local hint="$2"
  if command -v "${cmd}" >/dev/null 2>&1; then
    echo "  ✓ ${cmd} 已安装: $(command -v "${cmd}")"
  else
    echo "  ✗ ${cmd} 未安装 — ${hint}"
  fi
}

echo ""
echo "==> 检查依赖 CLI"
install_if_missing omni "运行: curl -fsSL https://omnigent.ai/install.sh | sh"
install_if_missing grok "运行: curl -fsSL https://x.ai/cli/install.sh | bash"
install_if_missing reasonix "运行: npm i -g reasonix  或  brew install esengine/reasonix/reasonix"
install_if_missing kimi "运行: curl -fsSL https://code.kimi.com/kimi-code/install.sh | bash"

if ! command -v omni >/dev/null 2>&1 && ! command -v omnigent >/dev/null 2>&1; then
  echo ""
  read -rp "未检测到 Omnigent，是否现在安装? [y/N] " ans
  if [[ "${ans}" =~ ^[Yy]$ ]]; then
    curl -fsSL https://omnigent.ai/install.sh | sh
    export PATH="${HOME}/.local/bin:${PATH}"
  fi
fi

# ---------------------------------------------------------------------------
# 3. 写入环境变量文件
# ---------------------------------------------------------------------------
echo ""
echo "==> 写入 ${ENV_FILE}"
cat > "${ENV_FILE}" <<EOF
# Omnigent / Claude / Codex / Reasonix 共用
export MINIMAX_API_KEY="${MINIMAX_API_KEY}"
export ANTHROPIC_BASE_URL="https://api.minimaxi.com/anthropic"
export ANTHROPIC_API_KEY="${MINIMAX_API_KEY}"
export ANTHROPIC_MODEL="MiniMax-M3"
export ANTHROPIC_DEFAULT_SONNET_MODEL="MiniMax-M3"
export ANTHROPIC_DEFAULT_OPUS_MODEL="MiniMax-M3"
export ANTHROPIC_DEFAULT_HAIKU_MODEL="MiniMax-M3"
export ANTHROPIC_SMALL_FAST_MODEL="MiniMax-M3"
export CLAUDE_CODE_AUTO_COMPACT_WINDOW="1000000"
EOF

if [[ -n "${XAI_API_KEY:-}" ]]; then
  echo "export XAI_API_KEY=\"${XAI_API_KEY}\"" >> "${ENV_FILE}"
fi

chmod 600 "${ENV_FILE}"

# 追加到 zshrc（若尚未添加）
if ! grep -q "omnigent/.env" "${HOME}/.zshrc" 2>/dev/null; then
  cat >> "${HOME}/.zshrc" <<'ZSHRC'

# Omnigent + MiniMax + Grok + Reasonix
[[ -f ~/.omnigent/.env ]] && source ~/.omnigent/.env
ZSHRC
  echo "  ✓ 已追加 source 到 ~/.zshrc"
fi

# shellcheck disable=SC1090
source "${ENV_FILE}"

# ---------------------------------------------------------------------------
# 4. Claude Code → MiniMax
# ---------------------------------------------------------------------------
echo ""
echo "==> 配置 Claude Code (MiniMax)"
mkdir -p "${HOME}/.claude"
cp "${SCRIPT_DIR}/templates/claude-settings.json" "${HOME}/.claude/settings.json"
# 替换占位符
if [[ "$(uname)" == "Darwin" ]]; then
  sed -i '' "s|YOUR_MINIMAX_API_KEY|${MINIMAX_API_KEY}|g" "${HOME}/.claude/settings.json"
else
  sed -i "s|YOUR_MINIMAX_API_KEY|${MINIMAX_API_KEY}|g" "${HOME}/.claude/settings.json"
fi
echo "  ✓ ~/.claude/settings.json"

# ---------------------------------------------------------------------------
# 5. Codex → MiniMax
# ---------------------------------------------------------------------------
echo ""
echo "==> 配置 Codex (MiniMax)"
mkdir -p "${HOME}/.codex/model-catalogs"
cp "${SCRIPT_DIR}/templates/codex-config.toml" "${HOME}/.codex/config.toml"
cp "${SCRIPT_DIR}/templates/codex-model-catalog.json" "${HOME}/.codex/model-catalogs/custom-catalog.json"
if [[ "$(uname)" == "Darwin" ]]; then
  sed -i '' "s|YOUR_MINIMAX_API_KEY|${MINIMAX_API_KEY}|g" "${HOME}/.codex/config.toml"
else
  sed -i "s|YOUR_MINIMAX_API_KEY|${MINIMAX_API_KEY}|g" "${HOME}/.codex/config.toml"
fi
echo "  ✓ ~/.codex/config.toml"

# ---------------------------------------------------------------------------
# 6. Reasonix → MiniMax
# ---------------------------------------------------------------------------
echo ""
echo "==> 配置 Reasonix (MiniMax)"
mkdir -p "${HOME}/.reasonix"
cp "${SCRIPT_DIR}/templates/reasonix-config.toml" "${HOME}/.reasonix/config.toml"
echo "  ✓ ~/.reasonix/config.toml"

# ---------------------------------------------------------------------------
# 7. Grok config（若有 xAI key）
# ---------------------------------------------------------------------------
if [[ -n "${XAI_API_KEY:-}" ]]; then
  echo ""
  echo "==> 配置 Grok"
  mkdir -p "${HOME}/.grok"
  cp "${SCRIPT_DIR}/templates/grok-config.toml" "${HOME}/.grok/config.toml"
  if [[ "$(uname)" == "Darwin" ]]; then
    sed -i '' "s|YOUR_XAI_API_KEY|${XAI_API_KEY}|g" "${HOME}/.grok/config.toml"
  else
    sed -i "s|YOUR_XAI_API_KEY|${XAI_API_KEY}|g" "${HOME}/.grok/config.toml"
  fi
  echo "  ✓ ~/.grok/config.toml"
fi

# ---------------------------------------------------------------------------
# 8. Omnigent config.yaml — 合并 ACP agents + Gateway
# ---------------------------------------------------------------------------
echo ""
echo "==> 合并 Omnigent config.yaml (Grok + Reasonix ACP)"
python3 "${SCRIPT_DIR}/scripts/merge_omnigent_config.py" \
  "${SCRIPT_DIR}/templates/omnigent-config.snippet.yaml" \
  "${OMNIGENT_CONFIG}"

echo "  ✓ ${OMNIGENT_CONFIG}"

# ---------------------------------------------------------------------------
# 9. 完成
# ---------------------------------------------------------------------------
echo ""
echo "=========================================="
echo "  配置完成！请执行:"
echo ""
echo "  source ~/.omnigent/.env"
echo "  omni setup          # 确认 Claude/Codex Gateway 已生效"
echo ""
echo "  启动各 Agent:"
echo "  omnigent claude              # MiniMax via Claude"
echo "  omnigent codex               # MiniMax via Codex"
echo "  omnigent kimi                # Kimi Code"
echo "  omnigent run --harness acp:grok-build"
echo "  omnigent run --harness acp:reasonix"
echo "=========================================="

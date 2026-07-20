# Omnigent Mac 配置包

在 Mac 上一键配置：

- **Claude** → MiniMax（Anthropic 兼容）
- **Codex** → MiniMax（OpenAI 兼容）
- **Reasonix** → MiniMax + Custom ACP
- **Grok Build** → Custom ACP
- **Kimi Code** → 需在 `omni setup` 中登录（脚本会检测 CLI）

## 快速开始

```bash
# 1. 克隆或进入本目录
cd omnigent-mac-setup

# 2. 运行（会提示输入 MiniMax API Key）
bash setup.sh

# 3. 加载环境变量
source ~/.omnigent/.env

# 4. 打开 Omnigent 配置向导确认 Gateway
omni setup
```

## 启动命令

```bash
omnigent claude                         # Claude harness → MiniMax
omnigent codex                          # Codex harness → MiniMax
omnigent kimi                           # Kimi Code
omnigent run --harness acp:grok-build   # Grok ACP
omnigent run --harness acp:reasonix       # Reasonix ACP
```

## 生成的文件

| 文件 | 用途 |
|------|------|
| `~/.omnigent/config.yaml` | Grok + Reasonix ACP agents |
| `~/.omnigent/.env` | MiniMax / xAI 环境变量 |
| `~/.claude/settings.json` | Claude Code → MiniMax |
| `~/.codex/config.toml` | Codex → MiniMax |
| `~/.reasonix/config.toml` | Reasonix → MiniMax |
| `~/.grok/config.toml` | Grok（若提供 xAI Key） |

## 在 omni setup 中手动确认

脚本写入配置后，仍建议在 `omni setup` 里确认：

1. **Claude** → Gateway → `https://api.minimaxi.com/anthropic`
2. **Codex** → Gateway → `https://api.minimaxi.com/v1`
3. **Kimi Code** → Login（若尚未配置）
4. **Custom ACP agent** → 应显示 Grok Build、Reasonix ✓

## Codex 若报 404 /v1/responses

MiniMax 可能不完全支持 Codex Responses API。可尝试：

```bash
npm install -g @openai/codex@0.57.0
```

并将 `~/.codex/config.toml` 中 `wire_api = "responses"` 改为 `wire_api = "chat"`。

## 安全提示

- 不要将 API Key 提交到 Git
- 若 Key 曾泄露，请在 MiniMax / xAI 控制台轮换

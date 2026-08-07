#!/usr/bin/env bash
# 把 Forge 的 Codex 适配层以 symlink 方式装进 ~/.codex/。
# 单一事实来源留在本仓库，git pull 即完成更新；重复执行安全（幂等）。
set -euo pipefail

FORGE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"

echo "Forge root : $FORGE_ROOT"
echo "Codex home : $CODEX_HOME"
echo

mkdir -p "$CODEX_HOME/agents" "$CODEX_HOME/skills" "$CODEX_HOME/prompts"

# 仓库自身挂到 ~/.codex/forge，prompts 与节点文件按此固定路径引用
ln -sfn "$FORGE_ROOT" "$CODEX_HOME/forge"
echo "linked  $CODEX_HOME/forge -> $FORGE_ROOT"

for f in "$FORGE_ROOT"/codex/agents/*.toml; do
  ln -sfn "$f" "$CODEX_HOME/agents/$(basename "$f")"
  echo "linked  agents/$(basename "$f")"
done

for d in "$FORGE_ROOT"/skills/*/; do
  name="$(basename "$d")"
  ln -sfn "${d%/}" "$CODEX_HOME/skills/$name"
  echo "linked  skills/$name"
done

if compgen -G "$FORGE_ROOT/codex/prompts/*.md" > /dev/null; then
  for f in "$FORGE_ROOT"/codex/prompts/*.md; do
    ln -sfn "$f" "$CODEX_HOME/prompts/$(basename "$f")"
    echo "linked  prompts/$(basename "$f")"
  done
else
  echo "skip    prompts（尚未提供，见 codex/README.md 的移植进度）"
fi

echo
echo "完成。剩余手动步骤："
echo "  1. 把 codex/config.snippet.toml 的 [agents] 配置合入 $CODEX_HOME/config.toml"
echo "  2. 如需 Figma/Playwright 能力，在 config.toml 配置对应 [mcp_servers]"
echo "  3. 用 'codex' 启动后确认 agents 与 skills 已被识别"

#!/usr/bin/env bash
# 把 Forge 接入 Codex：单一 symlink 到 Codex 的原生 skill 发现根。
# 幂等，可重复执行；并清理旧版适配层（agents TOML / prompts shim / skills 逐个链接）遗留的链接。
set -euo pipefail

FORGE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"
AGENTS_SKILLS="${AGENTS_SKILLS:-$HOME/.agents/skills}"

echo "Forge root  : $FORGE_ROOT"
echo "Skills root : $AGENTS_SKILLS"
echo

# 清理旧版安装（指向本仓库的链接才删，不碰其他内容）
cleanup() {
  local link="$1"
  if [ -L "$link" ] && [[ "$(readlink "$link")" == "$FORGE_ROOT"* ]]; then
    rm "$link"
    echo "removed old link  $link"
  fi
}
for f in "$CODEX_HOME"/agents/forge-*.toml "$CODEX_HOME"/prompts/forge-*.md "$CODEX_HOME"/skills/forge-*; do
  [ -e "$f" ] || [ -L "$f" ] || continue
  cleanup "$f"
done
cleanup "$CODEX_HOME/forge"

# 新版：一个 symlink，Codex 启动时原生扫描 ~/.agents/skills/ 发现全部 forge skill
mkdir -p "$AGENTS_SKILLS"
ln -sfn "$FORGE_ROOT/skills" "$AGENTS_SKILLS/forge"
echo "linked  $AGENTS_SKILLS/forge -> $FORGE_ROOT/skills"

echo
echo "完成。说明："
echo "  - 重启 Codex 后生效（启动时扫描 skill 目录）"
echo "  - subagent 并行需要 multi_agent 功能：codex features list 确认为 true，"
echo "    未开启则 codex features enable multi_agent"
echo "  - 更新：cd $FORGE_ROOT && git pull 即可，无需重装"
echo "  - 卸载：rm $AGENTS_SKILLS/forge"

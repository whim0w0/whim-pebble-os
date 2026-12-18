#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source config/upstream.env
mode=${1:-setup}
case "$mode" in setup|check|latest) ;; *) echo '用法：setup.sh [setup|check|latest]' >&2; exit 2;; esac
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
src=PebbleOS
ref=$BASE
if [[ $mode == latest ]]; then
  src=$tmp/upstream
  git clone --depth 1 --no-checkout "$UPSTREAM" "$src"
  ref=$(git -C "$src" rev-parse HEAD)
elif [[ ! -e $src ]]; then
  git clone --no-checkout "$UPSTREAM" "$src"
  git -C "$src" checkout --detach "$BASE"
fi
[[ -d $src/.git ]] || { echo '源码目录不是独立仓库，停止'; exit 1; }
echo "检查上游版本：$ref"
# 在临时索引中顺序重放补丁，不改真实索引。
idx() { GIT_INDEX_FILE="$tmp/index" git -C "$src" "$@"; }
idx read-tree "$ref"
while read -r patch; do
  [[ -n $patch && $patch != '#'* ]] || continue
  echo "检查：$patch"
  idx apply --cached --whitespace=error - < "patches/$patch"
done < patches/series
idx diff --cached --binary "$ref" > "$tmp/all.patch"
echo '补丁重放通过'
[[ $mode == setup ]] || exit 0
[[ $(git -C "$src" rev-parse HEAD) == "$BASE" ]] || { echo '现有源码版本不同，请使用新目录'; exit 1; }
git -C "$src" diff --cached --quiet || { echo '已有暂存修改，停止'; exit 1; }
if ! idx diff --quiet --ignore-submodules=dirty; then
  git -C "$src" diff --quiet --ignore-submodules=dirty || { echo '本地修改与补丁不一致，停止以保护源码'; exit 1; }
  git -C "$src" apply - < "$tmp/all.patch"
fi
idx diff --exit-code --ignore-submodules=dirty --stat
if [[ ${SKIP_SUBMODULES:-0} != 1 ]]; then
  git -C "$src" submodule update --init --recursive --jobs 2
fi

#!/bin/sh
# Markdownはコードブロック以外`bun fmt`の出力に一致させる
# 空行，箇条書きの記号，表の桁揃えを統一するため
# `sh scripts/lint/md-format.sh --fix`で書き換える
set -eu
cd "$(git rev-parse --show-toplevel)"

mode=--check
[ "${1-}" = --fix ] && mode=--write
# globではgitが無視するファイルや入れ子のリポジトリも整形するので，対象はgitから得る
git -c core.quotePath=false ls-files --cached --others --exclude-standard -- \
  '*.md' ':!third_party/' ':!.github/' |
  tr '\n' '\0' | xargs -0 bun fmt "$mode" --embedded-language-formatting=off --no-error-on-unmatched-pattern >&2 || {
  echo "error: run sh scripts/lint/md-format.sh --fix, not plain bun fmt" >&2
  exit 1
}

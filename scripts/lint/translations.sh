#!/bin/sh
# 利用者向けの日本語のドキュメントは英語版<name>.en.mdと相互にリンクし，英語版はLLMによる翻訳であることと，誤りの報告を歓迎することを定型文で明記する
# 英語版の欠落や，定型文の明記漏れは表示するまで気づけないため
set -eu
cd "$(git rev-parse --show-toplevel)"

status=0
docs=$(git -c core.quotePath=false ls-files --cached --others --exclude-standard -- \
  README.md CHANGELOG.md CONTRIBUTING.md SECURITY.md samples/README.md 'docs/user/*.md')

for doc in $docs; do
  case "$doc" in
  *.en.md)
    src="${doc%.en.md}.md"
    if [ ! -f "$src" ]; then
      echo "$doc:1: error: no Japanese original $src" >&2
      status=1
    fi
    if ! grep -qxF "> This is an LLM translation of [the Japanese original]($(basename "$src")). If the two differ, the Japanese original is correct. We apologize for any mistakes; suggestions via an issue or a pull request are greatly appreciated." "$doc"; then
      echo "$doc:1: error: missing the LLM translation notice" >&2
      status=1
    fi
    ;;
  *)
    en="${doc%.md}.en.md"
    if [ ! -f "$en" ]; then
      echo "$doc:1: error: missing English version $en" >&2
      status=1
    elif ! grep -qF "[English]($(basename "$en"))" "$doc"; then
      echo "$doc:1: error: no link to $(basename "$en")" >&2
      status=1
    fi
    ;;
  esac
done
exit $status

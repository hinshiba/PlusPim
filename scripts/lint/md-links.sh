#!/bin/sh
# Markdownの相対リンクは実在するファイルを，アンカーはその見出しを指す
# ドキュメントの移動や見出しの変更でリンクが切れても，表示するまで気づけないため
set -eu
cd "$(git rev-parse --show-toplevel)"

# 見出しのアンカーはGitHubの規則を近似する．小文字にし，句読点を除き，空白を-にする
prog=$(cat <<'EOF'
function slug(h) {
  h = tolower(h)
  gsub(/[]["!#$%&\047()*+,.\/:;<=>?@\\^`{|}~]/, "", h)
  gsub(/，|．|、|。|（|）|「|」|『|』|【|】|：|・|／|！|？|〜|＋|→|×/, "", h)
  gsub(/ /, "-", h)
  return h
}
function norm(p,   n, part, out, i, k, r) {
  n = split(p, part, "/")
  k = 0
  for (i = 1; i <= n; i++) {
    if (part[i] == "" || part[i] == ".") continue
    if (part[i] == "..") { if (k == 0) return ""; k--; continue }
    out[++k] = part[i]
  }
  r = ""
  for (i = 1; i <= k; i++) r = r (i > 1 ? "/" : "") out[i]
  return r
}
function report(msg) {
  print msg > "/dev/stderr"
  status = 1
}
{ files[++nfiles] = $0; known[$0] = 1 }
END {
  for (f = 1; f <= nfiles; f++) {
    file = files[f]
    fence = 0
    lineno = 0
    while ((getline line < file) > 0) {
      lineno++
      if (line ~ /^[ \t]*(```|~~~)/) { fence = !fence; continue }
      if (fence) continue
      if (line ~ /^#+ /) {
        s = slug(substr(line, index(line, " ") + 1))
        a = (count[file, s]++ ? s "-" (count[file, s] - 1) : s)
        anchors[file, a] = 1
      }
      gsub(/`[^`]*`/, "", line)
      while (match(line, /\]\([^)]*\)/)) {
        target = substr(line, RSTART + 2, RLENGTH - 3)
        line = substr(line, RSTART + RLENGTH)
        sub(/ .*/, "", target)
        if (target == "" || target ~ /^[A-Za-z][A-Za-z0-9+.-]*:/) continue
        links[++nlinks] = file SUBSEP lineno SUBSEP target
      }
    }
    close(file)
  }
  for (l = 1; l <= nlinks; l++) {
    split(links[l], part, SUBSEP)
    file = part[1]; target = part[3]
    anchor = ""
    if (i = index(target, "#")) { anchor = substr(target, i + 1); target = substr(target, 1, i - 1) }
    if (target == "") {
      path = file
    } else {
      dir = file
      if (!sub(/\/[^\/]*$/, "", dir)) dir = ""
      path = norm(target ~ /^\// ? target : dir "/" target)
      if (path == "" || system("test -e '" path "'") != 0) {
        report(file ":" part[2] ": error: missing " part[3])
        continue
      }
    }
    if (anchor != "" && anchor !~ /%/ && (path in known) && !((path, tolower(anchor)) in anchors))
      report(file ":" part[2] ": error: no heading for #" anchor " in " path)
  }
  exit status
}
EOF
)

git -c core.quotePath=false ls-files --cached --others --exclude-standard -- '*.md' |
  grep -v -e '^third_party/' -e '/node_modules/' | awk "$prog"

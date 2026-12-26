#!/bin/sh
# 日本語のMarkdownでは，和文の隣に空白を入れず，半角の括弧の外側に空白を入れ，コードどうしを`, `で区切る
# 表記の揺れは検索の漏れと無関係な差分を生むため
# `sh scripts/lint/md-notation.sh --fix`で書き換える
set -eu
cd "$(git rev-parse --show-toplevel)"

prog=$(cat <<'EOF_PERL'
use strict;
use utf8;
use open qw(:std :encoding(UTF-8));

my $fix = shift @ARGV eq '--fix';
my $ja = qr/[\p{Han}\p{Hiragana}\p{Katakana}ー]/;
my $wide = qr/[\p{Han}\p{Hiragana}\p{Katakana}ー，．「」]/;

# 書き換えない部分を私用領域の1文字に置き換える．\x{E000}はコード，\x{E001}はリンク先，\x{E002}はHTMLのタグ
sub normalize {
  my ($s) = @_;
  my %kept;
  my $keep = sub { my ($mark, $text) = @_; push @{ $kept{$mark} }, $text; $mark };
  $s =~ s/(`+)(?!`).*?(?<!`)\1(?!`)/$keep->("\x{E000}", $&)/ge;
  $s =~ s/\]\([^)]*\)/$keep->("\x{E001}", $&)/ge;
  $s =~ s/<[^<>]+>/$keep->("\x{E002}", $&)/ge;

  my $open = qr/(?:\*\*|\[)*/;
  my $close = qr/(?:\*\*|\x{E001})*/;
  my $latin = qr/[A-Za-z0-9\x{E000}]/;
  $s =~ tr/、。（）/，．()/;
  $s =~ s/$wide$close\K +(?=$open(?:$wide|\.?$latin|\$))//g;
  $s =~ s/(?:$latin|[A-Za-z]#)$close\K +(?=$open$wide)//g;
  $s =~ s/(?:$ja|\x{E000})$close\K(?=\()/ /g;
  $s =~ s/\)\K(?=$open(?:$ja|\x{E000}))/ /g;
  $s =~ s/\x{E000}$close\K，(?=$open\x{E000})/, /g;

  $s =~ s/([\x{E000}-\x{E002}])/shift @{ $kept{$1} }/ge;
  return $s;
}

my $status = 0;
for my $file (grep { -e } @ARGV) {
  open my $in, '<', $file or die "$file: $!";
  my @lines = <$in>;
  close $in;
  my $fence = 0;
  my $changed = 0;
  for my $i (0 .. $#lines) {
    if ($lines[$i] =~ /^[\s>]*(?:```|~~~)/) { $fence = !$fence; next }
    next if $fence;
    my $want = normalize($lines[$i]);
    next if $want eq $lines[$i];
    if ($fix) { $lines[$i] = $want; $changed = 1; next }
    print STDERR "$file:", $i + 1, ": error: write as: $want";
    $status = 1;
  }
  if ($changed) {
    open my $out, '>', $file or die "$file: $!";
    print $out @lines;
    close $out;
  }
}
exit $status;
EOF_PERL
)

git -c core.quotePath=false ls-files --cached --others --exclude-standard -- \
  '*.md' ':!*.en.md' ':!third_party/' ':!.github/' |
  tr '\n' '\0' | xargs -0 perl -e "$prog" -- "${1-}"

#!/bin/sh
# 日本語のMarkdownの文体と句点は，段落か項目かと，利用者向けの文書かどうかで決める
# 文ごとに迷わないようにするため．詳細は docs/developer/STYLE.md
set -eu
cd "$(git rev-parse --show-toplevel)"

prog=$(cat <<'EOF_PERL'
use strict;
use utf8;
use open qw(:std :encoding(UTF-8));

my $ja = qr/[\p{Han}\p{Hiragana}\p{Katakana}ー]/;
my $polite = qr/(?:です|ます|ません|でした|ました|ましょう|ください)/;
my $status = 0;

sub report {
  my ($file, $line, $message) = @_;
  print STDERR "$file:$line: error: $message\n";
  $status = 1;
}

# 判定に関わらないコード，画像，リンク先，HTMLのタグ，強調を除く
sub plain {
  my ($s) = @_;
  $s =~ s/(`+)(?!`).*?(?<!`)\1(?!`)/`/g;
  $s =~ s/!\[[^\]]*\]\([^)]*\)//g;
  $s =~ s/\]\([^)]*\)/]/g;
  $s =~ s/<[^<>]+>//g;
  $s =~ s/\*\*|[\[\]]//g;
  $s =~ s/^\s+|\s+$//g;
  return $s;
}

# 項目: 見出し，箇条書きの項目，表のセル
sub item {
  my ($file, $line, $s) = @_;
  report($file, $line, 'no 句点 at the end of an item') if $s =~ /．$/;
  report($file, $line, 'use 常体 or 体言止め in an item') if $s =~ /$polite(?!\p{Hiragana})|$polite(?=が|か|の|し|けれど)/;
}

# 段落の1行．$introは，箇条書き，表，コードブロックの直前の行であることを示す
sub paragraph {
  my ($file, $line, $s, $user, $intro) = @_;
  return if $s !~ $ja || $s =~ /:$|^_Avoid_:|^日本語 \|/;
  report($file, $line, 'end each line of a paragraph with 句点') if $s !~ /．$/ && !$intro;
  report($file, $line, 'start a new line after 句点') if $s =~ /．(?=.)/;
  if ($user) {
    report($file, $line, 'use 敬体 in a paragraph for users') if $s =~ /[うくぐすつぬぶむるいただ]．/ && $s !~ /$polite か?．/x;
  } else {
    report($file, $line, 'use 常体 in a paragraph for developers') if $s =~ /$polite(?!\p{Hiragana})|$polite(?=が|か|の|し|けれど)/;
  }
}

for my $file (grep { -e } @ARGV) {
  my $user = -e ($file =~ s/\.md$/.en.md/r);
  open my $in, '<', $file or die "$file: $!";
  my ($fence, $in_item, @para) = (0, 0);
  my $flush = sub {
    my ($intro) = @_;
    paragraph($file, @{ $para[$_] }, $user, $intro && $_ == $#para) for 0 .. $#para;
    @para = ();
  };
  while (my $raw = <$in>) {
    $raw =~ s/^(?:\s*>)+ ?//;
    if ($raw =~ /^\s*(?:```|~~~)/) { $flush->(1); $in_item = 0; $fence = !$fence; next }
    next if $fence;
    if ($raw =~ /^\s*$/) { $in_item = 0; next }
    if ($raw =~ /^#+ (.*)/) { $flush->(0); item($file, $., plain($1)) }
    elsif ($raw =~ /^\s*(?:[-*+]|\d+\.) (.*)/) { $flush->(1); $in_item = 1; item($file, $., plain($1)) }
    elsif ($raw =~ /^\s*\|/) { $flush->(1); item($file, $., plain($_)) for split /(?<!\\)\|/, $raw }
    elsif ($in_item) { item($file, $., plain($raw)) }
    else { push @para, [$., plain($raw)] }
  }
  $flush->(0);
  close $in;
}
exit $status;
EOF_PERL
)

git -c core.quotePath=false ls-files --cached --others --exclude-standard -- \
  '*.md' ':!*.en.md' ':!third_party/' ':!.github/' |
  tr '\n' '\0' | xargs -0 perl -e "$prog" --

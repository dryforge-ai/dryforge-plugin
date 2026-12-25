#!/usr/bin/env perl
# Antigravity loads the first 24,000 bytes of a SKILL.md body and drops the rest without a word. A longer skill is
# written as two files: SKILL.md, and references/skill-continued.md, which SKILL.md says to read first. What this adds
# stands between split marks, so ci/verify.py can take it out and compare the two files with the source.
#
# usage: split-skill.pl <skill directory>
use strict;
use warnings;

my $LOADED = 24000;
my $HEAD   = 23000;    # the head's own share, its notices counted apart

my $dir  = shift or die "usage: split-skill.pl <skill directory>\n";
my $file = "$dir/SKILL.md";
open(my $in, '<:raw', $file) or die "FAILED: cannot read $file\n";
my $text = do { local $/; <$in> };
close($in);

$text =~ /\A(---\n.*?\n---\n)(.*)\z/s or die "FAILED: no frontmatter: $file\n";
my ($front, $body) = ($1, $2);
exit 0 if length($body) <= $LOADED;

# The cut falls before a section, or before a numbered step or a titled paragraph when the last section that fits starts
# much earlier. It never falls inside one.
my ($section, $step) = (0, 0);
while ($body =~ /(?<=\n\n)(?=(## )|\d+\. |\*\*)/g) {
  my $at = pos($body);
  last if $at > $HEAD;
  $section = $at if defined $1;
  $step    = $at;
  pos($body) = $at + 1;
}
my $cut = $HEAD - $section < 3000 ? $section : $step;
die "FAILED: no place to split: $file\n" if $cut < $HEAD / 2;

my ($open, $close) = ("<!-- split -->\n", "<!-- /split -->\n");
my $first = $open
  . "> **This skill is in two files, and this is the first.** Read `references/skill-continued.md` in full now, before\n"
  . "> you do anything else: it holds the rest of these instructions, with the gates the run ends on. Follow the two as\n"
  . "> one.\n\n"
  . $close;
my $last = $open
  . "**The skill does not end here.** It continues in `references/skill-continued.md`.\n"
  . $close;
my $second = $open
  . "This is the second part of `SKILL.md` and carries on where that file stops. Its paths are from the skill's folder.\n\n"
  . $close;

my $head = substr($body, 0, $cut);
my $tail = substr($body, $cut);
$head =~ s/\A(\n*# [^\n]*\n\n)/$1$first/ or die "FAILED: no title: $file\n";
$head .= $last;
die "FAILED: still too long: $file\n" if length($head) > $LOADED;

for my $part ([$file, $front . $head], ["$dir/references/skill-continued.md", $second . $tail]) {
  my ($path, $content) = @$part;
  open(my $out, '>:raw', $path) or die "FAILED: cannot write $path\n";
  print {$out} $content;
  close($out) or die "FAILED: cannot write $path\n";
}

#!/bin/sh
#
# Copyright (c) 2027 Joe Abley
#
# Permission to use, copy, modify, and distribute this software for any
# purpose with or without fee is hereby granted, provided that the above
# copyright notice and this permission notice appear in all copies.
#
# THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
# WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
# MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
# ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
# WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
# ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
# OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
#
# Where any part of this software is not protected by copyright, the
# author claims no rights in it, and anyone may use, copy, modify and
# distribute it for any purpose without restriction. The disclaimer
# above applies to it too.
#
# Make the site in a scratch directory and check what comes out. TAP.

set -u

cd "$(dirname "$0")/.." || exit 1
dir=$(mktemp -d) || exit 1
trap 'rm -rf "$dir"' EXIT
n=0
failed=0

# check WHAT COMMAND...: one test, which passes if COMMAND does.
check()
{
  what=$1
  shift
  n=$((n + 1))
  if "$@" >"$dir/log" 2>&1
  then
    echo "ok $n - $what"
  else
    echo "not ok $n - $what"
    sed 's/^/# /' "$dir/log"
    failed=1
  fi
}

lacks()
{
  ! grep -E "$1" "$2"
}

has()
{
  grep -F -- "$1" "$2" >/dev/null || { echo "$2 lacks $1"; return 1; }
}

# All of the links that an address list names, in the page and for robots.
links()
{
  for url in https://antiquery.org/ https://rootchanges.org/ \
    https://tldparams.org/ https://whybogus.org/ \
    https://korimako.mcp.strandkip.nl/ https://whekau.mcp.strandkip.nl/ \
    https://tieke.mcp.strandkip.nl/ https://doh.strandkip.nl/
  do
    has "href=\"$url\"" "$site/index.html" || return 1
    has "($url)" "$site/llms.txt" || return 1
  done
}

# Every file of ours that a page or the stylesheet asks for is there.
files()
{
  for file in $(cat "$site/index.html" "$site/404.html" "$site/style.css" |
    tr '"()' '\n\n\n' | grep '^/[a-z]')
  do
    [ -f "$site$file" ] || { echo "no $file"; return 1; }
  done
}

# Each label has a note, and each note a rule that shows it.
notes()
{
  for key in library museum observatory laboratory gardens porter
  do
    has "id=\"b-$key\"" "$site/index.html" || return 1
    has "id=\"c-$key\"" "$site/index.html" || return 1
    has "#b-$key:hover~#c-$key" "$site/style.css" || return 1
  done
}

# The icon for browsers that take no SVG: a directory of three pictures.
icon()
{
  [ "$(od -An -tx1 -N6 "$site/favicon.ico" | tr -d ' \n')" = 000001000300 ]
}

# The picture for a link to the site is named in full, and is there.
preview()
{
  has 'property="og:image" content="https://bailiwickcollege.org/preview.jpg"' \
    "$site/index.html" &&
    [ "$(od -An -tx1 -N3 "$site/preview.jpg" | tr -d ' \n')" = ffd8ff ]
}

# The page's style is in the page, and the policy has its hash.
policy()
{
  python3 - "$site" <<'END'
import base64, hashlib, re, sys

page = open(sys.argv[1] + "/index.html", encoding="utf-8").read()
headers = open(sys.argv[1] + "/_headers", encoding="utf-8").read()
(style,) = re.findall(r"<style>(.*?)</style>", page, re.S)
digest = base64.b64encode(hashlib.sha256(style.encode()).digest()).decode()
assert f"'sha256-{digest}'" in headers, "the policy has another hash"
END
}

# The drawings are well-formed XML, and no id is used twice.
wellformed()
{
  python3 - "$1" <<'END'
import re, sys
from xml.etree import ElementTree

page = open(sys.argv[1] + "/index.html", encoding="utf-8").read()
body = page[page.index("<main") : page.index("</main>") + 7]
ids = [e.get("id") for e in ElementTree.fromstring(body).iter() if e.get("id")]
assert len(ids) == len(set(ids)), "an id is used twice"
for name in re.findall(r"url\(#([^)]+)\)", body):
    assert name in ids, "no " + name
ElementTree.parse(sys.argv[1] + "/favicon.svg")
END
}

# Ampersands in a label and a note do not spoil the drawing.
ampersand()
{
  mkdir "$dir/copy" &&
    cp -R art fonts static tools style.css "$dir/copy" &&
    sed -e 's/DNS in the wild/Bits \& bobs/' -e 's/"Laboratory"/"Lab \& Co"/' \
      tools/draw >"$dir/copy/tools/draw" &&
    "$dir/copy/tools/draw" "$dir/amp" &&
    has 'Bits &amp; bobs' "$dir/amp/index.html" &&
    has 'LAB &amp; CO' "$dir/amp/index.html" &&
    wellformed "$dir/amp"
}

site=$dir/site
check 'the site is made' tools/draw "$site"
check 'it comes out the same again' tools/draw "$dir/again"
check 'and is the same' diff -r "$site" "$dir/again"
check 'every site is linked, for people and for robots' links
check 'every label has its note' notes
check 'every file asked for is there' files
check 'the drawings are well-formed' wellformed "$site"
check 'an ampersand in a label or a note is escaped' ampersand
check 'no page has a script' lacks '<script| on[a-z]+=' "$site/index.html"
check 'nothing that the policy would block' \
  lacks '[[:space:]]style=|javascript:|data:' "$site/index.html"
check 'the pages ask nobody else for anything' \
  lacks '(src|url\()[="]*https?:' "$site/index.html"
check 'the policy allows the style in the page' policy
check 'no note for a finger' has '@media (hover: hover) and (pointer: fine) {' \
  "$site/index.html"
check 'the icon is an icon' icon
check 'a link to the site has a picture' preview
check 'the headers are there' has Content-Security-Policy "$site/_headers"
check 'the gate says Porter' has '>PORTER<' "$site/index.html"

echo "1..$n"
exit "$failed"

# bailiwick: context for agents

Read the [Strandkip conventions](https://github.com/strandkip/conventions)
first. This file covers what is specific to Bailiwick College.

## What it is for

One page that ties together the maintainer's sites about the DNS: a
drawing of a college, in which each building links to a site. The design,
and what the maintainer asked for, is in
[docs/decisions/0001-design.md](docs/decisions/0001-design.md). Read it
before changing how anything looks.

## Layout

- `tools/draw`: makes the whole site in `public/`, which is not kept in
  git. At the top are `SITES`, `LABELS` and `NOTES`, which hold every
  word and link; then the camera, the materials, each building, the
  scene in the order it is painted, and the pages.
- `style.css`: the stylesheet. `static/`: copied as they are, except that
  `tools/draw` fills in `@STYLE@` in `_headers`.
- `tools/icons.cjs`: makes the icons and `static/preview.jpg`, the picture
  that goes with a link in a message, from what is in `public/`. Run it by
  hand when the drawing or `badge()` in `tools/draw` changes: nothing
  notices if you forget.
- `art/`: gulls, copied unchanged from strandkip/private's masters by way
  of miromiro, tieke, rootchanges and www. Change them there first.
- `fonts/`: EB Garamond, from `@fontsource/eb-garamond` 6.0.3.
- `tests/run-tests.sh`: makes the site and checks it.

## Rules learnt so far

- The words in `NOTES` are the maintainer's own. Change them only when he
  says so.
- One drawing serves every screen. The college is inside the SVG's
  `viewBox`; the fen goes on past it on both sides, and shows when the
  window is wide. Do not make a second layout for phones.
- Painting is in order, back to front, and nothing sorts it. A building
  that turns out to be behind another is being drawn too early.
- Everything random starts from a seed. A new call to `random` in the
  middle of the scene moves everything random after it: put new things
  where they disturb least, and look at the whole drawing afterwards.
- Look at the page before saying that it is right, at 390 by 664, 390 by
  844, 820 by 1180 and 1440 by 900, and hover over each label. The tests
  know whether links and ids match, not whether a label covers a tree.
- The page carries its stylesheet, since without one it is far too big and
  shows every note, as a Safari once did. `tools/draw` puts the
  stylesheet's hash in the Content-Security-Policy.
- No scripts, and no `style` attributes: the Content-Security-Policy
  refuses both. Nothing is fetched from anyone else.
- Notes need a pointer that can hover. On a phone, a tap goes to the
  site, and a note would show only as the page left.
- Python, although scripts here are usually POSIX sh, because the drawing
  is geometry. Standard library only. Format it with black, `-l 78`.

## Build and test

    make && make test

Cloud sessions can look at it with Playwright: serve `public/` with the
policy from `_headers`, or it will not show what the policy breaks.

## Review

`.github/workflows/review.yml` has Lumo review each pull request once,
when it is opened or marked ready, as strandkip/conventions decision
0011 describes. Check each finding against the code and answer it by
number before changing anything; add the label `review` to ask again.
Once every finding is answered, add the label `answered`: Lumo then
checks the answers against the code, once, and labels the pull
request `consensus` or `no-consensus` (decision 0012).

#!/usr/bin/env python3
"""The product site's simulator, docs/simulator.html, from the design's (#100, #108, #143).

    simulator-page.py SOURCE HEAD       the page on stdout

SOURCE is design/simulator/rockits.html, HEAD design/simulator/preview-head.html. Two changes, nothing
else, so that make check-simulator stays a byte comparison and the two cannot drift:

  - the first line's <!doctype html><html> becomes <!doctype html><html data-preview>, the players'
    preview (#108);
  - HEAD, the page's link preview (description, Open Graph and Twitter tags, #143), goes in before the
    first </head>, which the design's file, also the claude.ai artifact, does without.

Fails (exit 1, a message on stderr) if SOURCE's first line no longer starts <!doctype html><html> or
has no </head>.
"""
import sys

DOCTYPE, PREVIEW, HEAD_END = "<!doctype html><html>", "<!doctype html><html data-preview>", "</head>"


def page(source, head):
    first, newline, rest = source.partition("\n")
    if not first.startswith(DOCTYPE):
        raise ValueError(f"the first line no longer starts {DOCTYPE}: the preview cannot be set")
    if HEAD_END not in first:
        raise ValueError(f"the first line has no {HEAD_END}: the link preview has nowhere to go")
    first = PREVIEW + first[len(DOCTYPE):]
    at = first.index(HEAD_END)
    return first[:at] + "\n" + head.strip("\n") + "\n" + first[at:] + newline + rest


def main(argv):
    if len(argv) != 3:
        sys.exit(__doc__)
    with open(argv[1], encoding="utf-8", newline="") as f:
        source = f.read()
    with open(argv[2], encoding="utf-8", newline="") as f:
        head = f.read()
    try:
        out = page(source, head)
    except ValueError as e:
        print(f"{argv[1]}: {e}", file=sys.stderr)
        return 1
    try:   # bytes, so that the page is the same whatever the locale's encoding
        sys.stdout.buffer.write(out.encode("utf-8"))
        sys.stdout.flush()
    except BrokenPipeError:   # cmp -s stops reading at the first difference: its exit says so
        sys.stdout = None
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))

#!/usr/bin/env python3
"""Check, or write, the table of supported watches in docs/devices.md (#45).

    python3 tools/device-table.py            (make check-device-table: exits 1 if the table is not current,
                                              or the manifest is not the products the rule selects)
    python3 tools/device-table.py --write    (make device-table: rewrite it)
    python3 tools/device-table.py --list     (the products the rule selects, for the three manifests)

One row per product in manifest.xml, from its device definition: the watch's name, the screen, the
display, the lowest Connect IQ version its part numbers ship, the memory a device app may use, and the
instructions one call may run before the watch stops the app (watchdogCount). The three manifests list
the same products (make check-manifests), so the one table serves every edition. Generated, as the
launcher icon table below it is, so it cannot drift from the manifest: a product added there without
running this fails make check-device-table, in CI too.

The rule for the list (design/DESIGN.md, 3.3) is a watch-app mode, a round screen, an AMOLED or
ARGB2222 display, Connect IQ 5.2.0 or newer, and the buttons the game is played with: the five (the
definition's keys UP, DOWN, START and BACK, LIGHT being the firmware's), or a touch screen with the two
buttons START and BACK, any other key of the definition a hold of one of them (#44). DENIED names the
products that pass it and are left out on purpose, with the reason. The check fails on a product the
manifest lists that the rule does not select, DENIED or not, and on one the rule selects that the
manifest does not list: the list is the rule's, so a definition that changes, or a product the SDK
manager adds, shows here. Only the definitions present are judged, so a product whose definition is
missing is reported by the table, not by the rule.

Needs nothing but Python 3 and the device definitions the SDK manager downloads (tools/ci-devices.py
finds them: macOS's, then Linux's, or CIQ_DEVICES).
"""
import importlib.util
import json
import os
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
_spec = importlib.util.spec_from_file_location('ci_devices', REPO / 'tools' / 'ci-devices.py')
ci = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(ci)

DOC = REPO / 'docs' / 'devices.md'
# Products that pass the rule and are left out anyway, with the reason (docs/devices.md, Left out).
DENIED = {
    'instinctcrossoveramoled': 'physical hands over the screen',
}
# The label for each screen a listed product may have, by its definition's pixelFormat, or, where it
# names none (the AMOLED ones, in SDK 9.3.0's definitions), by displayType and bitsPerPixel. Any other
# stops the table: the game has a palette for these two only.
DISPLAYS = {'ARGB2222': 'MIP, 64 colours', ('amoled', 16): 'AMOLED'}

# The keys of a five-button watch, by the definition's key ids (simulator.json keys[].id), and of a
# two-button touch one, its only keys pressed rather than held (a hold of BACK is the menu on some).
FIVE = {'enter', 'up', 'down', 'esc'}
TWO = {'enter', 'esc'}

BEGIN = '<!-- BEGIN generated device table -- tools/device-table.py; regenerate with: make device-table -->'
END = '<!-- END generated device table -->'


def simulator(root, product):
    """The product's simulator.json, or None with none."""
    f = os.path.join(root, product, 'simulator.json')
    if not os.path.exists(f):
        return None
    with open(f) as fh:
        return json.load(fh)


def buttons(s):
    """'five' or 'two' by the rule's buttons, from a simulator.json; None for any other."""
    keys = s.get('keys', [])
    ids = {k['id'] for k in keys}
    pressed = {k['id'] for k in keys if not k.get('isHold')}
    if FIVE <= ids:
        return 'five'
    if s.get('display', {}).get('isTouch') and pressed == TWO:
        return 'two'
    return None


def why_not(root, product):
    """Why the rule does not select a defined product, or None if it does."""
    c = ci.definition(root, product)
    s = simulator(root, product)
    if c is None or s is None:
        return 'no device definition'
    if not any(a['type'] == 'watchApp' for a in c.get('appTypes', [])):
        return 'no watch-app mode'
    if s.get('display', {}).get('shape') != 'round':
        return 'not round'
    if (c.get('pixelFormat') or (c.get('displayType'), c.get('bitsPerPixel'))) not in DISPLAYS:
        return 'a screen the game has no palette for'
    if ci.version(root, product) < (5, 2, 0):
        return 'Connect IQ below 5.2.0'
    if buttons(s) is None:
        return 'neither the five buttons nor a touch screen with START and BACK alone'
    return None


def selected(root):
    """Every defined product the rule selects, but the DENIED."""
    return sorted(p for p in os.listdir(root)
                  if p not in DENIED and os.path.isdir(os.path.join(root, p)) and why_not(root, p) is None)


def row(root, product):
    """The product's table row, from its compiler.json and simulator.json."""
    c = ci.definition(root, product)
    s = simulator(root, product)
    name = re.sub(r'\s*[®™]', '', c.get('displayName', product))
    r = c['resolution']
    screen = c.get('pixelFormat') or (c.get('displayType'), c.get('bitsPerPixel'))
    display = DISPLAYS.get(screen)
    if display is None:
        sys.exit(f'{product}: a {screen} screen, which the game has no palette for (DISPLAYS in tools/device-table.py)')
    memory = next(a['memoryLimit'] for a in c['appTypes'] if a['type'] == 'watchApp')
    version = '.'.join(map(str, ci.version(root, product)))
    keys = {'five': 'five', 'two': 'two, touch'}[buttons(s)]
    return (f"| `{product}` | {name} | {r['width']} × {r['height']} | {display} | {keys} | {version} "
            f"| {memory // 1024} KB | {s.get('watchdogCount', 0):,} |")


def table(root, ids):
    """The table, markers included, as lines; exits naming any undefined product."""
    denied = [f'{p} ({DENIED[p]})' for p in ids if p in DENIED]
    if denied:
        sys.exit('the manifest lists products left out on purpose (DENIED in tools/device-table.py):\n  '
                 + '\n  '.join(denied))
    missing = [p for p in ids if ci.definition(root, p) is None]
    if missing:
        sys.exit(f'the manifest names products with no device definition under\n  {root}\n  {", ".join(missing)}')
    outside = [f'{p} ({why_not(root, p)})' for p in ids if why_not(root, p) is not None]
    if outside:
        sys.exit('the manifest lists products the rule does not select (design/DESIGN.md, 3.3):\n  '
                 + '\n  '.join(outside))
    return ([BEGIN, '', '| Product | Watch | Screen | Display | Buttons | Connect IQ | Memory | Watchdog |',
             '|:--|:--|--:|:--|:--|--:|--:|--:|']
            + [row(root, p) for p in sorted(ids)] + ['', END])


def replaced(text, lines):
    """text with its table replaced by lines; exits if the markers are missing or out of order."""
    old = text.splitlines()
    if BEGIN not in old or END not in old[old.index(BEGIN):]:
        sys.exit(f'{DOC.relative_to(REPO)} needs the lines\n  {BEGIN}\n  {END}\nwhere the table goes')
    b = old.index(BEGIN)
    e = old.index(END, b)
    return '\n'.join(old[:b] + lines + old[e + 1:]) + '\n'


def main(argv):
    root = ci.devices_dir()
    if '--list' in argv[1:]:
        print('\n'.join(selected(root)))
        return 0
    write = '--write' in argv[1:]
    ids = ci.products(REPO / 'manifest.xml')
    text = DOC.read_text(encoding='utf-8')
    want = replaced(text, table(root, ids))
    unlisted = [p for p in selected(root) if p not in ids]
    if unlisted:
        print('the rule selects products the manifest does not list (design/DESIGN.md, 3.3); add them to the\n'
              'three manifests, or to DENIED with the reason:\n  ' + '\n  '.join(unlisted), file=sys.stderr)
        return 1
    if want == text:
        print('docs/devices.md: the device table is current.')
        return 0
    if write:
        DOC.write_text(want, encoding='utf-8')
        print('docs/devices.md: the device table written.')
        return 0
    print('docs/devices.md: the device table is not current. Regenerate it with: make device-table', file=sys.stderr)
    return 1


if __name__ == '__main__':
    sys.exit(main(sys.argv))

# Devices

The game draws lines on black, in shares of the screen's radius, so any round screen gets the same
picture. It needs five buttons, LIGHT, UP, DOWN, START and BACK, or a touch screen with the two
buttons START and BACK, where the screen turns the ship
([Controls](controls.md#watches-with-two-buttons)).

## Supported

Every round watch with the five buttons, or a touch screen with START and BACK alone, a screen the
game has a palette for, and Connect IQ 5.2.0 or newer, but the Instinct Crossover (below): 59
products, 40 with an AMOLED screen and 19 with a 64-colour MIP one (the device definitions of SDK
9.3.0, 2026-12-12 and 2026-12-14). 51 have the five buttons; 8 have two (the *Buttons* column):
the Approach S72, the Venu 3, 3S and 4, and the vívoactive 5 and 6, played by touch in both
editions. Those 8 are built and checked in the simulator only: no such watch has been played on, and
what their firmware does with a held BACK is unproved (`design/DESIGN.md`, 6.7).
`tools/device-table.py` selects the list by this rule from the device definitions, and fails when
the manifest is not it. Each has the accelerometer that Premium's tilt steering and shake read;
on a watch without one, those rows of the Settings menu are not offered (`Edition.hasAccelerometer`).

`minApiLevel` is 5.2.0, the API the game needs: it turns the touch screen off during play with
`WatchUi.configureTouchEvents`, which is API 5.2.0, and the compiler refuses that call for an older
product even behind a `has` check.

The memory is what the watch gives a device app; the development build, the largest of the three,
peaks at about 80 KB with the worst-case scene in the simulator. The watchdog is how many
instructions one call may run before the watch stops the app: the game's heaviest frame (32 rocks,
four shots, every Premium assist and rock physics on; the ship is invulnerable in that scene, so its
own collision with the rocks, 32 tests against rock physics' 32 × 32, is left out) needs 30 to 40 % of the 240,000 most products
allow, and 60 to 70 % of the 120,000 of the Forerunner 255 and 255S, within the 75 % the playbook
allows. `make gate` runs that frame on the weakest product listed, in CI on every push. How fast the
game runs on each watch is measured on the watch, not here (#11).

<!-- BEGIN generated device table -- tools/device-table.py; regenerate with: make device-table -->

| Product | Watch | Screen | Display | Buttons | Connect IQ | Memory | Watchdog |
|:--|:--|--:|:--|:--|--:|--:|--:|
| `approachs7243mm` | Approach S72 43mm | 416 × 416 | AMOLED | two, touch | 6.0.3 | 768 KB | 240,000 |
| `approachs7247mm` | Approach S72 47mm | 454 × 454 | AMOLED | two, touch | 6.0.3 | 768 KB | 240,000 |
| `d2mach1` | D2 Mach 1 | 416 × 416 | AMOLED | five | 5.2.0 | 768 KB | 240,000 |
| `d2mach2` | D2 Mach 2 | 454 × 454 | AMOLED | five | 6.0.3 | 768 KB | 240,000 |
| `d2mach2pro` | D2 Mach 2 Pro | 454 × 454 | AMOLED | five | 6.0.3 | 768 KB | 240,000 |
| `enduro3` | Enduro 3 | 280 × 280 | MIP, 64 colours | five | 6.0.3 | 768 KB | 240,000 |
| `enduro4` | Enduro 4 | 280 × 280 | MIP, 64 colours | five | 6.0.3 | 768 KB | 240,000 |
| `epix2` | epix (Gen 2) / quatix 7 Sapphire | 416 × 416 | AMOLED | five | 5.2.0 | 768 KB | 240,000 |
| `epix2pro42mm` | epix Pro (Gen 2) 42mm | 390 × 390 | AMOLED | five | 5.2.0 | 768 KB | 240,000 |
| `epix2pro47mm` | epix Pro (Gen 2) 47mm / quatix 7 Pro | 416 × 416 | AMOLED | five | 5.2.0 | 768 KB | 240,000 |
| `epix2pro51mm` | epix Pro (Gen 2) 51mm / D2 Mach 1 Pro / tactix 7 – AMOLED Edition | 454 × 454 | AMOLED | five | 5.2.0 | 768 KB | 240,000 |
| `fenix7` | fēnix 7 / quatix 7 | 260 × 260 | MIP, 64 colours | five | 5.2.0 | 768 KB | 240,000 |
| `fenix7pro` | fēnix 7 Pro | 260 × 260 | MIP, 64 colours | five | 5.2.0 | 768 KB | 240,000 |
| `fenix7pronowifi` | fēnix 7 Pro - Solar Edition (no Wi-Fi) | 260 × 260 | MIP, 64 colours | five | 5.2.0 | 768 KB | 240,000 |
| `fenix7s` | fēnix 7S | 240 × 240 | MIP, 64 colours | five | 5.2.0 | 768 KB | 240,000 |
| `fenix7spro` | fēnix 7S Pro | 240 × 240 | MIP, 64 colours | five | 5.2.0 | 768 KB | 240,000 |
| `fenix7x` | fēnix 7X / tactix 7 / quatix 7X Solar / Enduro 2 | 280 × 280 | MIP, 64 colours | five | 5.2.0 | 768 KB | 240,000 |
| `fenix7xpro` | fēnix 7X Pro | 280 × 280 | MIP, 64 colours | five | 5.2.0 | 768 KB | 240,000 |
| `fenix7xpronowifi` | fēnix 7X Pro - Solar Edition (no Wi-Fi) | 280 × 280 | MIP, 64 colours | five | 5.2.0 | 768 KB | 240,000 |
| `fenix843mm` | fēnix 8 43mm | 416 × 416 | AMOLED | five | 6.0.3 | 768 KB | 240,000 |
| `fenix847mm` | fēnix 8 47mm / 51mm / tactix 8 47mm / 51mm / quatix 8 47mm / 51mm | 454 × 454 | AMOLED | five | 6.0.3 | 768 KB | 240,000 |
| `fenix8pro47mm` | fēnix 8 Pro 47mm / 51mm / MicroLED / quatix 8 Pro 47mm / 51mm | 454 × 454 | AMOLED | five | 6.0.3 | 768 KB | 240,000 |
| `fenix8solar47mm` | fēnix 8 Solar 47mm | 260 × 260 | MIP, 64 colours | five | 6.0.3 | 768 KB | 240,000 |
| `fenix8solar51mm` | fēnix 8 Solar 51mm / tactix 8 Solar 51mm | 280 × 280 | MIP, 64 colours | five | 6.0.3 | 768 KB | 240,000 |
| `fenix943mm` | fēnix 9 43mm | 416 × 416 | AMOLED | five | 6.0.3 | 768 KB | 240,000 |
| `fenix947mm` | fēnix 9 47mm / 51mm | 454 × 454 | AMOLED | five | 6.0.3 | 768 KB | 240,000 |
| `fenix9pro43mm` | fēnix 9 Pro 43mm | 416 × 416 | AMOLED | five | 6.0.3 | 768 KB | 240,000 |
| `fenix9pro47mm` | fēnix 9 Pro 47mm | 454 × 454 | AMOLED | five | 6.0.3 | 768 KB | 240,000 |
| `fenix9pro51mm` | fēnix 9 Pro 51mm | 466 × 466 | AMOLED | five | 6.0.3 | 768 KB | 240,000 |
| `fenix9prosolar47mm` | fēnix 9 Pro Solar 47mm | 260 × 260 | MIP, 64 colours | five | 6.0.3 | 768 KB | 240,000 |
| `fenix9prosolar51mm` | fēnix 9 Pro Solar 51mm | 280 × 280 | MIP, 64 colours | five | 6.0.3 | 768 KB | 240,000 |
| `fenixe` | fēnix E | 416 × 416 | AMOLED | five | 6.0.3 | 768 KB | 240,000 |
| `fr165` | Forerunner 165 | 390 × 390 | AMOLED | five | 5.2.0 | 768 KB | 240,000 |
| `fr165m` | Forerunner 165 Music | 390 × 390 | AMOLED | five | 5.2.0 | 768 KB | 240,000 |
| `fr170` | Forerunner 170 | 390 × 390 | AMOLED | five | 6.0.3 | 768 KB | 240,000 |
| `fr170m` | Forerunner 170 Music | 390 × 390 | AMOLED | five | 6.0.3 | 768 KB | 240,000 |
| `fr255` | Forerunner 255 | 260 × 260 | MIP, 64 colours | five | 5.2.0 | 512 KB | 120,000 |
| `fr255m` | Forerunner 255 Music | 260 × 260 | MIP, 64 colours | five | 5.2.0 | 768 KB | 240,000 |
| `fr255s` | Forerunner 255s | 218 × 218 | MIP, 64 colours | five | 5.2.0 | 512 KB | 120,000 |
| `fr255sm` | Forerunner 255s Music | 218 × 218 | MIP, 64 colours | five | 5.2.0 | 768 KB | 240,000 |
| `fr265` | Forerunner 265 | 416 × 416 | AMOLED | five | 5.2.0 | 768 KB | 240,000 |
| `fr265s` | Forerunner 265s | 360 × 360 | AMOLED | five | 5.2.0 | 768 KB | 240,000 |
| `fr57042mm` | Forerunner 570 42mm | 390 × 390 | AMOLED | five | 6.0.3 | 768 KB | 240,000 |
| `fr57047mm` | Forerunner 570 47mm | 454 × 454 | AMOLED | five | 6.0.3 | 768 KB | 240,000 |
| `fr70` | Forerunner 70 | 390 × 390 | AMOLED | five | 6.0.3 | 768 KB | 240,000 |
| `fr955` | Forerunner 955 / Solar | 260 × 260 | MIP, 64 colours | five | 5.2.0 | 768 KB | 240,000 |
| `fr965` | Forerunner 965 | 454 × 454 | AMOLED | five | 5.2.0 | 768 KB | 240,000 |
| `fr970` | Forerunner 970 | 454 × 454 | AMOLED | five | 6.0.3 | 768 KB | 240,000 |
| `instinct3amoled45mm` | Instinct 3 AMOLED 45mm | 390 × 390 | AMOLED | five | 6.0.2 | 768 KB | 240,000 |
| `instinct3amoled50mm` | Instinct 3 AMOLED 50mm | 416 × 416 | AMOLED | five | 6.0.2 | 768 KB | 240,000 |
| `marq2` | MARQ (Gen 2) Athlete / Adventurer / Captain / Golfer / Carbon Edition / Commander - Carbon Edition | 390 × 390 | AMOLED | five | 5.2.0 | 768 KB | 240,000 |
| `marq2aviator` | MARQ (Gen 2) Aviator | 390 × 390 | AMOLED | five | 5.2.0 | 768 KB | 240,000 |
| `marq3` | MARQ (Gen 3) Athlete / Adventurer / Aviator / Commander / Golfer / Diver | 454 × 454 | AMOLED | five | 6.0.3 | 768 KB | 240,000 |
| `venu3` | Venu 3 | 454 × 454 | AMOLED | two, touch | 5.2.0 | 768 KB | 240,000 |
| `venu3s` | Venu 3S | 390 × 390 | AMOLED | two, touch | 5.2.0 | 768 KB | 240,000 |
| `venu441mm` | Venu 4 41mm | 390 × 390 | AMOLED | two, touch | 6.0.3 | 768 KB | 240,000 |
| `venu445mm` | Venu 4 45mm / D2 Air X15 | 454 × 454 | AMOLED | two, touch | 6.0.3 | 768 KB | 240,000 |
| `vivoactive5` | vívoactive 5 | 390 × 390 | AMOLED | two, touch | 5.2.0 | 768 KB | 240,000 |
| `vivoactive6` | vívoactive 6 | 390 × 390 | AMOLED | two, touch | 6.0.3 | 768 KB | 240,000 |

<!-- END generated device table -->

## Left out

From the same definitions, the products with a watch-app mode that are not listed, and why:

| Products | How many | Why |
|:--|--:|:--|
| Round, five buttons, AMOLED: `instinctcrossoveramoled`, the Instinct Crossover AMOLED | 1 | Physical hands over the screen, which would hide the ship and the rocks under them (`DENIED` in `tools/device-table.py`) |
| Round, five buttons, AMOLED, Connect IQ 5.1.0: `descentg2`, `descentmk343mm`, `descentmk351mm` | 3 | Below the API the game needs. They could come in with the touch switch compiled out for them |
| Round, five buttons, 64-colour MIP, Connect IQ 2.4 to 3.4: the fēnix 5, 6 and Chronos, Forerunner 245 to 945, MARQ (Gen 1), D2 Charlie and Delta, Descent Mk1 and Mk2, Enduro | 36 | Below the API the game needs, a generation older in processor and unmeasured, nine with 128 KB for an app, and not in CI's tester image, so no build could be checked |
| Round, five buttons, 16-colour MIP: the fēnix 3, D2 Bravo, Forerunner 55 | 5 | A palette of their own, and 64 or 128 KB for an app |
| Round, two or three buttons and a touchscreen, AMOLED, Connect IQ 5.0.0 or 5.1.0: `approachs50`, `d2airx10`, `venu2`, `venu2plus`, `venu2s` (two buttons), `approachs7042mm`, `approachs7047mm` (three) | 7 | Below the API the game needs. Their firmware may have moved past 5.2.0 since; the definitions say only 5.0.0 or 5.1.0 (#44) |
| Round, one to three buttons and a touchscreen, Connect IQ 2.4 to 3.3: the Venu and Venu Mercedes-Benz, the vívoactive 3 and 4, the Approach S60 and S62, the D2 Air, the Marvel and Star Wars Legacy watches | 15 | Below the API the game needs, a generation older in processor, six of them MIP, two with 128 KB for an app; every one with one or three buttons is here |
| Not round: the MIP Instincts, the Venu Sq and X1, the older Forerunners, the Edge and handheld units | 50 | A layout of their own |

## The MIP palette

A 64-colour MIP screen draws each colour channel at one of four levels and cannot dim a line, so it
has its own palette in `resources-mip/`. `make mip` writes which products get it into
`monkey.jungle`, from their device definitions.

## Launcher icons

Each product is mapped to the icon its device asks for.

| Product             |    Icon |
| :------------------ | ------: |
| venu3               | 70 x 70 |
| venu3s              | 70 x 70 |
| approachs7247mm     | 65 x 65 |
| d2mach2             | 65 x 65 |
| d2mach2pro          | 65 x 65 |
| fenix847mm          | 65 x 65 |
| fenix8pro47mm       | 65 x 65 |
| fenix947mm          | 65 x 65 |
| fenix9pro47mm       | 65 x 65 |
| fenix9pro51mm       | 65 x 65 |
| fr57047mm           | 65 x 65 |
| fr965               | 65 x 65 |
| fr970               | 65 x 65 |
| marq3               | 65 x 65 |
| venu445mm           | 65 x 65 |
| approachs7243mm     | 60 x 60 |
| d2mach1             | 60 x 60 |
| epix2               | 60 x 60 |
| epix2pro42mm        | 60 x 60 |
| epix2pro47mm        | 60 x 60 |
| epix2pro51mm        | 60 x 60 |
| fenix843mm          | 60 x 60 |
| fenix943mm          | 60 x 60 |
| fenix9pro43mm       | 60 x 60 |
| fenixe              | 60 x 60 |
| fr265               | 60 x 60 |
| fr265s              | 60 x 60 |
| instinct3amoled45mm | 60 x 60 |
| instinct3amoled50mm | 60 x 60 |
| marq2               | 60 x 60 |
| marq2aviator        | 60 x 60 |
| vivoactive5         | 56 x 56 |
| fr165               | 54 x 54 |
| fr165m              | 54 x 54 |
| fr170               | 54 x 54 |
| fr170m              | 54 x 54 |
| fr57042mm           | 54 x 54 |
| fr70                | 54 x 54 |
| venu441mm           | 54 x 54 |
| vivoactive6         | 54 x 54 |
| enduro3             | 40 x 40 |
| enduro4             | 40 x 40 |
| fenix7              | 40 x 40 |
| fenix7pro           | 40 x 40 |
| fenix7pronowifi     | 40 x 40 |
| fenix7s             | 40 x 40 |
| fenix7spro          | 40 x 40 |
| fenix7x             | 40 x 40 |
| fenix7xpro          | 40 x 40 |
| fenix7xpronowifi    | 40 x 40 |
| fenix8solar47mm     | 40 x 40 |
| fenix8solar51mm     | 40 x 40 |
| fenix9prosolar47mm  | 40 x 40 |
| fenix9prosolar51mm  | 40 x 40 |
| fr255               | 40 x 40 |
| fr255m              | 40 x 40 |
| fr255s              | 40 x 40 |
| fr255sm             | 40 x 40 |
| fr955               | 40 x 40 |

Premium's are the same with the family's gold star in the top right corner, in
`premium/resources-icon-<size>/`, mapped in `premium.jungle`. `make icons` draws both editions'
with `tools/launcher_icon.py`, and the store covers; `make check-icons` checks them.

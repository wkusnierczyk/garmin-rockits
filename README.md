# Rockits

[![build](https://github.com/wkusnierczyk/garmin-rockits/actions/workflows/build.yml/badge.svg)](https://github.com/wkusnierczyk/garmin-rockits/actions/workflows/build.yml)

A rock-shooting arcade game for round Garmin watches, a rocket among rocks: a Connect IQ device app,
vector lines on black, played on the watch's buttons, and in Premium by tilt or by touch too.

See it on [the game's site](https://wkusnierczyk.github.io/garmin-rockits/). It is coming to the
Connect IQ store in two editions, the free Lite and the paid Premium (see [Editions](#editions) and
[Installation](#installation)); the links to both listings follow here once they are published. What
changes between releases is in [`CHANGELOG.md`](CHANGELOG.md).
<!-- STORE: once published, link both listings, as Heartrate Time's README does: "get it from the
Connect IQ store in two editions: the free [Lite](https://apps.garmin.com/apps/LITE-APP-ID) and the
paid [Premium](https://apps.garmin.com/apps/PREMIUM-APP-ID)". -->

![Rockits on four watches: a game in play, the rocket in the middle among rocks, the score at the top and the spare rockets at the bottom; the title screen; wave 4 being announced; and the game-over screen with the best score](store/lite/graphics/RockitsHero-small.png)

> **Note**  
> Rockits is part of a [collection of unconventional Garmin watch faces and apps](https://github.com/wkusnierczyk/garmin-apps), its first app, where it is tracked as [`wkusnierczyk/garmin-apps#66`](https://github.com/wkusnierczyk/garmin-apps/issues/66). It has been developed for fun, as a proof of concept, and as a learning experience.
> It is shared _as is_ as an open source project, with no commitment to long term maintenance and further feature development.
>
> Please use [issues](https://github.com/wkusnierczyk/garmin-rockits/issues) to provide bug reports, feature requests or any other comments.
>
> All feedback is wholeheartedly welcome.

## Contents

* [The game](#the-game)
* [Editions](#editions)
* [Features](#features)
* [Controls](#controls)
* [Settings](#settings)
* [Devices](#devices)
* [Installation](#installation)
* [Performance](#performance)
* [Build, test, deploy](#build-test-deploy)
* [Licence](#licence)
* [More](#more)

## The game

Your ship sits in the middle of the screen. Rocks drift in from the rim and split when you hit them.
Whatever leaves the screen comes back on the opposite side, your bullets included. The first wave
brings one large rock, and each wave after it one more, up to eight, and faster ones until the fifth.
The game times its own frames: on a watch that cannot move more rocks in real time, the waves stop
growing where it still can.

You have three lives, and touching a rock costs one, unless Premium's shield is up. Small rocks are
worth the most: 20 points for a large one, 50 for a medium one, 100 for a small one. Every rule and
number of the game, for players: [How the game works](https://wkusnierczyk.github.io/garmin-rockits/game.html).

## Editions

Rockits comes in two editions, built from one source tree as two store apps:

* **Rockits**, Lite, is free: the game.
* **Rockits Premium** is paid. It adds *Auto mode* with four assists, a shield that goes up by
  itself among them, rocks that bounce off each other, steering by tilt and tap or by touch, shaking
  the watch for a new layout of the wave, *Fire* (continuous fire, a press to start and one to
  stop), and a setting for each of these and more. It is a separate app: it installs alongside Lite
  and keeps a best score of its own.

| | Lite | Premium |
|:--|:--|:--|
| Controls | buttons, layout A | buttons, with layouts A, B, C and D, each a preset whose buttons you can change; tilt and tap; touch |
| Shield | none: a touch kills | *Auto-shield*, an assist: goes up by itself when a rock is about to hit, for 1 or 2 s, then recharges; or permanent |
| Assists | none | *Auto mode*, and under it auto-shoot, auto-rotate, auto-thrust and auto-shield |
| Rock against rock | they pass through each other | pass through, bounce or split |
| Waves | more rocks and faster, wave by wave | more and faster, or more rocks at one speed; or no rocks at all |
| Shake the watch | no | restarts the wave with a new layout of rocks, at the score it began with |
| The rocket | 32 headings, arcade drag | 16, 32 or 64 headings; arcade, light or no drag; thrust can be turned off |
| Bullets | a range of 1.5 screen radii; a shot a press, a hold keeps firing | ½, 1, 1.5 or 2 radii; your own bullets can hit you, if you choose; single or continuous fire |
| Settings | Premium's, shown in the watch's menu and locked | on the watch and in the Connect IQ app on the phone |
| Best score | kept on the watch, with a reset | the same |

Lite keeps Premium's whole settings menu, with the settings it does not offer locked
([Settings](#settings)). The decisions behind the editions are in
[`design/DESIGN.md`](design/DESIGN.md), [2](design/DESIGN.md#2-tiers) and
[17](design/DESIGN.md#17-build-variants-repositories-and-gating).

## Features

<img src="store/lite/graphics/Rockits2.png" align="right" width="200" alt="Rockits in wave 4: the score 2860 at the top, the rocket in the middle among rocks, WAVE 4 under it and a spare rocket at the bottom">
<img src="store/premium/graphics/RockitsPremium1.png" align="right" width="200" alt="Rockits Premium in play: the score 1580 at the top, the rocket in the middle with its shield up, rocks near it and two spare rockets at the bottom">

* **The rocket** starts in the middle of the screen, nose up. It turns in steps, fires from its nose,
  at most four shots in flight, and moves by kicks: each press of thrust gives it a push forward, with
  a short flame, and it glides to a stop.
* **The rocks** drift in from the rim, each with an outline of its own. A large one splits in two
  medium ones, a medium one in two small ones, and a small one is gone.
* **The round screen wraps**: whatever leaves it at the rim comes back at the point opposite, the
  rocks, the rocket and your own bullets.
* **Waves** grow by one large rock a wave, from one to eight, and get faster until the fifth; on a
  watch that cannot keep up, they stop growing where it still keeps the game at real time.
* **The best score** is kept on the watch and shown when a game is over, with a reset in the
  settings.
* **Felt, not heard**: the game has no sound. A kick and a lost life are felt through the watch's
  vibration instead.
* **Lines on black**: white lines and a cyan title on an AMOLED screen, and a palette of its own on a
  64-colour MIP screen.
* **Auto mode** (Premium): four assists, each a setting of its own. Auto-shield raises the shield
  when a rock is about to hit, auto-shoot fires when a shot would hit, auto-rotate turns towards the
  rock that would reach the rocket first, and auto-thrust kicks out of a rock's way.
* **Rock against rock** (Premium): rocks can bounce off each other or split, as well as pass through.
* **Shake the watch** (Premium) to restart the wave with a new layout of rocks, at the score it began
  with; lives lost in it stay lost.
* **Your data**: the game keeps your best score on the watch, and Premium also its settings. It has
  no internet access, no phone app of its own and no analytics. Premium asks for the watch's sensors
  to read the accelerometer, for tilt steering and the shake, and stores none of what it reads; Lite
  asks for no permission.

## Controls

The buttons, in each layout:

| Button | Layout A (Lite, and Premium's default) | Layout B (Premium) | Layout C (Premium) | Layout D (Premium) |
|:--|:--|:--|:--|:--|
| UP | turns anticlockwise; hold for the menu | thrust: a tap kicks the ship forward; hold for the menu | the same as in B | turns clockwise, a step a press; hold for the menu |
| START | turns clockwise, a step a press | turns clockwise, a step a press | fires; hold to keep firing | the same as in C |
| DOWN | fires; hold to keep firing | turns anticlockwise; hold to keep turning | the same as in B | the same as in B |
| BACK | thrust: kicks the ship forward | fires; hold to keep firing | turns clockwise; hold to keep turning | the same as in A |

Lite plays layout A. Premium has three control modes, on the watch under *Settings*, *Control mode*:

* **Buttons**, the default: the layouts above. Each is a preset whose buttons can each be changed to
  *Turn left*, *Turn right*, *Thrust* or *Fire*, and reset; each action is always on exactly one
  button, so giving a button an action swaps it with the button that had it.
* **Tilt and tap**: tilt the watch to turn, tip it away from you to thrust and towards you to brake
  (or, with *Nose up*, to fire), and tap the screen to fire. One button levels, START unless you
  choose another, and one fires, DOWN unless you choose another.
* **Touch**: drag a finger sideways to turn the ship, like turning a dial; swipe up to kick and down
  to brake; tap to fire. The buttons keep the layout. Not offered on a watch without a touch screen.

The watch's own hot keys come before the game. If holding DOWN or START, or pressing two buttons
together, does something else on your watch (Do Not Disturb, the controls menu, the lock, the touch
screen), turn that hot key off while you play, or, in Premium, set *Fire* to *Continuous*, which needs no hold. The
touch screen is off during a game, except in tilt and tap and Touch mode.

Hold UP for the menu, in a game (*Resume*, *Restart*, *Settings*, *About*, *Quit*) and on the title
and game-over screens (*Settings*, *About*, *Quit*). Every rule, the long presses, the *Fire* setting,
the hot keys and the two other modes in full: [Controls](docs/controls.md).

## Settings

Every setting can be changed on the watch: hold UP for the menu, then *Settings*. In Premium,
installed from the store, they are also in the Connect IQ app on the phone. The table lists them in
the watch's order, with the values the watch shows. The controls' rows are in a submenu under
*Control mode*, the one for the mode chosen: *Buttons* (in buttons and Touch mode) holds *Button
layout* and *Customise layout A* (named for the current layout), with a row for each button and
*Reset to defaults*; *Tilt and tap* holds *Nose up*, *Level button* and *Fire button*.

| Setting | Values | Default | Lite plays |
|:--|:--|:--|:--|
| Control mode | Buttons, Tilt and tap, Touch | Buttons | Buttons |
| Buttons ▸ Button layout | A, B, C, D | A | A |
| Buttons ▸ Customise layout A ▸ UP, START, DOWN, BACK | Turn left, Turn right, Thrust, Fire; *Reset to defaults* | the layout's, in [Controls](#controls) | layout A's |
| Tilt and tap ▸ Nose up | Brake, Fire | Brake | no tilt |
| Tilt and tap ▸ Level button | UP, START, DOWN, BACK | START | no tilt |
| Tilt and tap ▸ Fire button | UP, START, DOWN, BACK | DOWN | no tilt |
| Thrust | Off, Kick on tap | Kick on tap | Kick on tap |
| Kick fires | On short release, On press | On short release | On short release |
| Heading steps | 16, 32, 64 | 32 | 32 |
| Shake restarts wave | Off, On | On | Off |
| Fire | Single, Continuous | Single | Single |
| Shot range | 0.5 × radius, 1 × radius, 1.5 × radius, 2 × radius | 1.5 × radius | 1.5 × radius |
| Own bullets hit ship | Off, On | Off | Off |
| Auto mode | Off, On | On | On, every assist off |
| Auto-shoot | Off, On | Off | Off |
| Auto-rotate | Off, On | Off | Off |
| Auto-thrust | Off, On | Off | Off |
| Auto-shield | Off, 1 s, 2 s, Permanent | 2 s | Off |
| Shield recharge | 2 s, 4 s, 8 s | 4 s | no shield |
| Shield bounce | Rigid ship, By mass | By mass | no shield |
| Rocks | On, Off | On | On |
| Rock against rock | Pass through, Bounce, Split | Bounce | Pass through |
| Later waves | More rocks, More and faster | More and faster | More and faster |
| Drag | None, Light, Arcade | Arcade | Arcade |
| Reset best score | asks *Reset the best score?* | | works, as in Premium |

* **Lite** has the same menu: every setting is a locked row whose value reads Premium's default
  followed by `· Premium` (`32 · Premium`; *Auto-shield* reads `Off · Premium`, as Lite plays), and
  selecting it does nothing. *Reset best score* works in both. Lite has no settings on the phone.
* **Rows that cannot act are hidden** on the watch, and come back in their place when they can: the
  four assists while *Auto mode* is off, *Shield recharge* and *Shield bounce* while there is no
  shield (*Shield recharge* with a permanent one too), *Thrust* and *Kick fires* in tilt and tap
  mode. *Control mode* offers tilt and tap only on a watch with an accelerometer, and Touch only on
  one with a touch screen, and is not shown on a watch with neither. *Shake restarts wave* is not
  shown on a watch without an accelerometer.
* **The phone's list** is flat: it has every setting, each layout's buttons (*Layout A: UP*) with a
  *reset* each, and the tilt and tap buttons (*Tilt: level button*). How a change there and one on
  the watch differ: [Controls](docs/controls.md#changing-a-layout).
* **Reset best score**, the menu's last row, is an action, not a setting: it shows the best score as
  it stands (*Best 340*) and, once confirmed, starts the best over. From the title or game-over
  screen the best goes to 0; during a game, the game you paused to do it keeps its score, which
  becomes the best, and raises it as you play on.
* **About** is in the menu a long UP opens, not in *Settings*: the version, the build and a contact.

## Devices

Rockits is built for **51 products**, listed in [`manifest.xml`](manifest.xml): every round Garmin
watch with the five buttons (LIGHT, UP, DOWN, START and BACK) and Connect IQ 5.2 or newer, 32 with an
AMOLED screen and 19 with a 64-colour MIP one, among them the fēnix 7, 8 and 9, the epix (Gen 2), the
Forerunner 255, 265, 955, 965 and 970, and the MARQ (Gen 2 and 3). The Instinct Crossover AMOLED is
left out, since its physical hands would hide the rocket and the rocks. The game draws in shares of
the screen's radius, so any round screen gets the same picture.

The game was designed and tried on an epix Pro (Gen 2) 47 mm; the other watches are built and checked
in CI, not yet seen on the wrist. The full list, with each watch's screen, memory and limits, what is
left out and why, the MIP palette and the launcher icons: [Devices](docs/devices.md).

## Installation

Once published, install Rockits from the Connect IQ store, for example through the Connect IQ app on
the phone. Rockits Premium is a separate app in the store; it installs alongside Lite and takes
nothing over from it, its best score included. The store publishes a version only after its review,
which takes some days.
<!-- STORE: once published, drop "Once published," and link both listings here too, as Heartrate
Time's README does: "Install Rockits from the [Connect IQ store](https://apps.garmin.com/apps/LITE-APP-ID) ... Rockits Premium is a
[separate app](https://apps.garmin.com/apps/PREMIUM-APP-ID) in the store". -->

To try a build from a checkout, or the development build, **sideload** it, with the watch connected
by USB: `make sideload` ([Development](docs/development.md#build-and-run)) builds for the watch it
finds and copies the app over, through libmtp (`brew install libmtp` on macOS). It also creates the
development build's log on the watch. A sideloaded app has its settings on the watch only.

The development build is the game with a switch between Lite and Premium (*Edition*, in its pause
menu) and instruments over the game: [The instruments](docs/development.md#the-instruments).

## Performance

The game asks for 20 frames a second, and runs at about 17.5 in play on an epix Pro (Gen 2) 47 mm, the
only watch measured so far; it keeps its speed at any rate down to 10 a second, a slower frame only
moving things less smoothly. The development build used 95 of the 763 KB the watch gives it, and
roughly 6 % of the battery an hour of play. How it was measured, the worst case with 32 rocks, and
what is still unknown: [Performance](docs/performance.md).

## Build, test, deploy

To build the game you need macOS or Linux, the
[Garmin Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) with the device definitions, a
developer key (in `../garmin-keys/developer_key`, or named with `DEV_KEY=`), `make` and Python 3, and
[Git LFS](https://git-lfs.com) before cloning, since images are stored with it.

```sh
make build      # the development build for the epix Pro (Gen 2) 47 mm
make build EDITION=lite   # ... or a store edition, lite or premium
make run        # build, start the simulator and load the game into it
make test       # the unit tests, in the simulator
make sideload   # build for the watch connected by USB and copy it over
make check      # the consistency checks, which need no SDK
make help       # every target and variable
```

One source tree builds three apps: Lite, Premium, and the **development build**, the default for
`make`, which adds a switch between Lite and Premium and instruments, and is never in a store build.
What the builds need, the tests and checks, the store images, the releases and how the code is laid
out are in [Development](docs/development.md); how the game works inside, with the code's most
interesting parts, in [How it works](docs/how-it-works.md). The design, which governs the game, is
[`design/DESIGN.md`](design/DESIGN.md), and its behavioural reference the
[browser simulator](design/simulator/rockits.html) (open it in a browser).

## Licence

[MIT](LICENSE). The game draws with the watch's own fonts and ships none.

## More

* [How the game works](https://wkusnierczyk.github.io/garmin-rockits/game.html): for players, the rocket, the rocks, the waves, the shield and the assists, with the game's numbers.
* [The game's site](https://wkusnierczyk.github.io/garmin-rockits/): the product page, with a gallery.
* [Controls](docs/controls.md): the layouts, the long presses, *Fire*, the hot keys, tilt and tap, and touch, in full.
* [Devices](docs/devices.md): the watches it runs on, and the ones it could.
* [Performance](docs/performance.md): how fast it runs on a watch, and its memory and battery, measured.
* [Development](docs/development.md): building, testing, the checks, the releases and the instruments.
* [How it works](docs/how-it-works.md): how the game works inside, with the code's most interesting parts.
* [Design](design/DESIGN.md): the design, which governs the game.
* [Changelog](CHANGELOG.md): what changes between releases.
* [Issues](https://github.com/wkusnierczyk/garmin-rockits/issues): bug reports, feature requests and any other comments.

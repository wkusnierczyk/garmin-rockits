# Changelog

A `v*` tag is a code release of the repository. Each edition's version is its own manifest's, and
every release carries both editions' bundles, so an edition that did not change keeps its version. A
version reaches its players when its bundle is uploaded to the Connect IQ store. Release headings
read `## X.Y.Z -- YYYY-MM-DD`, which the release tooling parses.

## 0.3.1 -- 2026-12-29

Both editions at 0.3.1: *Control mode* steps through every mode, and in Premium a watch with its
touch screen turned off keeps Touch.

- *Control mode* on the watch steps through every control mode the watch can play, Touch left out
  on the six watches without a touch screen (the Forerunner 255 family and the Instinct 3 AMOLED). A
  mode this edition cannot play shows for three seconds and goes back to the mode in use; it is
  never chosen. In Lite these are *Tilt and tap · Premium* and *Touch · Premium* (on a two-button
  watch Touch is Lite's own).
- With the watch's touch turned off, in its settings or with a hot key (LIGHT and BACK together on
  many watches), Premium no longer hides Touch.
  - On the watch, Tilt and tap reads *Tilt and press*: tilt steers and a button fires.
  - Touch reads *Touch (disabled)* and shows for three seconds. A Touch chosen before, or in the
    phone's settings, plays with the buttons alone. On a two-button watch that means START fires
    and BACK kicks, with nothing to turn the ship; Buttons is no longer offered there.
  - The title and game-over screens say what touch being off takes away.
  - Switching touch off or on while Rockits is open shows within about a second, between games and
    in the settings. A switch made during a game shows once that game ends.
- The product site's simulator page shows a picture, a title and a description when shared, and its
  simulator can turn the watch's touch screen off.
- The design, the docs and the development build follow: the touch reading on its *Input* page, and
  watch checks for the new menu and for touch switched while the app runs. The README opens with
  the source, store and release badges.

## 0.3.0 -- 2026-12-14

Both editions at 0.3.0: frames with many rocks run faster, and the round touch watches with two
buttons join.

- Faster frames with many rocks, in Lite and Premium. Rock pairs and shots skip rocks too far apart
  to touch before the exact test, and the rock outlines take less work to draw. On the epix Pro (Gen
  2) 47 mm, measured in Premium at its defaults, play runs at about 19.6 frames a second (51 ms a
  frame, from 57), and 32 rocks with Premium's rock collisions at about 5.7 (from 3.5 or fewer). The
  game plays and draws exactly as before.
- Eight round touch watches with two buttons join, 59 watches in all: the Venu 3, 3S and 4 (41 and
  45 mm), the vívoactive 5 and 6, and the Approach S72 (43 and 47 mm). On them, Lite plays by touch:
  drag sideways to turn, swipe up to kick, swipe down to brake, and tap or press START to fire. BACK
  kicks, and holding BACK opens the menu. Premium offers Touch, played as in Lite, and Tilt and tap,
  where START fires and BACK levels; holding BACK opens the menu in both. Five-button watches play
  as before. These watches were checked in the simulator; none was at hand.
- The development build times the whole frame, and `docs/performance.md` has the new figures.
- The simulator has a two-button watch.
- The design and the docs follow: the frames measured on the watch, the two-button watches' controls
  with what no such watch has yet shown, and the buttons the epix Pro's firmware reports (159: one
  button more than its device definition lists).

## 0.2.2 -- 2026-12-14

A release of the repository: the design and the simulator catch up with the code. Neither edition
gets a new version: nothing changes on the watch, and both stay at 0.2.0.

- The design, and the page on how the code works, say what the game does: how long each kind of
  fire waits (a press or a tap 0.08 s after any shot; held fire, continuous fire and the nose
  0.22 s; auto-shoot 0.08 s after any shot and 0.22 s after its own), that in Premium's *Split*
  only rocks closing on each other split (a touching pair already moving apart does not), and that
  the no-drag setting is called *None*.
- The simulator names the no-drag setting *None*, as the watch does.

## 0.2.1 -- 2026-12-14

A release of the site. Neither edition gets a new version: no app is uploaded, and both stay at
0.2.0 on the watch.

- The product page's *On the wrist* video in the new look, with all four clips and their sound: at
  a tram stop (Lite, buttons), on a park bench (Premium, tilt and tap), between sets in the gym
  (Premium, touch) and on a sunbed in the shade facing the sea (Premium, auto mode).
- A favicon, the Rockits icon, on every page of the site.
- The product page: the two editions right under the video, the edition cards' buttons aligned,
  the store buttons the same size (*Rockits Lite*, *free on Connect IQ*; *Rockits Premium*, *paid
  on Connect IQ*) with the other links in a row below, and the feature table's names on one line.

## 0.2.0 -- 2026-12-14

Both editions at 0.2.0: the game's new look and the new launcher icon reach the watch.

- The new look, in Lite, Premium and the simulator: the ship filled white, on MIP screens too,
  where it was cyan; its flame a red dot behind it, red whoever kicks, the autopilot too; the
  shield, while up, a solid amber disc with the ship cut out in black, dimming as it flickers in its
  last moments; its recharge a thick amber arc; the title, wave and game-over banners amber; the
  spare ships filled.
- The launcher icon from 0.1.1 on the watch: the ship alone with a red dot, Premium with the gold
  star.
- The store's pictures in the new look: five screenshots an edition (Lite adds the pause menu,
  Premium the settings at Control mode Touch) and heroes of five watches, made with the family's
  hero generator; the product page's gallery, with the fifth picture, its Auto mode clip and its
  header dials in the new look.

## 0.1.1 -- 2026-12-14

A release of the repository and the site. Neither edition gets a new version: no app is uploaded to
the store, and both stay at 0.1.0 on the watch.

- A new launcher icon and store covers: the ship alone, filled white, with a red dot for its flame,
  and in Premium the gold star. The covers are swapped on the store listings by hand; the icon
  reaches watches with the next upload.
- The site's simulator is a preview for players: the watch's own settings only, Auto mode first and
  outlined with every assist on, nothing kept between visits. The design's simulator, with every
  option, stays in the repository.
- The product page: one gallery that opens with a clip of Auto mode playing, and the link to the
  simulator named Simulator.
- Premium's first screenshot shows the shield bouncing a rock off, and so do Premium's picture in
  the README and the product page's header; it is swapped on the Premium listing by hand.
- The README and the product page link both editions' store listings.

## 0.1.0 -- 2026-12-13

The first release, in two editions: Rockits (Lite, free) and Rockits Premium (paid).

- The game: a ship that sits in the middle of the round screen, turns in steps, fires and moves by
  kicks; rocks that drift in from the rim, split when shot and come back on the far side; waves from
  one large rock to eight, faster until the fifth; three ships, a score and a best score kept on the
  watch, with *Reset best score* in Settings.
- Waves stop growing where the watch cannot keep up: the game times its own frames, and a wave
  slowed by more than 2 % holds the next one to its size, by more than 5 % to one rock fewer.
- A long UP opens the menu on every screen: Resume, Restart, Settings, About and Quit in a game;
  Settings, About and Quit on the title and game-over screens.
- Lite plays on the buttons in layout A (UP and START turn, DOWN fires, BACK kicks) and shows
  Premium's settings in its menu, locked.
- Premium: three control modes. Buttons, with layouts A to D, each a preset whose buttons you can
  set to turn left, turn right, thrust or fire, picked from a list on the watch, and reset. Tilt and
  tap: steer by tilting, thrust by tipping the watch away from you, brake or fire by tipping it
  towards you, fire by a tap, with a level button and a fire button. Touch, on a watch with a touch
  screen: drag sideways to turn, swipe up to kick and down to brake, tap to fire; the buttons keep
  their layout.
- Premium: *Auto mode* with four assists, Auto-shield (on as it comes), auto-shoot, auto-rotate and
  auto-thrust; the shield's duration, recharge and bounce.
- Premium: rocks that pass through each other, bounce or break each other up; single or continuous
  fire; shaking the watch to lay a wave out again; headings, shot range, drag, later waves' rocks
  and more, each a setting on the watch and in the Connect IQ app.
- 51 products, every round watch with five buttons and Connect IQ 5.2 or newer: 32 AMOLED and 19
  with a 64-colour MIP screen (`docs/devices.md`).
- The game's site (https://wkusnierczyk.github.io/garmin-rockits/), with a simulator to play in the
  browser, a video of the game on the wrist and a page on how the game works for players; the
  controls, the settings and the performance, measured on an epix Pro (Gen 2) 47 mm, in `docs/`.
- A development build with both editions, a switch between them, and instruments, built from the
  repository and sideloaded; not among this release's bundles.

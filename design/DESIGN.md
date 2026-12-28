# Rockits. Design

Status: Ready to build  
Version: 1.61 (a change to the watch's touch shows in the open settings menu within about a second (owner, 2026-12-29, after the watch check of `0d08584` on the `epix2pro47mm`: LIGHT + BACK with the menu open left *Control mode* reading *Touch*): while a settings menu shows, a repeating 1 s timer (`SettingsMenu.startPolling`, `poll`, `MenuPollTimer`, started in `SettingsMenuView.onShow`, stopped in `onHide` by the menu that started it, `onHide` forgetting the open menu only if it is that one, none on a product without a touch screen nor in Lite, whose names never depend on touch) reads touch (`Touch.refresh`), and if `Touch.disabled` changed refreshes the open menu's names and tilt and tap's title and draws it again; a mode shown for 3 s is left to its own revert, which then names the row by the new reading; a timer of its own beside `ModeShowTimer`, the game's frame timer being stopped under any menu, so at most two are started, within the watch's default of three; on the owner's `epix2pro47mm`, SDK 9.3.1 (`ad5b3b8`, 2026-12-29), with the settings open and hands off, LIGHT + BACK turns the names both ways within about a second, the tilt and tap page's title too, with no *Too Many Timers* moving between the pages, so the watch redraws on the poll's `requestUpdate` *(proved)*; the simulator's *Touch screen* knob no longer cuts a shown mode short, which keeps its name until its revert; and, measured, the app's own `configureTouchEvents({:enabled => true})` does not turn on a touch screen the player turned off: touch turned off by LIGHT + BACK at game over and START pressed at once, within the settle, so that the Buttons game switched touch off in play and back on at its game over, and after quitting the watch's touch was still off (owner's `epix2pro47mm`, RockitsDev `0d08584`, SDK 9.3.1, 2026-12-29, *(proved)*, #154), which answers §6.6's open question; §6.6, §16.3, §18.2, #154; 1.60: a change to the watch's touch shows while the app runs (owner, 2026-12-28): `Touch.refresh` takes both readings again while the game has touch as the player left it, `Touch.on == Touch.start`, not for `Touch.settle` = 1 s after the game's own switch, a change made then taken at the next read after it, nor after the watch threw, as the settings menu shows (tilt and tap's submenu retitled while the mode is tilt and tap), at each step of *Control mode*, as a game starts from the title or game-over screen and as the game's view shows, and about once a second on the title and game-over screens, never at a frame in play; on the owner's `epix2pro47mm` (SDK 9.3.1, `af71db5`) `isTouchScreen` follows the LIGHT + BACK hot key live, reads false in a Buttons game where the game turned touch off, and true again once the game turns it back on outside play *(proved)*, so a reading is the player's only then; a reading taken asks for no switch, and the game still never turns touch on against the player; the simulator's *Touch screen* knob, which applied at once already, is said to; §6.6, §6.7, §16.3, §18.2, #152; 1.59: *Control mode* steps on the watch through every mode the watch can play, in every edition (owner, 2026-12-28): the ones the edition or the watch's touch keeps from playing as they are marked, in Lite every mode but its own (*Tilt and tap · Premium*, *Touch · Premium*), in Premium with touch off Touch alone (*Touch (disabled)*), Tilt and press an ordinary choice; a step onto a marked mode shows it for `SHOW_MS` = 3 s, then the row reads the mode it has again, a select meanwhile stepping on from it and leaving the menu reverting at once; a marked mode is never stored, and Lite stores nothing; a Touch stored before or set on the phone with touch off still plays as 1.58 says; Lite's own mode unmarked, and Lite never says disabled; Lite's `Edition.hasTouchScreen` the build-time fact, as Premium's; a feature in a frozen Lite by the owner's call; the simulator's radios step and revert the same; §6.2, §6.6, §16.3, §17.2, §17.6, §18.2, #150; 1.58: a watch whose player turned touch off keeps both modes that use the screen (owner, 2026-12-28): whether a product has a touch screen is a build-time fact from the device definitions, `resources-notouch/` and its `WatchTouch` for the six without one (`make device-table`, `Layouts.touchScreen`), no longer `isTouchScreen`, which is false with touch turned off, so that Touch went missing from *Control mode* and a Touch set on the phone played as buttons on the owner's epix Pro *(proved)*; whether touch is off is read once, before the game switches it, from `getTouchEventsConfiguration` and `isTouchScreen` (`Touch.read`, `Touch.disabled`); then *Tilt and tap* reads *Tilt and press* and *Touch* reads *Touch (disabled)* on the watch, both play as chosen, and the screens between games say what is lost, *Touch is off: buttons only*, *no turning* (two buttons) or *no tap*; the simulator's *Touch screen* knob, *Touch* in the preview, its hints and the two modes' sections named as the watch names them then; §3.1, §4.3, §6.6, §6.7, §16.1, §16.3, §17.2, §18.2, #148; 1.57: the product site's simulator has a link preview: `make simulator-page` puts the description, Open Graph and Twitter tags of `design/simulator/preview-head.html` before its `</head>`, the site's `images/preview.jpg` for the picture, through `tools/simulator-page.py`; the design's file, also the claude.ai artifact, stays without them; §4.3, §18.2, #143; 1.56: the epix Pro's firmware reports its buttons as 159, `BUTTON_INPUT_CLOCK` beside the five of its definition's 143 *(proved)*, §6.7, #139; 1.55: the round touch watches with two buttons, START and BACK, 59 products: the eight at Connect IQ 5.2.0 or newer join, `approachs7243mm`, `approachs7247mm`, `venu3`, `venu3s`, `venu441mm`, `venu445mm`, `vivoactive5`, `vivoactive6`, found at run time by the buttons the watch reports; there Touch plays in every edition, Lite's fixed: a drag turns, a swipe up kicks, a swipe down brakes, a tap or START fires, a short BACK kicks, a held BACK opens the menu, the game timing it where the firmware sends no `onMenu`; Premium offers Touch and Tilt and tap, no Buttons, tilt's buttons fixed, START firing and BACK levelling (owner); touch stays on in play there, and a player who turned it off is told on the title and game-over screens; on those screens a short BACK leaves at its release; the firmware's part unproved, simulator only; the simulator has the watch; after #137's review: the watch's buttons a build-time fact from the definitions, a resource path per product (`make device-table`), not `inputButtons`, which the development build's *Input* page shows; where the game times BACK's hold it buzzes at 600 ms and opens the menu at the release, and a menu a held BACK opened swallows the hold's one `onBack`, so that a firmware's `onBack` at the release cannot close it; the phone's settings there an overlay, no Buttons; tilt and tap's buttons fixed there (owner, 2026-12-14); CI's tests on `vivoactive6` too; §1.2, §2, §3.1, §3.3, §4.3, §6.1, §6.2, §6.5, §6.6, §6.7, §14, §16.1, §16.3, §17.2, §17.4, §18.2, §18.4, §19, A.4, A.9, #44; 1.54: the frames measured again on the owner's `epix2pro47mm` after #86, `3240dc0`, Premium at its defaults, 2026-12-14, *(proved)*: play at about 19.6 fps, the timer's rate, against 17.5, and *Worst case* at about 5.7 against 3.5 or fewer, the update's median 74 ms against 168 and the draw's 73 against 110; *after*, about 28 ms a frame, is likely the system's work after the draw, presenting the frame (an inference, assuming an overdue timer fires at once); the comparisons hedged: `67eaadf` predates the new look, so play has almost no slack under the timer; memory 101 KB; §3.2, §3.3, §8.4, §9.4, §18.3, §18.4, §18.5, §19, #136; 1.53: frames with many rocks cheaper, the game unchanged (#86): the rock pairs and the bullets against the rocks pass over what is far apart on a box before the exact test, and the rock outlines are drawn with their 11 vertices written out, about 43 % fewer instructions in *Worst case*'s update and 30 % fewer in its draw, counted by the simulator's watchdog, the goldens and the drawn pixels the same; the development build times the rest of the frame, *wait*, *own* and *after* on its *Frames* page; §8.2, §8.4, §9.2, §9.4, §18.3, §18.4, §18.5, §19; 1.52: the design says what the code does, the owner keeping the code (2026-12-14): each kind of fire waits its own time since the last shot of any kind, a press and a tap `MIN_SHOT`, held and continuous fire and the nose `AUTOFIRE`, and auto-shoot `MIN_SHOT` since any shot and `AUTOFIRE` since its own, not one 0.22 s gate for all; in split mode only a closing pair splits, a touching pair already moving apart only pushed apart; drag's no-drag setting is *None*, as on the watch, in the simulator too, and its deadband the no-drag deadband; §6.4, §7.2, §9.4, §11.1, §13.1, §18.1, A.3, #93; 1.51: the product page's favicon, the launcher icon at 32 and 180 px, and `docs/images/*.png` out of Git LFS so that Pages serves it; §4.3, #128; 1.50: the ship white on MIP screens too, as on AMOLED: filled since 1.48, it stands apart from the outline rocks by its shape, so the MIP palette's cyan, which set it apart from the rocks' snapped white, goes (owner, 2026-12-14); §15.1, #124; 1.49: the store's pictures in the new look: five screenshots an edition, the fifth Lite's pause menu and Premium's settings at *Control mode: Touch*, and the heroes five watches on a picture the family's hero generator draws, `ghg`, its screens the game's raw captures; §15.5, #113; 1.48: the game's new look, in the watch app, every edition, and the simulator: the ship filled in its colour, the spare lives filled in the dim one; the flame a dot on the ship's axis, 1.17 hull radii behind its centre, of radius 0.27 flickering from 0.85 to 1.0 (times 0.75 + 0.45·thrust under tilt), 1.5 px at least, red whoever kicks, the autopilot too, so that the autopilot's flame colour goes (`autoFlame`, `Game.autoKick`); the shield up a disc of `SHIELD_R` in the accent, pulsing, with the ship and its flame cut out of it in black, and in a timed shield's last 0.4 s the disc dimmed in the flicker's off phases (to 0.35, the dim colour on MIP), the ship still black; the recharge an arc in the accent at the ship's pen; the accent amber, #FFB24A on AMOLED and #FFAA00 on MIP, one token for the banners (ROCKITS, WAVE n, GAME OVER), the simulator's menu highlight and the shield (owner, 2026-12-14, the look mock-up's pick); §3.2, §4.3, §10.5, §11.1, §13.3, §15.1, §15.2, §15.5, §19, A.2, #115; 1.47: the launcher icon and the store covers are the owner's G2: the ship's hull filled white, centred, nose up, its flame one dot in the game's red, no rocks; Premium's adds the gold star as before; only the icon fills the ship: the game's ship stays an outline in 0.1.1, and a solid ship in play is #115's, for 0.2.0; §15.2, §15.5, #114; 1.46: the product site's simulator a players' preview of the design's: `make simulator-page` writes `design/simulator/rockits.html` with `<html data-preview>` as `docs/simulator.html`, and `make check-simulator` holds it to that; the preview shows the watch's settings only, *Auto mode* first in a red outline with every assist on at first, layout A alone as *Buttons*, and none of the simulator's knobs, telemetry or log; in both the watch stays in sight while the settings scroll, its bezel labels hidden where they do not fit; the game's defaults unchanged; §4.3, §17.4, §18.2, #108; 1.45: the README terse, with the settings on a page of their own, `docs/settings.md`, the layouts' table in `docs/controls.md`, and the simulator published on the product site as `docs/simulator.html`, a copy `make check-simulator` holds identical, `make simulator-page` writing it; §3.3's memory the measured 95 of 763 KB, §3.3, §4.3, §6.1, §17.4, §18.2, #100; 1.44: rocks go by their own name in the simulator, the code and this document: the Premium properties `rocks` and `rockHits` and the string ids `SettingRocks`, `SettingRockHits` and `RockHits*`, the simulator's `makeRock`, `splitRock`, `capRock`, `rockCollisions`, `G.rocks` and setting keys `rocks` and `rockHits`, its saved settings under a new key, `rockits-settings-v5`, so that none stored under the old names is read, and §8, A.5, §9.3 and §9.4 headed *Rocks and waves*, *Ship vs rock* and *Rock against rock*; the genre example for the store text says rock-shooting (§15.5), and the passages on the trademark keep the original's name; the link to §9.5 from §5 mended; no behaviour changes; throughout, #102; 1.42: `docs/controls.md`, the controls in full for players, which the README's *Controls* summarises: the README in Heartrate Time's shape, §4.3, §6.1, #87; 1.41: `docs/game.html`, how the game works for players, on the product site, and `docs/performance.md` no longer "to come", §4.3, #89; 1.40: the watch's frames measured and published, `docs/performance.md` and the product page's *Performance* note: on the owner's `epix2pro47mm`, SDK 9.3.0, `67eaadf`, play at about 17.5 frames a second, a 57 ms median interval, and the development build's *Worst case*, 32 rocks with Premium's default *Bounce*, the run's settings not recorded, at about 3.5, update 168 ms and draw 110 ms at the median, *(proved)*; the timer's 20 fps is the target, kept apart from what is measured, and the 18 fps criteria go; why the interval runs over the timer's 50 ms is unconfirmed, since part of a frame is untimed; cheaper frames with many rocks are #86's; §1.1, §3.2, §3.3, §8.4, §9.4, §18.3, §18.4, §18.5, §19, §20, #11; 1.39: the 0.1.0 watch run's results recorded *(proved)*, on the owner's `epix2pro47mm` alone (SDK 9.3.0; the fēnix 7X was not run): the buttons' events, `onKey` at the release and `onMenu` about 0.6 s (555 to 622 ms) into a long UP, short UP taps 65 to 200 ms; play at about 17.5 frames a second (a 57 ms median interval against the timer's 50, update 8 ms and draw 16 ms), 80 of 763 KB, about 6 % of the battery an hour; the sign of tilt's pitch, tipping 12 o'clock away thrusting; the menu by long UP and by touch, layout A (called C then), the button-action picker, the thicker flame, one rock in wave 1, Auto-shield, and Touch mode overall with its turn speed, each seen on the watch; still open: the *Worst case* frames (#11), the screen staying lit through a long game, the accelerometer's sample rate and the shake's thresholds, touch in buttons play and Touch mode's single behaviours, the level and fire buttons' picker, two-button chords other than the hot keys, and a second watch (#84); §3.3, §4.2, §6.1, §6.2, §6.5, §6.6, §8.3, §10, §11.2, §12.3, §15.2, §16.3, §18.3, §18.4, §19, A.4, #7, #84; 1.38: the Touch control mode, Premium's third: a drag turns the ship as the finger moves sideways, a screen's width half a turn, in heading steps; after 0.06 R of travel a gesture is a turn or a slide, and a slide's swipe up kicks and swipe down takes a kick's speed off, at the lift; a tap fires; the buttons keep the layout; a swipe to the right, which comes as `onBack` with no BACK press, does nothing in play; the probe's results recorded *(proved)*; §2, §3.1, §6.1, §6.2, §6.6, §13, §16.1, §16.3, §17.2, §18.3, A.4, #75; 1.37: the flame is a thick line along the ship's axis behind the flat back, 0.4 of the hull's radius wide, from A to A + L radii behind the centre, A 0.95 or further on a small screen so that a dark row shows past the back's stroke, a filled bar since the simulator rounds a thick line's ends, L flickering from 0.8 to 1.0, times (0.75 + 0.45·thrust) under tilt, so that it is seen on a small screen, §11.1, §15.2, §15.5, #79; 1.36: a button's action, and the level or fire button's button, is picked on the watch rather than stepped: select opens a picker, a `Menu2` listing every choice with where it is now, and START on one swaps once, so that no choice passed on the way swaps too; every other row still steps; Lite's rows stay locked, §6.2, §16.3, #76; 1.35: the development build's touch probe: a pause-menu row keeps touch on in play whatever the control mode, and the delegate logs every touch event and every meaning the firmware makes of one, with a *Touch* page of counts and of the time from the finger landing to the swipe; the store builds' delegate takes the same callbacks, for an empty probe, and answers each as `BehaviorDelegate`'s own, §4.3, §6.1, §6.6, §17.1, §18.3, #75; 1.34: waves start at one large rock, min(wave, cap), and the watch sets the cap from its own frames: a wave that lost over 2 % of its time to the clamp holds the next to its count, over 5 % one fewer; per game, every edition, §4.2, §8.3, §8.4, §18, A.5, #73; 1.33: *Shield* is *Auto-shield*, the fourth assist under *Auto mode*: Auto mode off means no shield, and its row, with *Shield recharge* and *Shield bounce*, is hidden on the watch; Premium's Auto mode on by default, Auto-shield 2 s and the other three assists off, so that Premium plays as before; *Shield recharge* is hidden on the watch with a permanent shield too, where it does nothing; Lite shows Auto mode on and the four assists off, locked, §2, §10, §13, §16.1, §16.2, §16.3, A.9, #70; 1.32: the level and fire buttons of tilt and tap mode swap, as a layout's buttons do: each offers all four buttons on the watch, and a choice the other has swaps the two; set to the same one on the phone, the one changed there keeps it and the other takes the button it gave up, against a record of the last read, `tiltSeen`, fire keeping it with no record or both changed, §6.2, §16.1, §16.3, #69; 1.31: *About* leaves the Settings menu and is a row of the long UP's menu on every screen, the pause menu included: Resume, Restart, Settings, About, Quit in play, §2, §4.3, §14, §16.3, §16.4, #67; 1.30: a layout always gives each action to exactly one button: on the watch a button's new choice swaps with the button that had it, and a layout the phone set with an action on two buttons is made whole as the game reads the settings, the button the phone changed keeping its action, and stored, §6.2, §16.1, §16.3; 1.29: *Fire*, single or continuous: in Premium a press can switch continuous fire on and the next off, so that firing needs no hold; Lite single, its row locked, §2, §6.1, §6.2, §6.4, §11.1, §16.1, §16.3, A.9; 1.28: the design catches up with the code, #61: trig calls by event in play, §4.1; no allocation per frame, for memory, since Monkey C counts references, §4.1, §18.4, and the simulator's timer option reads *Jitter and long frames*; the source layout as it is, §4.3; the menu's long press about 0.6 s on the epix Pro, §6.1, §6.5, A.4, §19; auto-thrust waits more than 0.35 s, §13.3; the aim solver's near-linear bound 1e-6 in the simulator as on the watch, B.4, A.7; 1.27: Auto mode, and the watch's menu hides the rows that cannot act, Lite showing Auto mode on and the shield off; *Shot range* reads `× radius`, §2, §10, §13, §16.1, §16.3, A.9; 1.26: `docs/how-it-works.md`, the code explained, its snippets held to the code by `make check-snippets`, §4.3, §17.4; 1.25: layout D: UP and DOWN turn, START fires, BACK kicks, a fourth preset, §6.2, §16.1, §16.3; 1.24: every round watch with the five buttons, an AMOLED or 64-colour MIP screen and Connect IQ 5.2.0 or newer, 51 products, §3; 1.23: the originality review gate passed, §15.5; 1.22: a long UP opens the menu on the title and game-over screens too, and a reset of the best score there makes it 0; 1.21: the product page, `docs/index.html`, in the source layout; 1.20: a reset of the best score keeps the game in progress)  
Date: 2026-12-28  
Owner: Wacek  
Platform: Garmin Connect IQ device app, Monkey C  
Process: [garmin-playbook](https://github.com/wkusnierczyk/garmin-playbook), locally `~/dev/garmin/playbook`  
Reference simulator: [`design/simulator/rockits.html`](simulator/rockits.html), published at https://claude.ai/artifact/BQ87RViffBSD9gAHwnt752  

The name is **Rockits**, a rocket among rocks (owner, 2026-12-11; it was "Wrist Asteroids" while it had none). See [Originality](#155-originality) for what the store listing may say.

**What governs what.** This document governs the game: its behaviour, constants, editions and the repository. The garmin-playbook governs how it is built, tested, run in CI, tracked and released; the family rules are in `~/dev/garmin/CLAUDE.md`. Where this document departs from the playbook, it says so and why (§17.7). The playbook's watch-face-only parts (always-on scenes, burn-in, the font scaler, frozen-clock captures, `garmin-<name>-time` naming) do not apply to a device app.

## Contents

1. [Overview](#1-overview)
2. [Tiers](#2-tiers)
3. [Target devices](#3-target-devices)
4. [Architecture](#4-architecture)
5. [World model](#5-world-model)
6. [Input](#6-input)
7. [Ship physics](#7-ship-physics)
8. [Rocks and waves](#8-rocks-and-waves)
9. [Collisions](#9-collisions)
10. [Shield](#10-shield)
11. [Tilt steering](#11-tilt-steering)
12. [Shake to restart](#12-shake-to-restart)
13. [Autopilot](#13-autopilot)
14. [Game states and flow](#14-game-states-and-flow)
15. [Rendering](#15-rendering)
16. [Settings](#16-settings)
17. [Build variants, repositories and gating](#17-build-variants-repositories-and-gating)
18. [Testing and validation](#18-testing-and-validation)
19. [Risks and open questions](#19-risks-and-open-questions)
20. [Milestones](#20-milestones)
21. [Appendix A. Constants](#21-appendix-a-constants)
22. [Appendix B. Algorithms](#22-appendix-b-algorithms)

## 1. Overview

A vector-style rock-shooting game for round Garmin watches. The ship sits at the centre, rotates in fixed heading steps, fires bullets and moves by impulse "kicks". Rocks drift in from the rim, split when shot, and wrap around the round screen antipodally.

The design was developed and tuned in a browser simulator (`design/simulator/rockits.html`, which began as a copy of the published version 8 and has since moved on: the name, the ship and its flame, and the fixes of the first build; the repository's copy is the reference). That simulator models the Connect IQ timer loop, the firmware input events and every mechanic in this document. **The constants in this document are authoritative.** The simulator is the behavioural reference: when this document is silent, match the simulator.

### 1.1 Goals

- A playable, fair game on the wrist, driven by the 50 ms Connect IQ timer: 20 fps is the target, and what a watch reaches is measured, not assumed (§18.3, `docs/performance.md`).
- Controls that work on 5-button watches without a touchscreen. Touch and tilt are additions, not requirements.
- Two store listings from one **public** repository: a free **Lite** build and a paid **Premium** build, separated at compile time, plus a **development build** with a Lite/Premium switch and instruments, never published to the store (§17.1, §17.5).
- Every mechanic stays inside an explicit tunnelling budget, so collisions are reliable at the worst frame time.

### 1.2 Non-goals for v1

- Sound effects. Vibration is the feedback channel.
- Enemy ships, power-up pickups, leaderboards or online features.
- Watch faces, widgets or data fields. This is a device app only.
- Devices with fewer than 5 buttons and no touchscreen. A round touch watch with two buttons, START and BACK, is played by touch (§6.7, #44).

## 2. Tiers

Two separate store listings with separate app IDs. Garmin's monetization has no in-app unlock, so Premium is its own app.

| Area | Lite | Premium |
|---|---|---|
| Controls | Layout A fixed, buttons only; on a round touch watch with two buttons, Touch fixed (§6.7) | Three control modes: buttons, with layouts A, B, C and D, each a preset the player can change; tilt and tap, with a level and a fire button; touch, where a drag turns, swipes up and down kick and brake and a tap fires, the buttons keeping their layout |
| Thrust | Kick on tap, arcade drag | Kick timing, all three drag modes, thrust can be turned off |
| Weapons | Range 1.5 R, single fire (a hold on DOWN autofires) | Range ½, 1, 1.5 or 2 R, optional self-hit, single or continuous fire |
| Waves | More rocks and faster | Same, plus shake to restart the wave |
| Rock against rock | Pass through (as in the arcade original) | Pass through, bounce or split |
| Ship protection | None, contact kills | Auto-shield, an assist under Auto mode, with duration, recharge and bounce settings |
| Assists | None | Auto mode, on by default, and under it auto-shoot, auto-rotate, auto-thrust and auto-shield |
| Settings | None of its own. The on-watch Settings menu lists Premium's settings as inert rows marked `· Premium`, with *Reset best score* live; no phone settings (§16.3) | Phone settings and the same on-watch Settings menu, live |
| About | A row of the menu a long UP opens, on every screen, not in Settings: version, build commit, contact | Same |
| Persisted | High score | High score and settings |
| Heading steps | 32 | 16, 32 or 64 |

Lite's fixed values are listed in [Appendix A](#21-appendix-a-constants), table A.9.

The development build is neither edition: it carries both, a switch between them, and debugging instruments (§17.1).

Monetization facts already established: the merchant account is set up from Switzerland with CHF payouts, and it works (Matrix Time Premium is on sale since November 2026). Garmin keeps 15% of the tax-exclusive price. From the playbook (`reference/store.md`, *Selling Premium*): Premium is priced at its **first** upload and never published free first; only products at API level 3.4 and up are offered for sale. Still open: how VAT is handled (check the first sales report).

## 3. Target devices

### 3.1 Requirements

- Device app support, round display, and the buttons the game is played with: the five (LIGHT, UP, DOWN, START, BACK), or a touch screen with the two buttons START and BACK, any other key of the device definition a hold of one of them (§6.7, #44). `tools/device-table.py` selects the products by this rule from the device definitions, and `make check-device-table` fails when the manifest is not that list (`--list` prints it).
- **One product list for every build.** The three manifests differ only in id, version and permissions, held together by `make check-manifests` (playbook `reference/editions.md`).
- `minApiLevel` is **5.2.0**, the API the code needs: `WatchUi.configureTouchEvents` (§6.6) is API 5.2.0, and the compiler refuses it for an older product even behind a `has` check (SDK 9.3.0, `descentg2`, 2026-12-12 *(proved)*). Every listed product ships 5.2.0 or newer, from its device definition (playbook `reference/devices.md`).
- Tilt and shake need the accelerometer data listener (`Sensor.registerSensorDataListener`, API 3.0.0 and later). On a product without it, those rows of the Settings menu are not offered (`Edition.hasAccelerometer`). Every listed product has one today.
- The Touch control mode needs a touch screen, a build-time fact from the device definitions (`Layouts.touchScreen`, which Premium's `Edition.hasTouchScreen` returns; #148), as the buttons are (§6.7): `make device-table` (`tools/device-table.py`) writes a resource path into `monkey.jungle` for each listed product whose definition has no touch screen (`simulator.json`'s `display.isTouch`), `resources-notouch/`, overriding one string, `WatchTouch`, `touch` in `resources/strings`, with `none`; `make check-device-table` holds the mapping to the definitions. Six listed products have none, the Forerunner 255 family (`fr255`, `fr255m`, `fr255s`, `fr255sm`) and the Instinct 3 AMOLED (`instinct3amoled45mm`, `instinct3amoled50mm`), from their device definitions (SDK 9.3.0, the generated mapping, 2026-12-28): there *Control mode* does not offer Touch, and a Touch set on the phone plays as buttons. Until 1.57 the game read `System.getDeviceSettings().isTouchScreen`, which Garmin documents as true only for a touch screen *enabled in settings*: a player who turned touch off lost Touch from *Control mode*, and a Touch set on the phone played as buttons (the owner's `epix2pro47mm`, Premium 0.3.0 from the store, 2026-12-28, *(proved)*, #148); and Garmin's bug CIQQA-3248 reports some watches (fēnix 8, FR965, fēnix E) keeping it true with touch off. Touch turned off is §6.6's.

### 3.2 Display classes

| Class | Examples | Notes |
|---|---|---|
| AMOLED | Fenix 8, Epix, Venu | Full redraw at the timer's rate is clean. Check backlight and brightness limits per device. |
| MIP | Fenix 7, FR955, Instinct (monochrome) | Slow pixel response leaves visible trails at the timer's rate. Use the high-contrast palette. Instinct needs its own check. |

The timer asks for a frame every 50 ms, 20 fps; that is the target, not a figure. What a watch reaches is measured: about 19.6 fps in play on the owner's `epix2pro47mm` since 0.3.0, the timer's rate with almost no slack, 17.5 before (§18.3).

The reference resolutions are 454 px (AMOLED) and 260 px (MIP). All geometry is in units of the screen radius R, so other sizes scale automatically.

The design is solid high-contrast lines and fills on black with no gradients or alpha, which is the case the playbook says runs on MIP. AMOLED is the primary target; MIP is included where it plays well, decided by looking at it, not by habit (playbook `reference/devices.md`, *Decide the display-type policy*). The MIP palette is a build-time resource path: a generated block in `monkey.jungle` appends `resources-mip` for the ARGB2222 products, as Ferrata Time's `tools/mip-jungle.py` does. A runtime check cannot tell the screens apart.

### 3.3 Device list

Every product whose device definition has a watch-app mode, a round screen, the five buttons or a touch screen with START and BACK alone (§3.1), an AMOLED or ARGB2222 (64-colour MIP) display and Connect IQ 5.2.0 or newer, but the Instinct Crossover AMOLED, whose physical hands cover the screen: **59 products, 40 AMOLED and 19 MIP**, 51 with five buttons (SDK 9.3.0's definitions, 2026-12-12; #45) and 8 with two (2026-12-14, #44): `approachs7243mm`, `approachs7247mm`, `venu3`, `venu3s`, `venu441mm`, `venu445mm`, `vivoactive5` and `vivoactive6`, all AMOLED, 768 KB and 240,000 for the watchdog, with an accelerometer, screens of 390, 416 and 454 px, launcher icons of 54 to 70 px (70 and 56 new, `make icons`). The list, generated from the definitions (`make device-table`), and what is left out and why, are in `docs/devices.md`. Left out: the Instinct Crossover AMOLED (`DENIED` in `tools/device-table.py`, which fails if a manifest lists it), three Descents on Connect IQ 5.1.0 (below the API; they could come in with the touch switch compiled out for them), 36 older MIP watches on Connect IQ 2.4 to 3.4 (below the API, an older and unmeasured processor, nine with 128 KB for an app, none in CI's tester image), the five 16-colour MIP watches (a palette of their own), and 22 of the 30 round touch watches with one to three buttons: seven AMOLED ones at Connect IQ 5.0.0 or 5.1.0 (below the API; five with two buttons, two with three), and 15 older (Connect IQ 2.4 to 3.3, six of them MIP), among them every one with one or three buttons.

- **Memory.** Every listed product gives a device app 512 KB or more; the development build peaks at about 80 KB in the simulator with the worst-case scene (§17.1), and used 101 of the 763 KB the watch gives it in play and in *Worst case* on the owner's `epix2pro47mm`, SDK 9.3.0 (2026-12-14, `3240dc0`, *(proved)*, #136, firmware not recorded; 95 on `67eaadf` the day before, #11; 80 on `b4bf216`, 2026-12-12, firmware 28.08); the release `.prg` files are 42 to 51 KB (Lite), 52 to 61 KB (Premium) and 57 to 66 KB (development), the spread being the launcher icon's size and colour depth.
- **Watchdog** (playbook `reference/devices.md`, *The device gate*). The heaviest call, a frame of the worst-case scene with Auto mode and every Premium assist, self-hit and splitting rock physics on (the ship is invulnerable in that scene, so its own collision with the rocks, 32 tests against rock physics' 32 × 32, is the one part left out), needs 30 to 40 % of the 240,000 instructions most products allow, and 60 to 70 % of the 120,000 of the Forerunner 255 and 255S, within the 75 % budget (dev build in the tester image's simulator, 2026-12-12); at 50 % the watchdog stops it in `RockPhysics.collide`. `make gate` (`tools/device-gate.sh`) runs that frame on the weakest product listed at 75 % of its watchdog, and checks its memory against the same share, in CI on every push.
- **Speed.** Not measurable off the watch. The listed products are the Connect IQ 5 generation the owner's two watches belong to (fēnix 7X Solar, epix Pro (Gen 2) 47 mm); only the epix Pro has been measured, the fēnix 7X not run (#84): about 19.6 fps in play, and about 5.7 with the 32 rocks of *Worst case*, on `3240dc0` with #86 (2026-12-14; 17.5 and 3.5 or fewer before; §18.3, `docs/performance.md`). How fast the slowest listed product runs is unknown, since the simulator runs at the host's speed whatever product it imitates (a feature request to Garmin, #11). Whatever the watch, the waves stop growing where its frames no longer keep the game at real time (§8.4).

The watch the owner wears, `epix2pro47mm`, is the `Makefile`'s default `DEVICE` and the reference for tests and captures.

## 4. Architecture

### 4.1 Principles

- **Update and render are separate.** `update(dt)` changes state; `render(dc)` only reads it. Thrust, drag and every later mechanic change only the update step.
- **Time comes from `System.getTimer()`, not from tick counting.** The 50 ms timer jitters. `dt` is measured, then clamped to `DT_CLAMP` = 0.1 s, which is the worst frame time the tunnelling budget allows.
- **No allocation per frame.** Rocks, bullets and particles live in pools of parallel arrays made when the app starts, with a live count (§5.3). Not for a collector's pauses: Monkey C frees an object by reference counting, as soon as its last reference goes (the SDK's *Objects and Memory* page, `doc/docs/Monkey_C/Objects_and_Memory.html`), and an allocation costs little (the playbook measured 160 small strings a frame at 1.1 % of a watch face's frame, `reference/performance.md`). For memory: the pools, most of what play holds, are made once at their full size, so they cannot grow into an Out Of Memory halfway through a game, which cannot be caught (`reference/performance.md`), and the device gate's worst-case scene (§3.3) measures them full. What play still allocates is small and outside the frame's routine, and not in the gate's figure: the HUD's text when its figure changes, two shake detectors each time play resumes, the vibration profiles once, and the pause and settings menus while they show. What the system hands over, such as tilt's `Sensor.getInfo()` each frame, is outside the rule.
- **Trig by table.** Sine and cosine for heading steps, the rocks' spin and the particles come from tables made in setup (`Trig.SIN` and `Headings`, `source/core/Trig.mc`), and so do the rocks' outlines (`Outline.DX` and `DY`, `source/core/Rocks.mc`, built by `Trig.mc`'s `Sines.table`). In play, `Math.sin` and `Math.cos` are called by event, never by frame: a pair for each fragment of a split (`Game.split`, which also calls `Math.atan2` once for the parent's heading), and two pairs for each rock spawned at a wave's start (`Game.spawnFromRim`). `Math.atan2` also runs in tilt and in the autopilot's aim.
- **Pure core.** Collision maths, wrap, drag and the speed cap (`Physics`), the waves (`Rocks`) and their cap (`Pace`, which is handed the frames' times rather than reading a clock), shake detection (`ShakeDetector`) and the shield's and autopilot's solvers (`Solver`) touch no `Dc` and no Toybox state, so they can be unit-tested and compared against the simulator. The bounces' impulse is worked out where it is applied, on the world's arrays (`Shield`, `RockPhysics`).

### 4.2 Game loop

```
onShow:   timer.start(method(:onTick), 50, true); lastMs = System.getTimer()
onTick:   now = System.getTimer(); ms = now - lastMs; lastMs = now
          game.timed(ms), except on the first tick after onShow (§8.4)
          dt = min(ms / 1000.0, DT_CLAMP); game.update(dt); WatchUi.requestUpdate()
onUpdate: renderer.draw(dc, game)
onHide:   timer.stop(); stop sensor listener
```

Keep the backlight on while playing by calling `Attention.backlight()` from the tick at a low rate (for example once per second). On API 3.2.1 and later it accepts a brightness level. **On a screen with burn-in protection the call throws once the display has been held on for about a minute** (the SDK's `Attention.backlight` page), so it is caught, and from then on the watch's own timeout applies, which every button press restarts. Whether that keeps an AMOLED screen lit through normal play is **still open**: the 0.1.0 watch run did not answer it (§18.3, item 5; #84).

### 4.3 Source layout

The layout of the repository, in the playbook's shape (`reference/editions.md`, `copy-kit.md`). Tools marked *copy* come from the sibling repositories as `copy-kit.md` says; the rest are this project's own.

```
monkey.jungle            shared, names NO manifest: project.typecheck = 3, base.sourcePath = source,
                         generated launcher icon (resources-icon-*), MIP (resources-mip), two-button
                         (resources-two*) and no-touch (resources-notouch) blocks
lite.jungle              project.manifest = manifest.xml; appends exclusions premium, dev
premium.jungle           manifest-premium.xml; + premium/source, premium/resources-base; excludes lite, dev;
                         generated blocks of Premium's launcher icons (premium/resources-icon-*)
dev.jungle               manifest-dev.xml; + premium/source, dev/source, premium/resources-base, dev/resources-base;
                         excludes lite, premium
manifest.xml             Lite: its own pinned application id
manifest-premium.xml     Premium: identical to manifest.xml except id and version
manifest-dev.xml         development build: its own id, never uploaded
Makefile                 EDITION ?= dev; build, sim, run, test, check, export, sideload, golden, gate, help, ...
source/
  App.mc                 AppBase: lifecycle, initial view from Edition, onSettingsChanged
  GameView.mc            View: timer, onUpdate → Render
  GameDelegate.mc        BehaviorDelegate: raw key, tap, drag, swipe and menu events → Input (§6.1)
  Input.mc               bindings, held state, kick timing; Touch mode's gestures (§6.6); the menu button
                         and BACK's hold on a two-button watch (§6.7)
  Layouts.mc             the button layouts' presets and the player's changes to them (§6.2); whether the
                         watch has two buttons, and their actions (§6.7), and a touch screen (§3.1)
  Touch.mc               the touch screen on or off, and the one place that switches it; whether the
                         player turned it off, and the note that says so (§6.6)
  Game.mc                state machine, update(dt), waves, scoring, lives
  World.mc               pools for rocks, bullets, particles
  Config.mc              Lite's fixed values, as the game plays by them (A.9)
  Render.mc              vector drawing, HUD, overlays
  ShipShape.mc           the ship's shape and where its flame is (§15.2)
  Palette.mc             the colours and the line's width (§15.1)
  Feedback.mc            vibration, and the backlight held on (§4.2, §15.4)
  HighScore.mc           the best score, kept on the watch
  PauseMenu.mc           Menu2: Resume, Restart, Settings, About, Quit; on the title and game-over
                         screens Settings, About, Quit (§14)
  SettingRows.mc         the settings' rows: order, names, values, defaults (§16.1)
  SettingsMenu.mc        Menu2 of every setting; rows built per edition (§16.3); Reset best score last;
                         the buttons' rows' pickers (ChoicePickerView)
  About.mc               the About page (§16.4)
  core/                  pure modules, no Toybox state: Physics (wrap, the swept bullet test, drag, the speed cap),
                         Rng, Rocks (sizes, outlines, waves), Pace (the waves' cap, §8.4), Trig (the sine tables,
                         Headings)
  seams/                 the Lite implementations of the seams (§17.2): NoShield, NoAutopilot, ...,
                         and NoProbe, the store editions' (§17.1)
  edition/EditionLite.mc (:lite) the Edition module of the Lite build
  utils/PropertyUtils.mc copy
  tests/                 (:test) tests of core/, the game, the waves' cap, input, touch, menus, EditionTest (:test :lite);
                         Golden.mc, generated by make golden (§18.2)
resources/               shared strings (incl. Premium setting names for Lite's menu), drawables,
                         palette/ (the AMOLED colours), properties/properties.xml with the settingsSchema
                         marker only
resources-mip/           the MIP palette (§15.1)
resources-two/           WatchButtons two: the two-button products whose firmware sends no menu (§6.7);
                         mapped by make device-table
resources-two-menu/      WatchButtons two-menu: those whose held BACK is onMenu (§6.7); make device-table
resources-notouch/       WatchTouch none: the products without a touch screen (§3.1, #148); make device-table
resources-icon-*/        Lite's launcher icons by size, generated (make icons)
premium/
  source/                Shield, Autopilot, Solver (what the shield and the assists foresee, B.2 to B.5),
                         RockPhysics, SelfHit, Motion (tilt, shake), ShakeDetector, PremiumConfig,
                         EditionPremium.mc (:premium)
  source/tests/          (:test) Premium subsystem tests, SolverTest, EditionTest (:test :premium);
                         PremiumGolden.mc, generated by make golden
  resources-base/        AppName, launcher icon, properties/properties.xml, settings/settings.xml
  resources-icon-*/      Premium's launcher icons by size, generated (make icons)
  resources-two/         the phone's settings on the two-button products, over Premium's (§6.7);
                         mapped in premium.jungle and dev.jungle by make device-table
dev/
  source/                EditionDev.mc (:dev, the Lite/Premium switch), the instruments (§17.1, §18.3):
                         Probe, FrameStats, LoggedMotion, TouchTally; tests/
  resources-base/        AppName of the development build, the switch's property
<edition>/resources-stamp/   the About page's build stamp, written by make before every build; gitignored
tools/                   copy: ci-devices.py, check-manifests.py (with pinned ids), check-lite-invariant.sh,
                         check-store.py, check-settings.py, sideload.sh, make-help.py, release-notes.py,
                         test-release-notes.py, make-golden.py, mip-jungle.py, make-graphics.py (adapted);
                         device-table.py (docs/devices.md's list), device-gate.sh (the device gate, §3.3),
                         check-snippets.py and test-check-snippets.py (how-it-works.md's snippets),
                         check-touch.py (§6.6), launcher_icon.py (make icons), manifest_id.py (a manifest's
                         id, for every tool), sim.sh (find or start the simulator), test-sideload.py,
                         simulator-page.py (docs/simulator.html from design/simulator, §18.2)
store/lite/, store/premium/   description.txt, whats-new-<version>.txt, graphics/
docs/                    controls.md (the controls in full, for players), settings.md (every setting),
                         devices.md, development.md, how-it-works.md (the code explained); performance.md
                         (§18.5); index.html and images/, the product page
                         on GitHub Pages, served from main's /docs (WebP and JPEG, the favicons PNG: Pages serves no LFS file);
                         game.html, how the game works, for players, linked from it; simulator.html,
                         design/simulator/rockits.html as a players' preview (§18.2), with the
                         link preview of design/simulator/preview-head.html, which
                         make simulator-page writes and make check holds to it
README.md, LICENSE      the front page; the MIT licence, as in the other Garmin repositories (§19)
.github/                 workflows/: build.yml, release.yml (§17.4, §17.6); ISSUE_TEMPLATE/ copy
.gitattributes           *.png in Git LFS from the first commit, but docs/images/*.png (the favicons, #128)
CHANGELOG.md             headings "## X.Y.Z -- YYYY-MM-DD"
CLAUDE.md                what is specific to this project
design/DESIGN.md         this document
design/simulator/        the browser simulator, the source of golden values (§18.2); preview-head.html,
                         the link preview of the site's copy
```

## 5. World model

### 5.1 Coordinates

- Origin at the screen centre. One unit is the screen radius R. y points down, as on screen.
- A heading of step `h` out of `N` has angle θ = 2π·h/N, measured clockwise from straight up. Its direction vector is (sin θ, −cos θ).
- Render mapping: screen = c + p·s, where c = W/2 and s = W/2 − 1.

### 5.2 Antipodal wrap

The rim is a circle, so rectangular wrap would leave invisible corners. Instead, an object that leaves at angle θ re-enters at θ + π, keeping its velocity. Topologically the play field is a projective plane.

```
lim = 1 + margin
if |p| > lim:  p ← −p · (0.995 · lim / |p|)
```

The 0.995 factor puts the object just inside the limit on the far side, so it cannot flip back on the next frame. Margins: ship `SHIP_R`, rock its own radius `r` (it disappears fully before reappearing), bullet 0.

One consequence: every straight line through the centre is a closed loop of length 2 R. A bullet fired from the centre with 2 R range returns to the centre, which matters for [self-hit](#95-own-bullets-premium-option).

### 5.3 Pools

| Pool | Capacity | Fields |
|---|---|---|
| Rocks | 32 | x, y, vx, vy, size, rot, spin, ghost, shape seed, dead flag |
| Bullets | 4 | x, y, px, py (previous position), vx, vy, life, age, wrapped flag |
| Particles | 48 | x, y, vx, vy, life, max life |

The rock arrays have 48 slots. A frame's fragments sit past the live rocks until the end of the frame, while the rocks they came from still hold their slots.

32 live rocks is a hard bound: a wave has at most 8 large rocks, and each large one can produce at most 4 small ones. Splits conserve that bound in every collision mode.

## 6. Input

### 6.1 Firmware event model

The game listens to raw events rather than BehaviorDelegate's semantic callbacks. On touch watches, a swipe maps to `onBack` and a tap to `onSelect`, so semantic callbacks would let a stray swipe fire or rotate.

| Event | Use |
|---|---|
| `onKeyPressed(key)` | Sets held state, fires the first rotation step or shot, starts kick timing, or switches continuous fire on or off (§6.4) |
| `onKeyReleased(key)` | Clears held state, completes a short-tap kick |
| `onKey(key)` | Returns `true` for every bound key. |
| `onBack()` | Returns `true` during play, which is what stops BACK, and a swipe, from closing the app. On a two-button watch BACK's own on the title and game-over screens, while the button is down, is kept too, and its release leaves the app (§6.7). The system asks `onBack` first, and calls `onKey` for BACK only if it returns `false` (the SDK's `BehaviorDelegate` page); in the simulator it comes while the button is still down. A BACK pressed during play is the game's even if the game ends before `onBack` comes. |
| `onMenu()` | Long-press UP, or on a two-button watch a held BACK (§6.7), after about 0.6 s (555 to 622 ms on the owner's `epix2pro47mm`, SDK 9.3.0, the logs of 2026-12-11 and 2026-12-12 *(proved)*; the UP press itself arrives at once). Opens the menu on every screen (owner, 2026-12-12, #46). In play, the pause menu, undoing what that press did: a kick on press (§6.5), or a turn on UP (§6.2); a shot fired from UP stays fired. On the title and game-over screens, where a short UP does nothing, the menu of §14 without the game's rows, so that *Settings* and *About* are reached without starting a game; it starts none. |
| `onTap(click)` | Premium tilt and tap mode: fire, a single shot. Premium Touch mode: the fire button's press, honouring *Fire* (§6.6). Title and game-over screens: start. `onSelect`, which comes 5 ms before it for every tap, answers `false` and does nothing, so a tap fires once. |
| `onDrag(drag)` | Premium Touch mode: the drag's start, moves and stop turn the ship (§6.6). It answers as `BehaviorDelegate`'s own (`false`), as it did when the probe measured the swipes that follow it. |
| `onSwipe(swipe)` | Premium Touch mode: up kicks, down brakes, at the lift (§6.6). Otherwise as `BehaviorDelegate`'s own. |

The delegate also takes `onFlick`, `onHold`, `onRelease`, `onSelect`, `onNextPage`, `onPreviousPage`, `onNextMode` and `onPreviousMode`, for the development build's touch probe (§18.3): the store builds pass them to an empty probe, and each answers as `BehaviorDelegate`'s own does. The SDK's `BehaviorDelegate` page says the meaning comes first and the raw event only if the meaning returns `false`, and the probe proved it in play (owner's `epix2pro47mm`, SDK 9.3.0, 2026-12-12 *(proved)*, #75):

- **A swipe to the right never reaches `onSwipe`.** It is `onBack`, which the game keeps in play, so the raw event never comes: 10 right swipes gave 10 backs and no swipe. Left and up swipes come to `onSwipe` after `onNextPage`, down after `onPreviousPage`, each answering `false`.
- **Every swipe, and a right swipe's `onBack`, comes at the lift**, 6 to 8 ms after the drag's stop: about 150 ms after the finger lands for a quick swipe (median; 120 to 200 ms), about 1 s for a slow one. A fast swipe also gives `onFlick`.
- **A drag's start comes as the finger lands**, and its moves every 41 to 44 ms while the finger moves, with coordinates, about 24 a second; its stop at the lift.
- **A tap gives `onSelect` and then `onTap` 5 ms later**, with no drag.
- **The BACK key gives `onKeyPressed` BACK before its `onBack`**; a swipe's `onBack` has no press before it, which is how the two are told apart (`Input.back`).
- One hold of two registered as `onHold`.

LIGHT is handled by the firmware and never reaches the app.

**The watch's hot keys** come first, whatever the app does with the keys, and the SDK gives an app no way to turn them off (9.3.0: `System.DeviceSettings` reads Do Not Disturb, and the setting-changed notification reports it and the touch toggle, but nothing blocks them). They are each player's own settings, so the game cannot know them all. Measured on the owner's `epix2pro47mm`, SDK 9.3.0, 2026-12-11 *(proved)*, with the owner's hot keys:

| Hot key | Does | Collides with |
|---|---|---|
| DOWN + START | locks or unlocks the watch | both rotate buttons of layout B together, which is why there is no shield chord (§10.3); turning with DOWN while firing with START in layouts C and D |
| Long DOWN, about 1 s | Do Not Disturb on or off; the game still gets the key and the ship goes on turning | holding DOWN to rotate (layouts B, C, D) or to autofire (layout A) |
| LIGHT + BACK | touch screen on or off | firing with BACK (layout B), kicking (A, D) or turning (C) while LIGHT is pressed |
| Long START | the watch's controls menu; the game loses the screen | holding START: autofire in layouts C and D, for which Premium has continuous fire (§6.4); a turn on START is by the press alone (§6.2) |

Holding a rotate button keeps turning on DOWN and BACK (§6.2), and leaving the game is through the pause menu, never a long BACK (owner, 2026-12-11, #22). `docs/controls.md` says which hot keys a player may want to turn off (*The watch's hot keys*), and the store texts (M2, M4) will.

**Found on the watch** (the development build's log, owner's `epix2pro47mm`, SDK 9.3.0, 2026-12-11 *(proved)*; #7):

- **DOWN, START and a short UP** give `onKeyPressed` at once and `onKey` 65 to 240 ms later, 5 to 8 ms before `onKeyReleased`: `onKey` comes at the release, not at the press, which is why the game acts on `onKeyPressed` and `onKey` only answers `true`.
- **BACK** gives its press, `onBack` and its release, and no `onKey`, since `onBack` takes it.
- **A long UP** gives its press at once (this firmware does not withhold it until release) and `onMenu` about 0.6 s after it (555 to 622 ms, over the logs of 2026-12-11 and 2026-12-12). Short UP taps last 65 to 200 ms, well under `SHORT_TAP` = 400 ms (§6.5).
- **DOWN held, then BACK**: `onKey` with `KEY_CLOCK` (22), 609 ms after BACK's press.
- **A long DOWN** gives its press and nothing more from the game's side: the Do Not Disturb hot key takes it (above). **DOWN + START** gives nothing: the lock takes it.

**Still open:** these are the epix Pro's alone, the fēnix 7X not having been run, and some firmware may withhold the UP press until release (§6.5); whether two buttons pressed together other than the hot keys arrive as two independent presses was not read from the log (#84).

### 6.2 Bindings

The game logic reads actions, never physical keys. There are three control modes, the *Control mode* setting (owner, 2026-12-12, #37, #75): **buttons**, where a layout gives each of UP, START, DOWN and BACK one of four choices, turn left, turn right, thrust (a kick, §7.1) or fire; **tilt and tap** (Premium, §11), which uses no layout (below); and **touch** (Premium, §6.6), where the touch screen steers and the buttons keep the layout, so that the watch stays playable with touch switched off. On the watch *Control mode* steps through the modes the watch can play, a mode the edition or the watch's touch keeps from playing shown for 3 s and never stored (§16.3, #150). Premium has four layouts, A, B, C and D, each a **preset** with a default (owner, 2026-12-12, #28; D, owner, 2026-12-12, #55):

| Button | Layout A (default, Lite) | Layout B | Layout C | Layout D |
|---|---|---|---|---|
| UP | Rotate ↺; hold for menu | Thrust, a kick on tap; hold for menu | Thrust, a kick on tap; hold for menu | Rotate ↻; hold for menu |
| START (`KEY_ENTER`) | Rotate ↻ | Rotate ↻ | Fire | Fire |
| DOWN | Fire | Rotate ↺ | Rotate ↺ | Rotate ↺ |
| BACK (`KEY_ESC`) | Thrust, a kick | Fire | Rotate ↻ | Thrust, a kick |
| LIGHT | System | System | System | System |

Layout A is the owner's (#26): rotation matters most, so both rotate buttons are under the thumb, and the one long press it uses is DOWN's autofire. Layout A (called C at the time, build `cf34a15`) plays as described on the owner's `epix2pro47mm`, firmware 28.08, SDK 9.3.0 (2026-12-12, *(proved)*, #7); today's C was not checked (#84). It is Lite's only layout, fixed, and Premium's default; it was called C until 1.14, when the default went first and the old A became C. Layout D (owner, #55) puts both turns on the up-down pair, ↻ on UP and ↺ on DOWN, so a turn on UP is a step a press and one on DOWN keeps turning; START fires, as in C, with autofire on a hold only where a long START does nothing else (§6.1), and BACK kicks, as in A. Turning with DOWN while firing with START is the watch's lock chord, as in C.

In Premium the player can change any button of any preset, on the phone and on the watch, and reset a preset to its default (16.1, 16.3). A layout, preset or changed, always gives each of the four actions to exactly one button (owner, 2026-12-12, #65): a layout without fire makes no sense, so no choice can leave one out. With four buttons and four actions, a button that takes another's action gives that button its own: choosing an action for a button **swaps** it with the button that had it. The watch's menu swaps as the player picks a button's action (§16.3), once: the picker lists every action, so none passed on the way swaps too (#76; until 1.35 select stepped through them, swapping at each). The phone's list cannot, so the game makes a layout whole as it reads the settings (`PremiumConfig.whole`), every layout, not only the one in play: a button whose value is not what the game last read keeps it, and the other button with that value takes the action left free, the one the first gave up. With nothing read before to compare with (none kept, or a layout stored before 1.30), the buttons keep their values in order UP, START, DOWN, BACK, and a later button with an earlier one's value takes the first action no button has, in the choices' order. What the game read is kept on the watch (`Storage`, `layoutsSeen`), so a change made on the phone while the game was closed is told apart too, and a layout made whole is stored back, as the tilt buttons are (below). The presets each have every action once, and *Reset to defaults* is unchanged. There is no *nothing* among the choices (#37), and a stored value that is no choice, from an older build, reads as that button's default. Values that are choices are not migrated: development builds stored actions where the positions of the four choices are now stored, so a layout changed on them reads differently and is to be reset once (no release stored them). What a button does with a long press is the button's, whatever action it has:

- **UP:** a long press opens the pause menu (`onMenu`, §6.1), which undoes what the press did: a kick on press (§6.5) or a turn. A turn on UP is by the press alone, fire has no autofire, continuous fire comes on at a short press's release (§6.4), and a kick tells a tap from the menu (§6.5).
- **START:** a long press opens the watch's controls on the owner's watch (§6.1), so a turn on START is by the press alone, in every preset (owner, #28). Fire keeps its autofire, for a player without that hot key; with continuous fire (§6.4) it needs no hold.
- **DOWN and BACK:** a turn keeps turning while held, fire autofires. A kick there is on the press: neither has a long press to tell it from. A long DOWN may be a player's Do Not Disturb hot key.
- With thrust off, a kick does nothing.

**Tilt and tap mode** (owner, 2026-12-12, #37) uses no layout: the ship turns by roll and thrusts by pitch alone (§11.1), and a tap on the screen fires, as does pitching the nose up with *Nose up* set to fire (#38). Of the four buttons, two have a job and the other two do nothing:

- The **level button**, START by default, takes the attitude the watch is in as tilt steering's neutral one (§11.1), on the press, and turns nothing. On UP, the long press that opens the menu levels as well, which is harmless. It was a layout action, *Level tilt*, from 1.16 (#31) until 1.17.
- The **fire button**, DOWN by default, fires as fire does on a layout's button: autofire on a hold, none on UP, or continuous fire with *Fire* at *Continuous* (§6.4).
- The other two do nothing, but a long UP still opens the pause menu, with nothing to undo, and BACK is still kept in play (§6.1).
- The two are never the same button, and they **swap** as a layout's buttons do (owner, 2026-12-12, #69): each offers all four buttons, and choosing the button the other has gives the other the one it gave up. The watch's menu swaps as the player picks a button for one (§16.3, #76); until 1.32 each one's choices left out the other's button, and swapping the two took three steps. The phone's list cannot swap, so the game makes the two apart as it reads the settings (`PremiumConfig.apart`): the one whose value is not what the game last read keeps the button, and the other takes the button the first had. What the game read is kept on the watch (`Storage`, `tiltSeen`), as the layouts' are (above), and kept as it was when the repair could not be stored. With nothing read before (none kept, as on the first read after this change, #69), or both changed on the phone to one button, fire keeps the button and the level button takes the first of START, DOWN, UP and BACK that fire does not have, as before 1.32. The game stores what it repaired, so the watch's menu and the phone show it.

**A round touch watch with two buttons** (§6.7, #44) has no layout, in every edition: START fires and BACK kicks, a drag on the screen turns (Touch, §6.6), and BACK is the menu button, so that what this section says of UP holds for BACK there: a kick on it told from the menu (§6.5), no autofire, continuous fire at a short release. Its tilt and tap mode's buttons are fixed: START fires and BACK levels (§6.7).

Held state is stored per action: `turn = held[ROT_R] − held[ROT_L]`, with whether the button that holds each direction may keep turning.

### 6.3 Rotation

- A press rotates one step immediately, so taps give precise single steps.
- After the button has been held for `ROT_DELAY` = 0.15 s, rotation continues at N/2 steps per second, which is one full turn every 2 s at any step count. Only on DOWN and BACK: a long UP opens the menu after about 0.6 s, and a long START the watch's controls (§6.1), so there a held button turns its one step and no more (§6.2).
- Holding both rotate buttons gives turn = 0. There is no shield chord: DOWN and START together lock the watch (§6.1), and they are the rotate buttons of layout B. In layouts C and D the same chord is turning with DOWN while firing with START.

### 6.4 Fire

- A press fires at once if fewer than `MAX_BULLETS` = 4 are in flight and at least `MIN_SHOT` = 0.08 s have passed since the last shot of any kind.
- Holding fire repeats every `AUTOFIRE` = 0.22 s: a held button fires once 0.22 s have passed since the last shot of any kind. Autofire also makes chorded play easier: hold fire with one finger and steer with the other, unless the two are DOWN and START, the watch's lock (§6.1). Autofire on START is only for a watch whose long START does nothing else; on the owner's it opens the watch's controls (§6.1).

Premium's *Fire* setting, `fireMode` (owner, 2026-12-12, #60), chooses how the fire button fires, so that a player whose long START, or long DOWN, is a hot key can keep firing without a hold:

- **Single** (the default, and Lite's): as above. Each press fires a shot, and a hold autofires on DOWN, BACK and START, not on UP.
- **Continuous**: a press on the fire button switches continuous fire on, with a shot at once, and the next press switches it off. While it is on, a shot leaves every `AUTOFIRE` = 0.22 s within the bullet limit, as from a held fire button: it is one, held by the game, and waits as one does, `AUTOFIRE` since the last shot of any kind (below). A hold adds nothing. On UP it comes on at the release of a short press, shorter than `SHORT_TAP` = 400 ms with no menu since, as the kick on release does (§6.5): on the press, a long UP would fire on its way to the menu, about 0.6 s, which is the autofire on UP that §6.2 rules out. A press on UP switches it off at once, as on any other button.
- It governs whichever button fires, in every layout, and tilt and tap mode's fire button (§6.2). The screen tap stays a single shot and *Nose up* fires while the nose is up (§11.1), whatever the setting.
- **What switches it off** besides the button: what lets go of the held buttons, since it is one of them. The pause menu, and anything that hides the game's view; a lost ship, and so game over; a new game, which starts with it off; a shake's restart of the wave (§12.2); a change of settings, from the watch's menu or the phone. A wave's end and the next wave keep it on. A press while the ship is down switches nothing on: inputs are ignored then (§14).
- **No mark.** The ship shows nothing new while it is on: the shots, one every 0.22 s, show it, and the HUD stays as it is (§15.3). The owner is to judge on the watch whether a mark is wanted.

**How long each kind of fire waits** (owner, 2026-12-14, #93). Every shot, whoever fires it, sets one clock, the time of the last shot (`Game.lastShot`), and each kind of fire waits its own time on that clock, the pause it hands `Game.fire`:

| Fire | Waits since the last shot of any kind | Where |
|---|---|---|
| A press on the fire button (*Single*), the press or tap that switches continuous fire on, and a screen tap (tilt and tap, Touch) | `MIN_SHOT` = 0.08 s | `Input.pressed`, `Input.startFiring`, `Input.tap` |
| A held fire button, and continuous fire while it is on | `AUTOFIRE` = 0.22 s | `Game.update` |
| *Nose up* at *Fire* (§11.1) | `AUTOFIRE` = 0.22 s | `Motion.drive` |
| Auto-shoot (§13.1) | `MIN_SHOT` = 0.08 s, and `AUTOFIRE` = 0.22 s since its own last shot | `Autopilot.shoot` |

Each also needs one of the four bullets free. So held fire, continuous fire and the nose fire at most every 0.22 s, counted from any shot, a press's or the autopilot's too; a press or a tap can follow any shot by 0.08 s; and auto-shoot, held to 0.22 s only by its own shots, can follow the player's by 0.08 s. With auto-shoot and held or continuous fire together, shots can therefore come closer than 0.22 s, down to 0.08 s apart, until four are in flight. The simulator does the same (`tryFire`, whose `isAuto` is the held kinds' 0.22 s, and `G.lastAutoShot`). Until 1.52 this document said one 0.22 s gate held held fire, continuous fire, the tap, the autopilot and the nose (§11.1); the code never did, and the owner kept the code (#93).

### 6.5 Kick timing on UP

On a round touch watch with two buttons, the kick is on BACK, whose long press opens the menu there (§6.7): everything here said of UP holds for BACK. When the kick is on UP (layouts B and C by default), UP does two things: a short tap kicks, and a long press opens the menu. They have to be told apart, by the mode below. A kick on any other button is on the press, whatever the mode: none of them has a long press to tell it from.

| Mode | Behaviour | Cost |
|---|---|---|
| On short release (default, Lite) | Store the press time. On release, kick if the press lasted less than `SHORT_TAP` = 400 ms. | Input lag equal to the tap length, about 100 ms |
| On press, undo on menu (premium option) | Kick on press and remember the velocity change, worn down by drag as the velocity is, and by Touch mode's brake by the same share (§6.6). If `onMenu` arrives before release, subtract what is left of it. | The ship drifts for about 0.6 s before the menu opens (§6.1, on the owner's epix Pro). The game pauses, so this is tolerable. |

On the owner's epix Pro the UP press arrives at once, and `onMenu` follows on a long press (§6.1, *(proved)*), so both modes work as written there. Short taps there last 65 to 200 ms and the menu comes about 0.6 s (555 to 622 ms) into a long press (§6.1, *(proved)*), so `SHORT_TAP` = 400 ms falls between the two with room on both sides. The fēnix 7X was not run (#84). If a firmware turns out to withhold the UP press until release, both modes become "kick on release" automatically, and a plain `onKey(KEY_UP)` is a clean tap signal.

### 6.6 Touch

Premium tilt mode uses a screen tap to fire, and Premium's Touch mode steers by the screen (below). On the title and game-over screens a tap starts a game in both builds. In the pause menu, Menu2 handles touch natively.

Touch is off while a game is played, unless tilt steering is on, whose fire is a tap (#22), or the control mode is Touch, as it always is on a round touch watch with two buttons but in tilt and tap (§6.7), so that there touch stays on in play in every mode: `WatchUi.configureTouchEvents({:enabled => false})`, for watch apps in the foreground (the epix Pro among the supported devices). It is switched only while the game has the screen: on again on the title and game-over screens by the game's frames, and on a long UP just before the menu opens, on any screen. Never from the view's `onHide`: there the watch throws (`OperationNotAllowedException` is the SDK's name for a call outside the foreground), which quit the app on a long UP (owner's `epix2pro47mm`, firmware 28.08, Connect IQ 6.0.4, 2026-12-12 *(proved)*; #24). Every call is in a `try`: a call that returns `false` is made again on the next frame, and one that throws stops the switching until the game's view shows again. The game turns touch only off and back to what the player has (`Touch.start`, read before the game first switches it and again while it has touch as the player left it, below, #152), never on against a player who turned it off; `make check-touch` holds the code to all this. Leaving the app during play other than by *Quit* (a crash, the system closing it) leaves the last setting: that the watch puts touch back once the app is gone, the SDK's "while application is running in the foreground" suggests and the watch is to show. A stray touch or swipe then does nothing in play. **Found on the watch:** a long UP opens the pause menu without quitting the app, and the menu answers touch (owner's `epix2pro47mm`, firmware 28.08, SDK 9.3.0, 2026-12-12, `cf34a15`, *(proved)*; #24, #7). **Still open**, not checked in the 0.1.0 run (#84): that taps and swipes do nothing in play with buttons, that a tap starts a game on the title and game-over screens and fires with tilt steering, and whether the watch puts touch back once the app is gone (`docs/development.md`, *What to find out on the watch*). **Answered** (#154): the game turning touch on again does not override a player who turned it off with the LIGHT + BACK hot key: the app's own `configureTouchEvents({:enabled => true})` does not turn on a touch screen the player turned off: touch turned off by LIGHT + BACK at game over and START pressed at once, within the settle, so that the Buttons game switched touch off in play and back on at its game over, and after quitting the watch's touch was still off (owner's `epix2pro47mm`, RockitsDev `0d08584`, SDK 9.3.1, 2026-12-29, *(proved)*, #154).

**The Touch control mode** (Premium, owner, 2026-12-12, #75), designed from the probe's figures (§6.1, §18.3). The owner chose a drag that turns the ship live, like a dial, rather than a turn per swipe, which would come only at the lift, about 150 ms after the finger lands:

- **A drag turns the ship as the finger moves sideways.** The horizontal travel since the last move turns it `TOUCH_TURN` = ½ a turn for a drag across the screen's width, N/2 heading steps whatever N (*Heading steps*), to the right for a finger moving right. The travel is kept in fractions and turned in whole steps of the heading table, so the heading stays on it, as with buttons and tilt; a new drag starts from no fraction. A still finger turns nothing, and a short quick swipe turns a little, a longer one more. While a drag turns, the player steers and the autopilot steps aside (§13). Not while the ship is down.
- **The axis locks** once the finger is `AXIS_LOCK` = 0.06 R from where it landed (0.03 of the screen's width: 12 pixels on the epix Pro's 416, scaled with the screen), on whichever axis has travelled further: a mostly sideways gesture is a **turn**, which turns from where the finger landed, so nothing is lost to the lock, and whose swipe, back or page at the lift does nothing; a mostly vertical one is a **slide**, which turns nothing however it bends after.
- **A swipe up kicks** and **a swipe down brakes**, read from `onSwipe` at the lift, unless the gesture was a turn. The kick is the thrust button's (§7.1): the same velocity change, flame and vibration, nothing with *Thrust* off. *Kick fires* does not apply: it tells UP's tap from its long press (§6.5), and a swipe comes only at the lift, with no long press to tell it from; it governs UP's kick when the layout puts one there. The brake takes `BRAKE` = 0.18 R/s, a kick's speed, off the ship's, toward zero and stopping there, the direction kept, as tilt's *Nose up* brakes (§11.1): two kicks need two swipes down, and the ship can come to a full stop. What is left of a kick on UP that the menu may undo (§6.5) shrinks by the same share, so a long UP after a swipe down never brings back speed the brake took off (Codex on #81). A swipe to the left does nothing, the drag having turned.
- **A tap fires**, on `onTap`, not `onSelect`, so a tap is one shot. It is the fire button's press: with *Fire* at *Continuous* a tap switches continuous fire on, with a shot, and the next tap off (§6.4).
- **A swipe to the right** comes only as `onBack`, with no BACK press before it (§6.1). In play it is kept and does nothing; one ending a drag begun in play is kept even if the game ended before the lift, as a BACK pressed in play is. On the title and game-over screens it leaves the app, as in every mode, touch being on there. The BACK key keeps its meaning: its action is on its press, and its `onBack` is the key's.
- **The buttons keep the layout** (owner's recommendation taken, #75): each button does what the current layout gives it, a long UP opens the menu, and *Kick fires* and *Thrust* act as in buttons mode. So the game stays playable with the LIGHT + BACK hot key's touch off, and a player can mix the two, firing with a button while the finger turns.
- **Allocation-free.** The delegate hands `Input` the drag's type and coordinates as numbers, and nothing the game does per event allocates; the coordinates' array is the firmware's.
- Touch is on in play in this mode through `Touch.set`, so never against a player who turned it off; the game turns it off again in the other modes.
- A watch without a touch screen does not offer the mode (§3.1); one whose player turned touch off does (below). A round touch watch with two buttons plays it in every edition, START firing and BACK kicking (§6.7).
- **Checked on the watch** (owner's `epix2pro47mm`, SDK 9.3.0, build `67eaadf`, 2026-12-13, *(proved)*; #7), as the owner's overall check: Touch mode works, and its turn speed, `TOUCH_TURN` = half a turn for the screen's width, is right. **Not separately confirmed** (#84): that a vertical swipe never turns, that swipes up and down kick and brake at the lift, that a tap fires once, and that a swipe to the right never leaves the game (`docs/development.md`, *What to find out on the watch*, *Touch mode*).

**Touch turned off** (owner, 2026-12-28, #148). A player can turn a watch's touch screen off, in its settings or by the LIGHT + BACK hot key (§6.1), and the game never turns it on (`Touch.set`). Both modes that use the screen stay offered wherever the watch has a touch screen (§3.1), and on the watch are named for what is left of them: *Tilt and tap* reads **Tilt and press**, and *Touch* reads **Touch (disabled)**, in Premium, in *Control mode*'s value and in the mode's submenu row. *Tilt and press* is an ordinary choice, taken as select steps onto it; *Touch (disabled)* is never taken on the watch, select showing it for 3 s only (§16.3, #150), and a Touch stored before touch went off, or set on the phone, plays as here (`SettingsMenu.valueName`; the strings `SteerTiltAndPress` and `SteerTouchDisabled`, of their own so that they can be reworded). *Buttons* keeps its name, and the phone's list, which is static, keeps *Tilt and tap* and *Touch*. Each plays as chosen, on the watch or on the phone: Touch with the buttons keeping the layout and nothing turning by touch (on a two-button watch START fires and BACK kicks, §6.7), not as buttons mode, which would turn touch off; tilt and tap with tilt steering and the fire button firing, the tap gone. The title and game-over screens say what is lost, under the hint, in the accent (`Touch.note`; owner's comment on #148, both modes alike): *Touch is off: buttons only* in Touch on a five-button watch, *Touch is off: no turning* in Touch on a two-button one (§6.7), and *Touch is off: no tap* in tilt and tap.

How the game knows (`Touch.read`, `Touch.refresh`, `Touch.disabled`): touch is off if either of two readings says so, both taken first when the game first switches touch or first asks, so before it has switched anything, and again while the app runs whenever the game has touch as the player left it (below, #152), so that neither is its own switching:

- `WatchUi.getTouchEventsConfiguration()[:enabled]` false: the touch events as the player left them, all `Touch.start` read before #148. It is there for a watch whose `isTouchScreen` stays true with touch off (CIQQA-3248), if its touch events follow the setting there, which is unproved.
- `System.getDeviceSettings().isTouchScreen` false on a product with a touch screen: Garmin's documented reading of the watch's touch setting. On the owner's epix Pro it was false with touch off (Touch missing from *Control mode*, 0.3.0, 2026-12-28) and true with it on (Touch played, 2026-12-13, #7), *(proved)* by those two. It is folded into `Touch.start`, so that the game never turns touch on where the watch said it was off either.

The tests stand in for both readings and for the switch (`Touch.eventsReading`, `Touch.screenReading`, `Touch.asked`), so that they start from nothing read and reach the code that reads them: either reading off disables touch, the reading is kept from before the game's own switching, and with either off the game never asks for touch on; a change off to on and on to off is taken by `refresh` while the game has touch as the player left it, not while the game has switched it off, and again once the game has turned it back on, with no switch asked for and none for touch on after the player turned it off (`TouchTest`, #152); nothing is read in the settle after the game's switch or after a throw, and the watch's own readings are read without a stand-in (`TouchTest`); *Control mode*'s step goes by the reading at the step, the menu built again by the reading then (`MenuTest.controlModeFollowsTheWatchsTouchWhileTheAppRuns`), and an open tilt and tap submenu is retitled as it shows, both ways (`MenuTest.theTiltSubmenusTitleFollowsTheWatchsTouch`); `Check.touch` stands in for the readings too, so that a test's touch stays as it set it; and they hold `Layouts.touchScreen` to the simulator's `isTouchScreen`, which replays the definition with touch on, on whatever product they run on.

Never on a product without a touch screen (`Layouts.touchScreen` false): nothing is marked there, whatever the readings, and its tilt and tap reads and plays as before, and nothing is read again there.

**A change while the app runs** (owner, 2026-12-28, #152). Until 1.60 a change the player made while the app ran showed only at its next start: *Control mode* read *Touch (disabled)* after touch went back on (owner's epix Pro, 0.3.0). Measured on the owner's `epix2pro47mm` (SDK 9.3.1, RockitsDev `af71db5`, 2026-12-28), the development build's *Input* page, whose first line reads `isTouchScreen` at every draw: on the title screen it follows the LIGHT + BACK hot key at once *(proved)*; in a Buttons game, where the game itself calls `configureTouchEvents({:enabled => false})`, it reads false: it follows the app's own switch too *(proved)*; and when the game ends and `Touch.set(true)` runs outside play, it reads true again *(proved)*. So a reading is the player's whenever the game has touch as the player left it, `Touch.on == Touch.start`, and the game's own otherwise, in play in a mode that turns touch off. `Touch.refresh` takes both readings again then, and only then: with `start` false the game never switched touch, and with it true the game last asked for it on. It sets `start` and `on` to the reading and asks the watch for nothing: a reading that turned on finds the watch's touch on already, and one that turned off is the player's, after which `Touch.set`, whose `want && start` stays, asks for touch on no more. Nor does it read for `Touch.settle` = 1 s after the game's own switch was taken (`Touch.switchedAt`), so that the switch back on at game over, or before the pause menu opens, is never read before the watch has caught up with it and taken as the player's off (#153's review), nor after the watch threw (`Touch.works` false), its touch then unknown. So a change the player makes within the settle of the game's own switch, at game over or at the long UP in a Buttons game, is taken at the first read after it, not at a START pressed then or at *Settings* and its first step opened then: the game-over screen's next read, a second after game over, or, the menu open, its next poll about a second after the settle (#154), or the next step or show of the menu. `refresh` says whether it read, and the frames' second counts from the last read, so the first read after game over comes about a second after it; a read declined allocates nothing, so the frames ask again at once. It is called as the settings menu shows (`SettingsMenu.build`, `SettingsMenuView.onShow`, so also back from a submenu or a picker; tilt and tap's submenu then takes the mode's name, *Tilt and tap* or *Tilt and press*, as its title again, the same submenu, Codex on #153, while the mode is tilt and tap: a mode changed on the phone while it is open leaves its title, as its rows, as they were), at each step of *Control mode* before the step decides (`SettingsMenu.stepMode`, §16.3), as a game starts from the title or game-over screen (`Input.start`, before `Game.newGame`, outside any frame, touch there as the player left it), so that a LIGHT + BACK just before START or the tap is taken, once per game, unless within the settle of game over (the pause menu's *Restart* reads as the game's view shows again), as the game's view shows (`GameView.onShow`, after a menu too, where the long UP has turned touch back on), and about once a second on the title and game-over screens (`GameView.onTick`, `TOUCH_READ` = 1 s, after that frame's `Touch.set`), so that the notes follow within about a second. Never at a frame in play: there `getDeviceSettings` would allocate at every call (§4.1), and the reading would be the game's own. The menu's rows do not depend on the reading, only the names do (*Control mode*'s value, the mode's submenu row and its title) and which mode a step takes, so a change while the menu is open shows at the next poll, about a second later, at the next step, which refreshes every row as any step does, or as the menu shows again; nothing can leave the list inconsistent. **The open menu's poll** (owner, 2026-12-29, #154): while a settings menu shows (the main list or a mode's submenu), a repeating `SettingsMenu.POLL_MS` = 1 s timer calls `SettingsMenu.poll`, which takes `Touch.refresh` (so declining as it does: the game's own switch, the settle, a throw) and, if `Touch.disabled` changed, refreshes the open menu (`SettingsMenu.refresh`: *Control mode*'s value, the mode's submenu row, tilt and tap's submenu title) and asks for it to be drawn again (`redraw`, a timer's callback being no input). While a mode is shown for 3 s (#150) it is left alone: the reading is taken, and the shown mode's own revert names the row by it. The timer is started in `SettingsMenuView.onShow` and stopped in `onHide`, by the menu that started it (`SettingsMenu.pollFor`), and `onHide` forgets the open menu (`SettingsMenu.open`) only if it is that one, so a submenu taking over is the open menu and keeps the poll whether the watch hides the parent first, as it does, or shows the submenu first (#155's review); none in Lite, whose names never depend on touch (#150); one `Timer.Timer`, made once and started again; none on a product without a touch screen. The watch holds three started timers by default (Toybox.Timer, *Too Many Timers*); the game's frame timer is stopped under any menu (`GameView.onHide`), so the menus start at most two, this and `ModeShowTimer`. Sharing one timer for both would have made the 3 s show tick by the second; kept apart, each keeps its own. `MenuPollTimer` is the test's seam, as `ModeShowTimer` is (`MenuTest.aSwitchWithTheMenuOpenShowsAtTheNextPoll`, `theMenusPollRunsWhileItShows`). **Checked on the watch** (owner's `epix2pro47mm`, SDK 9.3.1, `ad5b3b8`, 2026-12-29, *(proved)*, #154): with the settings open and hands off, LIGHT + BACK leaves the menu open and turns *Control mode* from *Touch* to *Touch (disabled)* and back within about a second, and *Tilt and tap* to *Tilt and press* and back; tilt and tap's page title follows within about a second; moving between the settings, a mode's page and back several times shows no error (no *Too Many Timers*): so the watch redraws the open menu on the poll's `requestUpdate`. A change made in play shows once the game is over, or as the menu opens. **Unproved** (#152), for the owner: that the readings follow the hot key after the game has switched touch itself (a Buttons game played to game over), that the reading is the player's at once after the game's `configureTouchEvents(true)` (`docs/development.md`, *What to find out on the watch*, *Touch mode*, item 9). A hot key pressed in a Buttons game survives the game's switch back on at game over: the app's own `configureTouchEvents({:enabled => true})` does not turn on a touch screen the player turned off: touch turned off by LIGHT + BACK at game over and START pressed at once, within the settle, so that the Buttons game switched touch off in play and back on at its game over, and after quitting the watch's touch was still off (owner's `epix2pro47mm`, RockitsDev `0d08584`, SDK 9.3.1, 2026-12-29, *(proved)*, #154).

The development build's *Input* page shows the game's answer on its second line, `screen touch, on` or `screen touch, off` (`screen none` without a touch screen), beside the watch's own `isTouchScreen` on the first (§18.3); outside play the second follows the first within about a second (#152). The simulator has it, the *Touch screen* knob (§18.2). **Checked on the watch** (owner's `epix2pro47mm`, SDK 9.3.1, `0d08584`, 2026-12-29, *(proved)*, #152): the title screen's notes follow LIGHT + BACK within about a second, the names on the watch follow it, and tilt and tap's submenu takes its new title on return. **Unproved** (#148), for the owner on the epix Pro: whether the settings' switch moves the readings as the hot key moves `isTouchScreen` (#152), and that the game plays by the buttons and tilt then (`docs/development.md`, *What to find out on the watch*, *Touch mode*, item 8).

The development build's *Touch probe* row (pause menu, off at every start) keeps touch on in play too, whatever the control mode, through the same `Touch.set` and so never against a player who turned it off; its row says so then. It was for measuring what a touch control mode would get, and keeps working in every mode, Touch included (#75, §18.3). Lite and Premium have no such row: their probe is the empty one (§17.2).

### 6.7 Two buttons

The round touch watches with two buttons, START (`KEY_ENTER`, the upper, at about 2 o'clock) and BACK (`KEY_ESC`, the lower, at about 4 o'clock), both on the right of the case (owner's decision, 2026-12-14, #44, from the recon of the SDK 9.3.0 device definitions). The eight at Connect IQ 5.2.0 or newer are listed (§3.3): five whose definitions send no menu at all, `approachs7243mm`, `approachs7247mm`, `venu441mm`, `venu445mm` and `vivoactive6`, and three whose held BACK is the firmware's `onMenu`, `venu3`, `venu3s` and `vivoactive5`. No UP and no DOWN, so no layout of §6.2 can be played: the screen turns the ship.

**How the game knows.** At build time, from the device definitions: `make device-table` (`tools/device-table.py`) writes a resource path into `monkey.jungle` for each listed product with two buttons, `resources-two/` for the five whose definitions send no menu and `resources-two-menu/` for the three whose held BACK is `onMenu`, each overriding one string, `WatchButtons`, `five` in `resources/strings` (`Layouts.twoButtons`, `Layouts.firmwareMenu`); `make check-device-table` holds the mapping to the definitions. Not at run time from `System.getDeviceSettings().inputButtons` (API 1.2.0), as first built (#137's review): that would make every five-button watch depend on what its firmware reports, unproved, and a five-button firmware leaving UP or DOWN out would turn the watch into a two-button game with no long UP menu. The simulator reports each product's definition there, 137 (SELECT, MENU, ESC) on `venu3`, 129 (SELECT, ESC) on `vivoactive6`, 143 on the five-button `epix2pro47mm` and `fr255` (SDK 9.3.0, tester image, 2026-12-14); the development build's *Input* page shows the watch's own figure, its touch screen and the game's answer (`keys 143 touch five` in the simulator; `keys 159 touch five` on the epix Pro, unproved item 6 below), to be read on each watch (§18.3).

**Both editions** (owner, 2026-12-14): Lite takes a fixed scheme on these watches only, a feature in a frozen Lite by the owner's call, so that the product list stays one for every build (§3.1). Lite's five-button play is unchanged.

| Action | Lite (fixed), and Premium's *Touch* (the default there) | Premium's *Tilt and tap* |
|---|---|---|
| Turn | Drag sideways (§6.6) | Roll (§11) |
| Thrust | Swipe up, or a short BACK | Pitch down |
| Brake | Swipe down | Pitch up (*Nose up*: Brake, or it fires) |
| Fire | Tap, or START on the press | Tap, or START |
| Level | | BACK's press |
| Menu | Hold BACK | Hold BACK |
| Start, leave | START or a tap; BACK or a swipe to the right on the title and game-over screens; in play neither leaves, *Quit* does | The same |

- **Premium's *Control mode*** offers *Touch* and *Tilt and tap*, not *Buttons*: the layouts need UP and DOWN. *Buttons* stored before plays, and reads on the watch, as *Touch*. **The phone's settings** on these products come with an overlay, `premium/resources-two/`, which `premium.jungle` and `dev.jungle` add on their path (generated by `make device-table`) and `make check-settings` holds to §16.1: its setting replaces Premium's of the same key, *Control mode* offering *Tilt and tap* and *Touch*, Touch its default (the compiler replaces a setting by its key, SDK 9.3.0, 2026-12-14, seen in the build's settings file). A setting can only be replaced so, not left out, so the layouts' rows and tilt and tap's level and fire buttons stay on the phone there and do nothing. Touch's two buttons are fixed, so Touch has no submenu there; the layouts are still read and made whole (§6.2), for nothing. **Tilt and tap's buttons are fixed** (owner, 2026-12-14, on #137's review, the mock-up's option 4): START fires and BACK levels, whatever the settings say; the watch's submenu has *Nose up* alone, the level and fire buttons neither shown nor picked there (`SettingsMenu.fixedOnTwo`), and what the phone sets for them is ignored, the stored values left as they are. Options 2 (touch zones, a still finger read at once) and 3 (the buttons turn, a step a press) of the mock-up are left out; either could come later as a Premium mode.
- **The kick on BACK** is told from the menu as UP's is (§6.5): on a short release by default and in Lite, or with *Kick fires* at *On press* kicked on the press and taken back by the menu. A turn there is the drag's, and fire on BACK (tilt's fire button set to it) has no autofire and comes on at a short release with *Fire* at *Continuous* (§6.4). START keeps its autofire on a hold, as on a five-button watch, for a watch whose long START does nothing else.
- **The menu, a held BACK.** On the three whose firmware sends `onMenu` for it, the firmware's, at its own time. On the other five, the game's: BACK held `MENU_HOLD` = 600 ms, the long UP's figure (§6.1), asked every frame (`Input.held`), gives two short buzzes (`Feedback.hold`), and the menu opens at BACK's **release** (`Input.opensMenu`), not at the 600 ms (#137's review). The failure this guards against: a firmware that sends `onBack` at the release, as the epix sends its meanings at the release (§6.1), would send it into a menu opened while BACK was still down, and the menu would close at once, leaving no way to *Quit*, *Settings* or *About* in play. Never both the firmware's and the game's: timed by the game too, a release between the game's 600 ms and the firmware's own would be a short press to the firmware, with the same `onBack`. And on every two-button watch the pause menu a held BACK opened **swallows one `onBack`** within `BACK_SWALLOW` = 1 s of opening (`PauseMenuDelegate.swallows`): the one a firmware may still send for the hold, at its release or after its own `onMenu`; a player's BACK within that second resumes at the second press. On every screen, as UP's: the pause menu in play, Settings, About and Quit on the title and game-over screens.
- **Leaving.** On the title and game-over screens a BACK whose `onBack` comes while the button is still down is kept, and its short release leaves the app (the delegate pops the game's view, `Input.leaves`), so that a held one can open the menu first; one whose `onBack` comes after the release leaves at once, and a swipe to the right too. The title screen's hint reads *Hold BACK for menu*.
- **Touch stays on in play** in both modes, undoing #22 there only, through `Touch.set`, so never against a player who turned it off. Then the ship cannot turn in Touch mode: START still fires and BACK kicks, and the title and game-over screens say *Touch is off: no turning* under the hint, in the accent. The game reads the player's setting before it first switches touch, and again outside play (§6.6, #152), so a change made while the app runs shows on the screens between games within about a second. Tilt and tap plays without touch, but for the tap, and its screens say *Touch is off: no tap*; Premium's *Control mode* reads *Touch (disabled)* and *Tilt and press* then (§6.6, #148).
- **The simulator** has the watch, the *Watch* knob, *START and BACK, touch* (§18.2), playing these rules in both editions as the five game-timed watches do: BACK held 600 ms buzzes, and the menu opens at the release; its menu answers a drag and a tap. Its *Firmware menu-button events* knob, at *Held until release*, withholds BACK's press until the release there, which shows unproved item 2: the game then cannot time the hold.
- **Tests** of these rules force the watch (`TwoButtonTest`), and the tests of the layouts force five buttons (`Check.five`), so that the suite holds on either kind; CI runs the development build's suite on `vivoactive6` too (§17.4).

**Unproved, simulator only** (owner, 2026-12-14): no such watch is at hand, the owner's being the five-button epix Pro and fēnix 7X. The simulator replays only the device definitions, so a run there proves the definitions and that the game builds, fits (`make gate`) and answers them, not what a firmware does. To find out on one of the eight (`docs/development.md`, *What to find out on the watch*):

1. **BACK's events where the firmware sends a menu** (`venu3`, `venu3s`, `vivoactive5`): whether a short BACK gives its press at once, and `onBack` at the press or the release; whether a held one gives the press, then `onMenu` (when), and no `onBack`; whether the release after `onMenu` reaches the menu as a BACK (the swallow's reason).
2. **A held BACK where it sends none** (`approachs72*`, `venu44*`, `vivoactive6`): whether its press comes at once and its release later, which the game's timing needs (a press withheld until the release cannot be timed), whether `onBack` comes at the press or the release, and whether it gives anything else (`onMenu`, a system menu). If the firmware takes a long BACK for itself, such a watch has no way to the pause menu.
3. **A long START**: a system menu, as on the epix, and whether the app still gets its press.
4. **Two buttons together**, and how a player turns touch off with no LIGHT key; whether `getTouchEventsConfiguration` sees it.
5. **Touch**: a drag's start and moves at the epix's rate (41 to 44 ms); whether a swipe to the right from the middle of the screen is `onBack` or `onSwipe` (the definitions' `maxDistToEdge: 81`); that swipes up and down and taps come as on the epix.
6. **`inputButtons`** as each firmware reports it (the *Input* page's first line); the game no longer reads it. On the owner's `epix2pro47mm` it is 159, SELECT, UP, DOWN, MENU, CLOCK and ESC, where the simulator's definition gives 143: the firmware adds `BUTTON_INPUT_CLOCK` (16), which the definition leaves out (development build of `59288cb`, SDK 9.3.0, 2026-12-14, *(proved)*; #139). A definition and its firmware can differ in `inputButtons`: the build-time choice above reads the definitions' keys, not `inputButtons`, and the keys it relies on, UP and DOWN, are in the epix's 159 too. The fēnix 7X's and the eight two-button watches' values are still open.
7. **Speed**: frames a second on these watches, and where the waves' cap settles (§8.4).
8. **Ergonomics**: turning with a finger on the screen while pressing START, both buttons on the right, on a left wrist.
9. **The seven at Connect IQ 5.0.0 or 5.1.0** left out (§3.3): whether their firmware has since moved past 5.2.0.

## 7. Ship physics

### 7.1 Kick thrust

A kick adds a fixed velocity change along the heading:

```
v += KICK · (sin θ, −cos θ)          KICK = 0.18 R/s
if |v| > VMAX: v ← v · VMAX/|v|      VMAX = 0.6 R/s
```

Each kick shows a flame for 0.15 s and gives a short vibration, because a single impulse is otherwise easy to miss.

### 7.2 Drag

Drag is exponential decay with time constant τ. A per-frame multiplier such as `v *= 0.98` must not be used, because with timer jitter it would make drag depend on frame rate.

```
if τ > 0:  v ← v · exp(−dt/τ);  if |v| < 0.004: v ← 0
```

| Mode | τ | Glide per kick (KICK·τ) |
|---|---|---|
| Arcade (default, Lite) | 1.5 s | 0.27 R |
| Light | 4 s | 0.72 R |
| None | none | unbounded |

*None* is Newtonian motion: with no drag the ship keeps its velocity until a kick changes it. Its name is *None* on the watch, on the phone, in the players' docs and in the simulator; until 1.52 this document and the simulator called it *Newtonian* (owner, 2026-12-14, #93).

The 1979 arcade game also had drag, so Arcade is the authentic default.

**The no-drag deadband:** with quantized headings and a fixed kick, the velocity after kicks in mixed directions generally cannot be cancelled exactly. After a kick, if |v| < KICK/2, set v = 0. Players read this as stopping.

### 7.3 Integration

Each frame, in order: rotation, autopilot (premium), tilt thrust, brake or fire (premium), drag, position += v·dt, wrap with margin `SHIP_R`.

When thrust is off and steering is by buttons, the ship stays fixed at the centre with zero velocity.

### 7.4 Speed cap and tunnelling

Collisions are tested once per frame, so a fast pair can pass through each other between frames. The budget that prevents this:

```
(VMAX + v_small_max · speedMul) · DT_CLAMP  <  SHIP_R + r_small
(0.60 + 0.38 · speedMul) · 0.1              <  0.06 + 0.055 = 0.115
```

At speedMul = 1 the left side is 0.098. Every velocity change in the game (kicks, tilt thrust, all bounces) is followed by the relevant speed cap, and the wave speed ramp is capped by the same inequality (§8.3).

## 8. Rocks and waves

### 8.1 Sizes

| Size | Radius r | Speed range (R/s) | Points | Inverse mass |
|---|---|---|---|---|
| Large | 0.17 | 0.10 to 0.17 | 20 | 0 (immovable in shield bounce) |
| Medium | 0.10 | 0.17 to 0.27 | 50 | 1 |
| Small | 0.055 | 0.26 to 0.38 | 100 | 4 |

Speeds are multiplied by the wave's `speedMul`. Inverse masses apply to shield bounces relative to the ship (§10.4). Rock-to-rock collisions use mass ∝ r² instead (§9.4).

### 8.2 Shape and spawn

- Outline: 11 vertices at radius r × uniform(0.72, 1.05), with a random starting rotation and a spin of uniform(−1, 1) rad/s. Generate from a per-rock seed rather than storing vertex arrays. `Render.drawRocks` writes the 11 vertices out rather than looping over them, every value it reads in a local first (#86); a test holds `Outline.VERTICES` to 11.
- Spawn: at a random rim angle, at distance 1 + 0.95·r (just outside the screen), moving toward a random point at distance 0.1 to 0.6 from the centre.
- Split: two children of the next size at the parent's position, each heading off at the parent's direction ± uniform(0.4, 1.0) rad, at a speed from the child's range times speedMul. Children get `ghost` = 0.4 s (§9.4).

### 8.3 Waves

- A wave has min(wave, cap) large rocks: wave 1 one, each wave one more, up to eight from wave 8 on, where `cap` is what the watch keeps up with, eight (`Rocks.WAVE_MAX`) until its frames say otherwise (§8.4). A gentler start (owner, 2026-12-12, #73); until 1.34 it was min(2 + wave, 8), three rocks in wave 1. Seen on the owner's `epix2pro47mm`, SDK 9.3.0: wave 1 starts at one rock (`67eaadf`, 2026-12-13, *(proved)*, #7).
- When the field is clear, the next wave starts after 1.2 s. The first wave starts 0.5 s into a new game.
- "WAVE n" shows for 1.4 s.
- Speed ramp ("More and faster", the default and the Lite behaviour): `speedMul = min(1 + 0.1·(wave − 1), SPEED_CAP)`, where

```
SPEED_CAP = ((SHIP_R + r_small)/DT_CLAMP − VMAX − 0.03) / v_small_max ≈ 1.37
```

  This is reached at wave 5. Beyond it, difficulty can only grow through things that do not affect per-frame motion: the count, which grows to wave 8, is the only such lever in v1.

- "More rocks" (premium option) keeps speedMul = 1.
- The score at the start of each wave is stored as `waveScore`, for the shake restart (§12).

### 8.4 The cap the watch sets

The game steps by the measured interval but never by more than `DT_CLAMP` = 0.1 s (§4.2), so a frame longer than 100 ms makes the game itself run slower than real time, not only less smoothly. Later waves have more rocks, so more pairs to test and more outlines to draw, and on the owner's `epix2pro47mm` the late waves did slow down (#11: a 95th-percentile interval of 87 ms in early play, rising to 109 ms as play went on). #86 cut a frame's cost by about 38 % in instructions with 32 rocks, the game unchanged (§9.4, §18.5), and on the watch, between `67eaadf` and `3240dc0`, which include #86, *Worst case* went from about 3.5 fps or fewer to 5.7 and play from 17.5 to about 19.6, the timer's rate (§18.3, #136). This is the safety net that holds whatever the watch (owner, 2026-12-12, #73): the game times its own frames, and the waves stop growing where the watch no longer keeps up, with no table per model. A fast watch gets the whole curve, a slow one stops where it still keeps up.

- **The criterion.** The game never runs slower than real time. A frame of `t` ms steps the game by at most 100 ms, so it loses max(0, t − 100) ms, and a wave's figure is that loss itself: the time the clamp lost over the wave's frames, summed, against the wave's time, the frames' intervals summed, in per mille. This is the game's slowdown, not a proxy for it: at 2 % the game ran at 98 % of real time over the wave.
- **Why not a percentile.** The rule's first draft, in #74, took the 95th percentile of the intervals, against a bound of 90 ms, and its review dropped it. On the owner's `epix2pro47mm` play with few rocks already reads 86 to 93 ms at the 95th percentile (#11), while the timed work, update and draw, takes about 25 ms at their medians and about 42 at their 95th percentiles. What made up the rest was unconfirmed then: part of a frame was not timed (the development build's `Probe.onDrawn`, and whatever the system does between the timer's call, the draw and the screen), and the timer might fire late. Since 1.53 the development build times those parts too, *wait*, *own* and *after* on its *Frames* page (§18.5, #86), and the 0.3.0 run likely answers it (§18.3, #136): about 28 ms of each frame is likely the system's own work after the draw, presenting the frame, rather than a late timer (an inference from the timed pieces, which assumes an overdue repeating timer fires as soon as the system is free). That run reads 78 ms at the 95th percentile in play. The once-a-second `Feedback.light()` call in `GameView.onTick` (§4.2) is inside the timed update, so it is no part of that gap, and on a screen with burn-in protection the game stops making it after about a minute. The percentile would then sit at the bound with two or three rocks, and the count settle low on noise. The time lost weighs each slow frame by how much it slows the game: a few slow frames among many cost a fraction of a percent, while rocks that push every frame past the clamp cost tens of percent.
- **The bounds.** `Pace.HOLD` = 20 ‰ (2 %): a wave that lost more holds the next to its count. `Pace.DROP` = 50 ‰ (5 %): a wave that lost more takes a rock off the next. 2 % is a slowdown no player sees, and room for the next wave being a little dearer than the one measured; 5 % is about where the game feels sluggish, and the count must come down. `Pace.CLAMP` = 100 ms is `Physics.DT_CLAMP` in milliseconds, which a test holds it to.
- **When a wave ends**, as the next starts (`Game.advance`), with `n` the large rocks it began with and `lost` the share of its time the clamp lost:

  | lost | The cap for the next waves |
  |---|---|
  | over 5 % | n − 1, never below 1 |
  | over 2 %, up to 5 % | n: no more rocks than this wave |
  | 2 % or less | the curve goes on: at least n + 1, up to 8; a cap above that stays |
  | fewer than 20 frames | unchanged: a second of play at 20 fps decides nothing |

  So once a wave loses time, the waves hold at its count; a later wave that loses 2 % or less lets the next have one more, and the count settles where the watch loses between 2 and 5 %, or less. A shake's restart (§12.2) is the same wave again: it keeps the count and starts the wave's measurement afresh. A shake in the 1.2 s gap after a cleared wave replays that wave too, through the same start, so the cleared wave's figure is not used. Switching *Rocks* off and on in a wave clears the field and cuts the wave short: its frames decide nothing, and the next wave is measured afresh (`Pace.start(0)` in `Game.configure`).
- **What counts.** Only frames of a wave in play: the state is Play or Dying (the lost ship's explosion counts, since the rocks move and are drawn as in play) and rocks are on the field. Not the title or game-over screens, not the 1.2 s between waves with the field clear, and nothing while the menu covers the game, since the timer stops (§4.2). The first tick after the view shows again is left out, so the gap of a pause, a menu or anything that hid the view never counts. The development build's *Worst case* scene (§17.1) is play, so its frames count towards the wave it interrupts.
- **The measurement.** `GameView.onTick` hands each interval to `Game.timed`, which passes it to `Pace` when it counts. `Pace` keeps a histogram of 42 buckets of 5 ms, made with the game, so a frame only adds one to a count and allocates nothing (§4.1). Bucket b holds the intervals over 5(b − 1) and up to 5b ms; the last holds everything over 200 ms. The figure is worked out at the wave's end, in whole numbers: each bucket counts at its middle, 5b − 2 ms, and the last at its lower edge, 200 ms, so frames past 200 ms are underestimated; the clamp makes them rarer anyway, and a wave with many of them is far over 5 % on what is counted. It is cleared at each wave's start.
- **Per game, not stored.** A new game starts with no cap (eight) and no figure. The early waves are cheap, so a game finds the watch's cap again within a few waves, at the cost of one wave that lost time; a stored cap would carry over a figure measured under other conditions (another control mode or *Rock against rock* setting, the development build's *Worst case*, a firmware update) and need a way to forget it.
- **Every edition and control mode.** `Pace` is shared and ungated (§17.2): Lite and Premium, buttons and tilt, both difficulties (with *More rocks*, too, the count follows min(wave, cap)).
- **The development build** shows the cap and the time the last wave lost on its *Instruments* pages: *Fps* shows the cap beside the rocks, *Frames* a line `cap 5, last wave lost 2.9 %` (`-` before a wave has ended with enough frames). The text of *Frames* costs draw time in every frame, so it raises the figures it shows: play with *Instruments* off, or on a page that draws nothing per frame, and switch to *Frames* only to read them.
- **Tests do not depend on timing.** `Game.update` reads no clock and no test calls `Game.timed` but those of the cap, which feed it fixed figures (`PaceTest`), so in every other test and in the golden values (§18.2) the cap stays at eight and the waves follow the curve. The simulator models the same rule from its own frames (its *Timer* option *Slow watch* adds 2 ms a rock, so that the cap shows; its telemetry shows the cap and the figure), but the golden runs step it without a timer, so no frame counts.

## 9. Collisions

Every object collides as a circle. The drawn outlines are never tested.

### 9.1 Radii

| Test | Radius |
|---|---|
| Bullet vs rock | r + `BULLET_R` (full r, so a shot through a notch in the outline still counts) |
| Ship hull vs rock | `SHIP_R` + 0.9·r (0.9·r is roughly the average outline, which forgives near-misses at the spikes) |
| Shield vs rock | `SHIELD_R` + 0.9·r |
| Rock vs rock | r₁ + r₂ |
| Own bullet vs ship | `SHIP_R` + `BULLET_R`, or `SHIELD_R` + `BULLET_R` when shielded |

All tests compare squared distances; no square roots are needed until a contact is found.

### 9.2 Bullets are swept

A bullet moves about 0.065 R per frame at 20 fps (more when fired from a moving ship), which exceeds a small rock's radius. A point test would let bullets pass through. Test the segment from the bullet's previous to current position against each rock (point-to-segment distance, Appendix B.1). On the frame a bullet wraps, the segment spans the screen, so use a point test for that frame. Before either, a box round the segment passes over every rock whose centre is farther than `Game.BULLET_REACH` = 0.185 from it in x or in y: the largest r plus `BULLET_R` plus 0.001, a margin far above the floats' rounding, so the box passes over only rocks the exact test misses and changes no result (#86). In *Worst case* it cuts the bullets' tests from about 16,700 instructions a frame to about 3,800 (§18.5).

### 9.3 Ship vs rock

Point test once per frame, which the speed cap makes safe (§7.4). If the shield is not active and the ship is not invulnerable: split the rock (no score), explode the ship, lose a life, enter the Dying state.

### 9.4 Rock against rock (premium)

| Mode | Behaviour |
|---|---|
| Pass through (Lite, and premium option) | No test. Matches the arcade original. |
| Bounce (premium default) | Elastic impulse along the contact normal with mass ∝ r². A large rock is about ten times a small one. |
| Split | A closing pair: apply the bounce impulse, then split every medium or large rock in the pair. Small ones only bounce. A touching pair already moving apart is only pushed apart, as in *Bounce*, and does not split. No score. |

Details:

- Only closing pairs (normal relative speed < 0) receive an impulse. Overlapping pairs are always separated, each moved in proportion to its inverse mass.
- In split mode only a closing pair splits, the pair that gets the impulse (`RockPhysics.bounce` answers whether it did); a touching pair already moving apart is only pushed apart. So a contact splits once, as the rocks meet: a pair already parting, such as a fragment whose `ghost` ends while it still touches the rock it is leaving, is not split again by a meeting that is over. The simulator does the same (`rockCollisions`). Until 1.52 this document said every touching pair split (owner, 2026-12-14, #93).
- Speeds are capped at the size's maximum times speedMul after each bounce. This keeps the tunnelling budget and is the one place energy is not conserved.
- Rocks with `ghost` > 0 are skipped. Sibling fragments start overlapping; without the 0.4 s grace period they would collide at once and, in split mode, cascade on the first frame.
- In split mode the impulse comes first, so fragments fly off in the post-collision direction.
- Cost: all pairs, O(n²). The worst case is 32 rocks, which is 496 pair tests per frame, about 10,000 per second. Measured on the owner's `epix2pro47mm` (SDK 9.3.0, `67eaadf`, 2026-12-13, #11), at Premium, whose default is *Bounce*, the run's settings not recorded: the update's median is 10 ms in play and 168 ms in *Worst case* with 32 rocks, about 17 times *(proved)* (§18.3). The rocks on the screen in play were not recorded; from 8 rocks to 32 the pairs grow from 28 to 496, about 18 times, so the figures are consistent with the pairs dominating the update at many rocks, but do not show it: the update is timed as a whole. Too slow there, so since 1.53 (#86) the pairs are still all tried, in the same order, but a box round rock i passes over every rock j whose centre is `RockPhysics.REACH` = 0.171 or more from i's, in x or in y, past i's own radius: the largest radius plus 0.001, a margin far above the floats' rounding, so the box passes over only pairs the exact test would too. The exact test is as it was but for its test on dx alone, which the box makes needless (a pair whose dx alone reaches r₁ + r₂ has d² at least (r₁ + r₂)², in floats too). After a bounce, rock i's box is made again from its new place. Counted by the simulator's watchdog in *Worst case* (§18.5), the pairs cost about 19,700 instructions a frame before and 14,300 after, about 29 a pair: most of it is now the loop over 496 pairs itself. A grid was weighed and not built: at 32 rocks on a field two radii wide, the cells that must hold the widest pair (0.34) take in about a third of the rocks, and its bookkeeping costs about what it saves. On the watch after #86, at Premium's defaults, the update's median is 8 ms in play and 74 ms in *Worst case* (`3240dc0`, 2026-12-14, *(proved)*, §18.3, #136).

### 9.5 Own bullets (premium option)

- A bullet becomes dangerous only after `SELF_ARM` = 0.12 s, because it spawns inside the hull and the shield.
- Swept test against the ship's current position, as in §9.2.
- With the shield active, the bullet is absorbed. Otherwise, if not invulnerable, the ship dies.
- With a 2 R range, a shot from a stationary centred ship returns to the centre (§5.2).

## 10. Shield

Premium only. In Lite there is no shield and contact kills; its menu shows *Auto-shield* off, locked (§16.3).

The shield raises itself and cannot be raised by hand (§10.3), so it is an assist: its setting reads **Auto-shield** and sits under *Auto mode* with the other three (§13; owner, 2026-12-12, #70). Auto mode off means no shield, whatever Auto-shield's own value, which it keeps; `PremiumConfig` folds Auto mode into the shield's duration as into the other assists' fields, so the game sees *Off* then. The property keeps its key, `shield`, so a stored value carries over. On the owner's `epix2pro47mm`, SDK 9.3.0, the shield works with Auto mode on (`67eaadf`, 2026-12-13, *(proved)*, #7).

### 10.1 Settings

| Setting | Values | Default |
|---|---|---|
| Duration (*Auto-shield*) | Off, 1 s, 2 s, Permanent | 2 s |
| Recharge | 2, 4, 8 s | 4 s |
| Bounce | Rigid ship, By mass | By mass |

Recharge applies only to timed shields. Bounce applies whenever the shield exists. Both act only with Auto mode on and Auto-shield not off.

### 10.2 States

```
ready ──trigger──► active ──duration elapsed──► recharging ──recharge elapsed──► ready
Permanent: always active.   Off: never active.
```

A collision while recharging kills. Respawn and a new game reset the shield to ready.

### 10.3 Triggers

The shield triggers itself. Each frame, for every rock not shot in that frame, solve the time t at which the relative motion first reaches the shield contact distance `SHIELD_R` + 0.9·r ([contactTime](#b2-contacttime)). If any t < `SHIELD_LOOKAHEAD` = 0.2 s, activate. The lookahead must be longer than `DT_CLAMP`, or a fast contact can land between two frames before the shield is up. Because the test uses relative velocity, rocks that will pass wide or are moving away do not waste the shield. With self-hit on, armed own bullets are included.

There was a second trigger, both rotate buttons pressed together, until 1.12. In layout B those are DOWN and START, which lock the watch (§6.1), so it was dropped with its setting (#22).

### 10.4 Bounce

Elastic impulse along the contact normal n (from ship to rock), restitution 1:

```
vn = (v_ast − v_ship) · n               only if vn < 0 (closing)
j  = −2·vn / (inv_ast + inv_ship)
v_ast  += j · inv_ast  · n
v_ship −= j · inv_ship · n
then cap both speeds; separate the overlap in proportion to inverse mass
```

| Mode | inv_ast | inv_ship |
|---|---|---|
| Rigid ship | 1 | 0 |
| By mass | 0 (large), 1 (medium), 4 (small) | 1 |

Head-on results for closing speed u, by mass: small rock +1.6u and ship 0.4u; medium both u (normal components swap); large 0 and ship 2u. A ship that cannot move (thrust off, button steering) always behaves as rigid.

### 10.5 Feedback

While active, the shield is a disc of radius `SHIELD_R` in the accent, amber (§15.1), pulsing gently (the simulator's alpha 0.85 + 0.15·sin(18 t), from 0.7 to 1.0, about three times a second; the watch's colour faded to that share where the screen can fade, §15.1), with the ship and its flame drawn over it in black, cut out of it. A timed shield flickers for its last 0.4 s at 0.08 s intervals: in the off phases the disc is dimmed, to 0.35 of its brightness (the simulator's alpha 0.35; `Render.DIMMED`), and in the dim colour on MIP, which cannot fade; the ship stays black on it throughout. While recharging, an arc in the accent, at the ship's pen width, fills clockwise from the top around the ship. Until 1.48 the shield was a pulsing ring in the cyan accent, and the recharge a thin dim arc (owner, 2026-12-14, #115).

## 11. Tilt steering

Premium only.

### 11.1 Control law

Angles are in degrees, relative to the neutral attitude captured when a game starts (nobody holds a watch flat while reading it), when tilt steering is turned on, and again on every press of tilt and tap mode's level button (§6.2, #31, #37): played in a new position, the watch laid on a table say, the ship would otherwise turn or thrust by itself until the next game.

```
band(v, dz, full) = 0 if |v| ≤ dz, else sign(v) · min(1, (|v| − dz)/(full − dz))

turn rate   = band(roll, 4°, 22°)  · N/1.6 steps/s       (accumulated; heading stays quantized)
pitch down  = band(pitch, 5°, 22°) > 0 → v += 0.55 · p · dir · dt
pitch up    = band(pitch, 5°, 22°) < 0 → brake: |v| ← max(0, |v| − 0.9 · |p| · dt), direction kept
                                        fire:  fire(AUTOFIRE) every frame, as a held fire button
```

- Roll sets a turn rate, not a heading. The heading stays on the step table, so aiming matches button mode, and the deadzone stops sensor noise from making the ship creep.
- What pitch up does is the *Nose up* setting, `noseUp` (owner, 2026-12-12, #38). **Brake**, the default: pitch up brakes towards zero and stops there, so the ship can come to a full stop. This solves the inexact-stop problem of quantized kicks. **Fire**: pitch up past the dead zone fires as a held fire button does (§6.4), the first shot at once (or as soon as `AUTOFIRE` = 0.22 s has passed since the last shot of any kind, as for held and continuous fire; a tap waits only `MIN_SHOT`, and auto-shoot its own 0.22 s, §6.4) and then every 0.22 s while it is held, within the bullet limit; the depth of the pitch does not matter. There is no brake then, and the ship slows by drag alone, as with buttons. Pitch down thrusts in both.
- Sensor values pass a low-pass filter with τ = 0.12 s.
- The flame's size scales with thrust (§15.2).
- In tilt and tap mode no button turns or thrusts: the level button levels, the fire button and a tap fire, and the other two buttons do nothing (§6.2, #37).
- The autopilot treats tilt roll outside the deadzone as manual steering (§13).

### 11.2 Sensor on the device

- Register the accelerometer listener when a game starts and unregister it on pause, game over and exit.
- **The listener is too slow to steer by.** Its `:period` is in whole seconds, 1 at least, so it hands over a second of samples at a time (the SDK's `Sensor.registerSensorDataListener`). Shake detection uses it; tilt polls `Sensor.getInfo().accel` in every frame. The listener stays registered for tilt too, since some devices leave the accelerometer off without one. How often `getInfo()` has a new sample is **still open**: the 0.1.0 watch run logged no accelerometer samples (#84). If it is much below 20 Hz, tilt steering needs rethinking.
- Derive roll and pitch from the gravity vector, each against the other two axes so that neither depends on which way z points: roll = atan2(a_x, √(a_y² + a_z²)), pitch = atan2(a_y, √(a_x² + a_z²)). The watch's x runs across the face and grows as 3 o'clock goes down; y runs along it. The textbook roll = atan2(a_y, a_z), pitch = atan2(−a_x, …) that the design first took turned the ship on pitch and thrust on a right roll (owner's `epix2pro47mm`, firmware 28.08, Connect IQ 6.0.4, 2026-12-12 *(proved)*; #30). So tilting right (3 o'clock down) turns right, and tipping 12 o'clock away from you thrusts, toward you brakes or fires (*Nose up*, §11.1). That y grows as 12 o'clock goes down was inferred from right-handed axes with z out of the face, whether the sensor reports gravity or the force against it, and the watch confirms it: tipping 12 o'clock away from the player thrusts (owner's `epix2pro47mm`, SDK 9.3.0, build `67eaadf`, 2026-12-13, *(proved)*; #7). Taken this way, an angle folds back past a vertical face: from a neutral attitude with the face steeper than about 70°, braking past vertical would fade. The viewing angle keeps play far from that (next bullet).
- Viewing angle limits useful tilt. Full effect at 22° keeps the screen readable.

## 12. Shake to restart

Premium only. Shaking the watch restarts the current wave with a new random layout.

### 12.1 Detection

Input: lateral acceleration at 25 Hz with gravity removed (high-pass, for example the sample minus a low-pass with τ ≈ 0.5 s).

```
Count alternating peaks: samples with |a| ≥ 1.5 g whose sign differs from the previous such sample.
Shake = 3 alternating peaks (2 reversals) within 0.8 s.
After a shake, ignore further shakes for 2 s.
```

Counting alternating peaks, not peak force, is what separates a shake from a hard flick: a flick can peak at 2.4 g but gives one peak above the threshold.

### 12.2 Restart semantics

- Clear rocks, bullets and particles. Recentre the ship with zero velocity.
- Restore the score to `waveScore`, so reshuffling cannot farm points.
- Lives lost during the wave stay lost.
- Respawn the same wave number at the same speedMul with new random spawn points.
- 1.5 s of invulnerability.
- Ignored on the title screen, in menus and while the ship is exploding. The listener tells of a shake up to a second late (§11.2), so one that arrives within a second of the respawn is ignored too.

### 12.3 Device notes

- The listener must run in button mode too while shake is enabled, and stop on pause.
- In tilt mode the shake jolts the tilt reading. Freeze tilt input from the first jolt (a sample more than 0.8 g away from 1 g) until 0.4 s after the last: the detector itself decides up to a second late, when its batch arrives.
- The shake is looked for along both axes of the watch's face, with one refractory period for the two.
- Check that shaking does not also trigger firmware wrist gestures, and log real shake and play samples in M0 to tune the thresholds. **Still open:** the 0.1.0 watch run logged no samples (#84), so the thresholds are the design's.

## 13. Autopilot

Premium only. Four independent assists, auto-shoot, auto-rotate, auto-thrust and auto-shield (§10), which act only while **Auto mode** is on; while it is off, each keeps its own setting (owner, 2026-12-12, #56). Out of the box Auto mode is on, Auto-shield 2 s and the other three off, so Premium plays with the shield alone, as it did before the shield joined the assists (owner, 2026-12-12, #70; from 1.27 to 1.31 Auto mode was off by default, with the shield outside it). `PremiumConfig` folds Auto mode into each assist's field, so the autopilot sees an assist on, and the shield a duration, only when both are. This section covers the three that steer and fire; the shield is §10. Each steps aside while the player steers manually (a rotate button held, tilt roll outside the deadzone, or a drag turning the ship in Touch mode, §6.6). They are separate settings on purpose: auto-rotate turns toward a threat to shoot it, and from that heading a kick would close the gap, so auto-thrust holds back. Combined, auto-rotate effectively decides what auto-thrust can do.

### 13.1 Auto-shoot

Each frame, if at least `AUTOFIRE` has passed since the last auto-shot and fewer than 4 bullets are in flight (the player's shots do not count towards this 0.22 s, §6.4):

1. Simulate a bullet fired now along the heading, including the ship's velocity, with lifetime range/`BULLET_V`.
2. For each rock, find the closest approach of that bullet within its lifetime ([predictHit](#b3-predicthit)). It counts if the gap is within 0.85·r + `BULLET_R`.
3. Skip rocks that a bullet already in flight is predicted to hit.
4. Fire at the first remaining match, if at least `MIN_SHOT` = 0.08 s has passed since the last shot of any kind, as a press does (§6.4). Only a shot that leaves starts the auto-shot's 0.22 s again; one held back is tried again the next frame.

### 13.2 Auto-rotate

1. Pick the rock with the earliest hull contact within 2.5 s (contact distance `SHIP_R` + 0.9·r + 0.03).
2. Solve the lead angle |p + u·t| = B·t for the earliest positive t, where p and u are the rock's position and velocity relative to the ship and B = `BULLET_V` ([aimSolution](#b4-aimsolution)).
3. Round to the nearest heading step and turn toward it the short way round, at the same rate as a held rotate button. Turning at manual speed keeps the assist from playing the game for you.

### 13.3 Auto-thrust

Only when the ship can move, the shield is not active, and more than 0.35 s have passed since the last automatic kick:

1. Find the rock with the earliest hull contact within 0.9 s (margin 0.02).
2. Compare the closest-approach gap over the next 2 s with the current velocity and with one forward kick added ([missDistance](#b5-missdistance)).
3. Kick only if the gap widens by more than 0.01 R. The ship can only kick forward, so this is the whole decision. The kick's flame is the player's, red (§15.2); until 1.48 it was orange, so that the assist showed (owner, 2026-12-14, #115).

## 14. Game states and flow

```
            START or tap                   all lives lost
 Title ─────────────────────► Play ◄──► Dying ───────────► Over
   ▲                          │  ▲  respawn after 1.6 s      │
   │ BACK (not consumed,      │  │                           │ START or tap → Play
   │ app exits)        hold UP│  │Resume or BACK             │ BACK → exit
   │                          ▼  │                           │
   └──────────────────────── Menu ── Quit → exit ◄───────────┘
```

Title and Over have a menu of their own, which the diagram leaves out: hold UP for *Settings*, *About* and *Quit*; BACK goes back to the screen it came from (#46). On a round touch watch with two buttons, BACK is held for the menu, everywhere, and on the title and game-over screens a short BACK leaves at its release (§6.7).

| State | Behaviour |
|---|---|
| Title | Demo rocks drift. START or tap starts a game. Long-press UP opens the menu, and starts no game. BACK is not consumed, so the app exits. Shows the build (LITE, PREMIUM, or DEV with the switch's current edition). |
| Play | Full input and simulation. Long-press UP opens the menu. |
| Dying | 1.6 s explosion. Rocks keep moving. Inputs are ignored. Then respawn at the centre with 2.5 s of invulnerability (the ship blinks), or go to Over. |
| Over | Shows the score and the high score. START or tap plays again, long-press UP opens the menu, BACK exits. |
| Menu | Menu2 pushed over the game; the timer is stopped. In play, the pause menu, titled *Paused*: Resume, Restart, Settings, About, Quit, in every build (the development build's rows before Quit; *About* since #67, owner, 2026-12-12). BACK resumes. On the title and game-over screens, where START starts a game, titled with the app's name (*Rockits*, *Rockits Premium*): Settings, About, Quit (owner, 2026-12-12, #46); BACK goes back to that screen. One `PauseMenu`, whose rows follow whether a game is in progress. *About* is in this menu on every screen and nowhere else: it is not a setting, so it is not in the Settings menu (#67). |

- A new game: score 0, 3 lives, wave 0, ship at the centre heading up, 1.5 s invulnerability.
- Scoring: 20, 50 and 100 points for large, medium and small rocks shot by the player. Collision splits score nothing.
- High score: stored with `Application.Storage` under its own key, per app. A game counts however it ends: the last life lost, Restart, or the app left; once, as it ends, so only a game in progress is counted. Lite, Premium and the development build are separate apps, so each keeps its own.
- Resetting the high score (owner, 2026-12-12, #40): *Reset best score* on the watch's Settings menu, in every edition, Lite included, asks *Reset the best score?* (a `WatchUi.Confirmation`); yes starts the best over all games again, and no leaves it. The game in progress is not reset: from the pause menu, on yes that game's score becomes the best, stored and in the game, so that it is 0 only when the game has none yet, and it rises as the game goes on, as for any record (owner, 2026-12-12). With no game in progress, from the title or game-over screen's menu (#46), yes makes the best 0: the game over was counted as it ended and does not come back as the best, at the next game or when the app is left (only a game in progress is counted). The row shows the record as it stands, the game's score once it beats the stored best, the stored best with no game in progress. A shake's roll-back of the score (§12.2) can leave the best above the score the game ends with, the peak the reset stored; no more can be gained that way. The phone has no such row: the high score is in the app's storage on the watch, which the phone's settings do not reach.
- Quit pops the root view, which exits the app.

## 15. Rendering

### 15.1 Style

Vector lines on black, the ship and the shield filled. Line width W/190 on AMOLED (about 2.4 px at 454) and 2 px on MIP. Enable `Dc.setAntiAlias(true)` where available (API 3.2.0 and later). The glow in the simulator is not reproducible on the device; do not try.

| Element | AMOLED | MIP |
|---|---|---|
| Rocks | #E6EFFF | white |
| Ship | white | white (cyan until 1.50) |
| Flame, every kick and tilt | #FF5A4A | red (#FF0000) |
| Bullets | white | yellow |
| HUD text | #C9D4E0 | white |
| Dim text, spare lives | #7D8A99 | grey (#AAAAAA) |
| Accent: the banners (ROCKITS, WAVE n, GAME OVER), the shield up and its recharge arc, the simulator's menu highlight | #FFB24A | orange (#FFAA00) |
| The ship cut out of the shield | black | black |

The accent is amber since 1.48, the shield's colour, one token for all that uses it; it was cyan (#79E2EE, MIP #00FFFF) and the autopilot's flame had the amber as a colour of its own, `autoFlame` (owner, 2026-12-14, #115). The watch's own menus (`Menu2`) are the system's, in its colours. The palette is a `jsonData` resource: the AMOLED one in `resources/`, the MIP one in `resources-mip/`, selected per product at build time by the generated block in `monkey.jungle` (§3.2). The 8-bit MIP screens snap every channel to `00 55 AA FF`, so the MIP column uses only those values.

### 15.2 Shapes

- **Ship:** a space shuttle seen from above, filled in the ship's colour (`fillPolygon`, owner, 2026-12-14, #115; an outline from 1.6 to 1.47, owner, 2026-12-11): a slim body and swept wings, ending with the tail on one flat line, the polygon in [Appendix A.2](#a2-ship). The body is no slimmer because the hull is only some 25 pixels wide, 17 on the smaller MIP screens, and its two sides would run together. Whatever the shape, keep it within the hull circle `SHIP_R` and keep the nose at 1.2·`SHIP_R`, so collisions and bullet spawning are unaffected. The spare-lives icons use the same shape, filled in the dim colour. With the shield up, the ship is drawn in black over its disc (§10.5).
- **Launcher icon and store covers:** the hull of [Appendix A.2](#a2-ship), filled white, nose up and centred on black, its flame one dot in the flame's red (#FF5A4A) on the ship's axis; nothing else (owner, 2026-12-14, #114, the mock-up's G2). In a square of 100 units: the hull's radius 24, its centre at (50, 47), a 0.8 round-joined stroke round the fill; the dot of radius 5.2, 1.17 hull radii behind the centre. Premium's icon and cover add the family's gold star in the top right corner, whose black disc rounds off the hull's right shoulder by a pixel or two at the cover's size. `tools/launcher_icon.py` draws them all (`make icons`), the store covers at 500 × 500. The game's ship is the same since 0.2.0 (#115): filled, with the same dot for its flame; in 0.1.1 only the icon filled it. In 0.1.0 the icon was the outline ship turned to the right, with its flame and two seeded rocks.
- **Flame:** a dot on the ship's axis, behind the flat back, as the launcher icon has it (owner, 2026-12-14, #115): centred 1.17 hull radii behind the ship's centre (`ShipShape.FLAME_AT`), of radius 0.27 hull radii (`ShipShape.FLAME_R`) times a flicker k from 0.85 to 1.0, times (0.75 + 0.45·thrust) when driven by tilt, and 1.5 px at least. At its largest, under tilt's full thrust (a factor of 1.2, radius 0.324), it reaches from 0.846 to 1.494 hull radii, clear of the back at 0.67 and within the shield's disc (`SHIELD_R` is 1.58 hull radii), which cuts it out in black. **Red always** (`flame`): the player's kick, tilt's thrust and the autopilot's kick alike; until 1.48 the autopilot's was orange, so that the assist showed (owner, 2026-12-11). From 1.37 to 1.47 the flame was a thick line along the axis, a filled bar 0.4 wide, from 0.95 or further behind the centre and 0.8 to 1.0 long, which the owner saw on the `epix2pro47mm` (SDK 9.3.0, `67eaadf`, 2026-12-13, *(proved)*, #7); before #79 it was a 2 px line across the back, barely seen on the watch.
- **Bullets:** filled circles of radius max(1.5 px, `BULLET_R`·s).
- **Particles:** small squares fading over 0.3 to 1.0 s. Bursts: 5 + 2·size per rock destroyed, 18 for the ship, 3 for each shield or bullet impact.

### 15.3 HUD

| Item | Position | Size |
|---|---|---|
| Score | centred, y = 0.13·W | 0.085·W |
| Spare lives (ship icons) | centred row at y = 0.88·W, spacing 0.06·W | 0.022·W |
| "WAVE n" | centre + 0.2·W | 0.06·W |
| Title ("ROCKITS"), build label above, prompt below | centred | see simulator for positions |

Spare lives show lives − 1 while playing, because the ship on screen is one of them.

### 15.4 Feedback

Vibration via `Attention.vibrate`: a short pulse (about 20 ms) per kick, a longer one (about 160 ms) when the ship is hit.

### 15.5 Originality

Copyright protects a game's expression (its artwork, animation, sounds and overall look), not its idea or rules. In *Atari v. Amusement World* (1981), a rock-shooting game sharing 22 similarities with *Asteroids*, including three rock sizes, splitting and the ship controls, was found not to infringe. In *Tetris Holding v. Xio Interactive* (2012), a clone with the same rules but a copied visual design was found to infringe. Risk grows as copied visual choices accumulate, so this section is a requirement, not a preference. The name *Asteroids* is a separate matter: it is an Atari trademark.

**Free to use** (ideas and rules): rotating ship, shooting, thrust, three rock sizes, splitting into two, screen wrap, lives, waves, scoring by size.

**Must be original:**

| Element | Requirement |
|---|---|
| Product name and title treatment | No "Asteroids" in the name, on-screen title, icon or store title. |
| Ship silhouette | Our own design, not the notched triangle (§15.2). Record the final polygon in Appendix A. |
| Flame | Our own shape, matched to the new ship. |
| App icon and store artwork | Our own, built from the game's own shapes, never from the original. |
| HUD | Our own layout (§15.3). Use device fonts or our own; do not imitate the original's score font. |
| Colour | Keep the palettes in §15.1. |

**Already original, keep as is:** rock outlines generated from each rock's own seed (§8.2), never a fixed set of shapes; antipodal wrap on a round screen; kick thrust; the shield; tilt steering; the autopilot; shake to restart.

**Must not use:** the original's sound effects or recreations of them; its flying-saucer enemies (any future enemy gets its own design); its fixed rock outlines; its screenshots, artwork or logo anywhere, store listing included.

**Store description:** describing the genre, for example "a rock-shooting arcade game for your wrist", is fine. Do not present the app as *Asteroids* or as a version of it.

**Review gate before M2:** put screenshots of the title screen, gameplay and icon side by side with the original and check each row of the tables above. Record the outcome in the repository. This is general guidance, not legal advice; a short review by an IP lawyer before the commercial release is recommended.

**The gate's outcome: passed, 2026-12-12 (#10).** Checked on captures of the real app, Lite and Premium on `epix2pro47mm` (`make graphics`, the store gallery in `store/<edition>/graphics/`: play, a later wave, the title and game over, and Premium's shield and autopilot flame), the launcher icon at 60 and 40 px and enlarged, the store covers, and the store texts. The original was compared from its well-known look (a notched triangle ship, four fixed rock outlines, two saucers, a two-note heartbeat, the score in its own vector digits at the top left with the lives under it), not from its screenshots, which this repository does not hold (above). Row by row:

| Element | Found |
|---|---|
| Name and title treatment | *Rockits*; the title screen's ROCKITS in the device font, in the accent colour, with the build label above. No "Asteroids" in any name, string, icon, store title or store text. The browser simulator's labels say *Rocks* too (*Rocks*, *Rock against rock*, *More rocks*). Internal identifiers, which no player sees, say *rock* too, the word's abbreviation included: the property keys `rocks` and `rockHits` (the *Rocks* and *Rock against rock* settings), the string ids `SettingRocks`, `SettingRockHits` and `RockHits*`, the simulator's setting keys, `G.rocks` and function names (`makeRock`, `splitRock`, `capRock`, `rockCollisions`), and the tests and `tools/make-golden.py` with them (owner, 2026-12-13, #102; nothing had shipped, so no stored setting was lost) |
| Ship silhouette | The shuttle outline of A.2, not a notched triangle; the spare-lives icons are the same outline (since #115, 0.2.0, both filled) |
| Flame | A thick line along the axis behind the flat back, red, orange for the autopilot; not a V or a triangle (#79; it was a straight line across the back when the gate passed; since #115, 0.2.0, a red dot behind the back, as the icon's) |
| Rock outlines | Eleven vertices per rock from its seed (8.2): every capture shows a different set of irregular outlines, no fixed shapes |
| Sounds | None: the game has no sound, only vibration (1.2, 15.4) |
| Saucers | None; the game has no enemy |
| App icon, covers, store artwork | Drawn from our ship outline and two seeded rocks (`tools/launcher_icon.py`), Premium's icon and cover with the family's gold star (since #114, 2026-12-14: our ship's hull alone, filled, with a red dot for its flame, §15.2); the gallery is captures of the game, and the hero those captures on five watches the family's hero generator draws (`ghg`, an image model's picture of the watches alone, since #113, 2026-12-14). Nothing of the original's artwork, screenshots or logo |
| HUD and fonts | Device fonts only. The score centred at the top, the spare lives in a centred row at the bottom, WAVE n below the centre: not the original's layout or digits |
| Colour | The palettes of 15.1: near-white rocks, a white ship, a cyan accent, a red or orange flame, on black (since #115, 0.2.0: an amber accent and shield, a red flame) |
| Store description | Describes the genre ("a rock-shooting arcade game"); never presents the game as the original or as a version of it |

One rule matches the original exactly: 20, 50 and 100 points for large, medium and small rocks (14). Scoring by size is a rule, free to use (above); it is noted so that the owner knows. The recommended lawyer's review has not been made.

## 16. Settings

Every setting is Premium's. Lite has none of its own, but shows Premium's in its on-watch menu as inert rows (§16.3). The infrastructure follows the playbook (`reference/settings.md`) and is built once, in M3, before the first Premium feature.

### 16.1 Properties

Store each setting as an integer list property. Premium's property table is `premium/resources-base/properties/properties.xml`, which joins Lite's `resources/properties/properties.xml`; Lite's declares only the `settingsSchema` marker, since a table with no property crashes `Properties.getValue` uncatchably. The phone settings screen is `premium/resources-base/settings/settings.xml`, so only Premium has one. The on-watch Settings menu edits the same properties. Read them at start through `PropertyUtils` and again in `onSettingsChanged()`. A value set on the watch is saved at `onStop()`, not at `setValue()`.

This table is the schema. `tools/check-settings.py` reads it and holds the property table, the phone screen (order, names, number of entries) and the menu's rows and Lite's locks to it, so keep its columns and its order.

| Key | Values (first is index 0) | Default | Depends on |
|---|---|---|---|
| steer | buttons, tilt and tap, touch | buttons | the control mode; tilt and tap not offered without accelerometer, touch without a touch screen, the row hidden with neither; a touch screen turned off offers both still, read *Tilt and press* and *Touch (disabled)* on the watch (§6.6); buttons not offered on a two-button watch, where it plays touch (§6.7) |
| layout | A, B, C, D | A | steer = buttons |
| aUp | turn left, turn right, thrust, fire | turn left | layout A's UP; a layout's four buttons have the four actions, one each (§6.2) |
| aStart | turn left, turn right, thrust, fire | turn right | layout A's START |
| aDown | turn left, turn right, thrust, fire | fire | layout A's DOWN |
| aBack | turn left, turn right, thrust, fire | thrust | layout A's BACK |
| aReset | keep, reset | keep | resets layout A to its default; back to keep once done; the phone's only |
| bUp | turn left, turn right, thrust, fire | thrust | layout B's UP |
| bStart | turn left, turn right, thrust, fire | turn right | layout B's START |
| bDown | turn left, turn right, thrust, fire | turn left | layout B's DOWN |
| bBack | turn left, turn right, thrust, fire | fire | layout B's BACK |
| bReset | keep, reset | keep | resets layout B to its default; back to keep once done; the phone's only |
| cUp | turn left, turn right, thrust, fire | thrust | layout C's UP |
| cStart | turn left, turn right, thrust, fire | fire | layout C's START |
| cDown | turn left, turn right, thrust, fire | turn left | layout C's DOWN |
| cBack | turn left, turn right, thrust, fire | turn right | layout C's BACK |
| cReset | keep, reset | keep | resets layout C to its default; back to keep once done; the phone's only |
| dUp | turn left, turn right, thrust, fire | turn right | layout D's UP |
| dStart | turn left, turn right, thrust, fire | fire | layout D's START |
| dDown | turn left, turn right, thrust, fire | turn left | layout D's DOWN |
| dBack | turn left, turn right, thrust, fire | thrust | layout D's BACK |
| dReset | keep, reset | keep | resets layout D to its default; back to keep once done; the phone's only |
| tiltLevel | UP, START, DOWN, BACK | START | steer = tilt and tap; never the fire button's: a choice of it swaps the two; fixed at BACK on a two-button watch (§6.7) |
| tiltFire | UP, START, DOWN, BACK | DOWN | steer = tilt and tap; never the level button's: a choice of it swaps the two; hold for autofire, not on UP; fixed at START on a two-button watch (§6.7) |
| noseUp | brake, fire | brake | steer = tilt and tap; what pitching the nose up does (§11.1) |
| thrust | off, kick | kick | hidden on the watch in tilt and tap mode |
| kickTiming | release, press | release | thrust = kick; the kick on UP; hidden on the watch in tilt and tap mode |
| headings | 16, 32, 64 | 32 | |
| shake | off, on | on | hidden without accelerometer |
| fireMode | single, continuous | single | the fire button: a shot a press, or a press switches continuous fire on and the next off (§6.4); never hidden |
| range | 0.5, 1, 1.5, 2 R | 1.5 | read `0.5 × radius` to `2 × radius` |
| selfShoot | off, on | off | |
| autoMode | off, on | on | the four assists act only with it on |
| autoShoot | off, on | off | autoMode on, else hidden on the watch |
| autoRotate | off, on | off | autoMode on, else hidden on the watch |
| autoThrust | off, on | off | autoMode on, else hidden on the watch; ship can move |
| shield | off, 1 s, 2 s, permanent | 2 s | *Auto-shield*; autoMode on, else no shield and hidden on the watch |
| recharge | 2, 4, 8 s | 4 s | a timed shield (autoMode on, shield 1 s or 2 s), else hidden on the watch |
| bounce | rigid, mass | mass | a shield (autoMode on, shield not off), else hidden on the watch |
| rocks | on, off | on | |
| rockHits | pass, bounce, split | bounce | rocks on |
| difficulty | count, speed | speed | |
| drag | none, light, arcade | arcade | ship can move |

### 16.2 Applying changes

- Changing the heading count remaps the current heading: h ← round(h·N_new/N_old) mod N_new.
- Changing the shield settings, Auto mode among them, resets the shield to ready.
- Turning rocks off clears the field and stops waves. Turning them back on starts a wave after 0.5 s.
- When the ship can no longer move (thrust off and button steering), zero its velocity and recentre it.

### 16.3 The on-watch menu in each edition

The playbook's rule (owner, 2026-12-08, `reference/editions.md`, *Three builds*): Lite and Premium have the same on-watch Settings menu, and in Lite the items only Premium offers are there too, as a teaser.

- `source/SettingsMenu.mc` is shared. It opens from *Settings* in the menu a long UP gives, in play and on the title and game-over screens (§14, #46). It is a `Menu2` with one `MenuItem` per row of §16.1 that the watch shows, the current value as the sub-label, and select stepping to the next value, except on a row whose choice takes from a sibling, where select opens a picker (below, #76); *Control mode* steps in every edition, onto modes it shows and does not take (below, #150). The value and label lists sit next to each other, in `settings.xml`'s order.
- In Lite, every setting's row is locked (*Reset best score* stays live): a plain `MenuItem` whose value line reads, for example, `32 · Premium`, showing Premium's default. Select does nothing, and on a layout's button or the level or fire button opens no picker; on *Control mode* it steps, storing nothing (below, #150). *Auto mode* reads `On · Premium`, Premium's default, so that the four assists show below it as a teaser, each `Off · Premium` (owner, 2026-12-12, #56, #70). *Auto-shield* is the one row that shows another value than Premium's default: `Off · Premium`, as Lite plays, so its recharge and bounce are hidden (`SettingsMenu.liteValueOf`). Not an `IconMenuItem` with a star and not a `CustomMenu`: both were tried in Heartrate Time and failed on the watch (`reference/settings.md`, *Lite's menu with Premium's settings*).
- Rows are made by one function of (key, current settings, premium), so one test suite checks Lite's locked rows and Premium's live ones in any build. A test asserts that select on a locked row never writes a property.
- Rows that need the accelerometer are left out on products without it (§3.1).
- Rows that cannot act are hidden, and come back in their place when they can (owner, 2026-12-12, #56): the four assists, *Auto-shield* among them, while *Auto mode* is off, *Shield recharge* and *Shield bounce* while there is no shield (*Auto mode* or *Auto-shield* off), *Shield recharge* also while the shield is permanent, which never recharges, and *Thrust* and *Kick fires* in tilt and tap mode, where the ship thrusts by pitch. Until 1.26 no row came or went, since `Menu2` cannot dim a row and rows that come and go move the others. The owner prefers a shorter menu to rows that do nothing, and for these rows the move does no harm: each follows the row that governs it, so select on that row changes only the rows below it, and the rows above and the focus stay where they were. `Menu2` has no insert, so the open main list remakes its rows in place from the first that differs (`updateItem`) and adds or deletes rows at its end, rather than being replaced by a new menu; a change from the phone reaches it the same way (`SettingsMenu.refresh`). Every other row whose *Depends on* is not met (auto-thrust and drag when the ship cannot move, *Kick fires* with thrust off, *Rock against rock* with rocks off) stays live and has no effect until it is.
- The controls are submenus, one per control mode (§6.2; owner, 2026-12-12, #37):

  ```
  Control mode: Buttons | Tilt and tap | Touch
  Buttons ▸                          (in buttons and Touch mode)
    Button layout: A | B | C | D
    Customise layout <current> ▸
      UP, START, DOWN, BACK ▸        (a picker: Turn left | Turn right | Thrust | Fire)
      Reset to defaults              (one press)
  Tilt and tap ▸                     (in tilt and tap mode, in the same place)
    Nose up: Brake | Fire
    Level button ▸                   (a picker: UP | START | DOWN | BACK)
    Fire button ▸                    (a picker: UP | START | DOWN | BACK)
  the other settings, then Reset best score
  ```

  On a round touch watch with two buttons (§6.7) *Control mode* offers *Touch* and *Tilt and tap*, no *Buttons*, and reads *Touch* for a *Buttons* set on the phone; Touch has no submenu there, its two buttons being fixed, and tilt and tap's submenu has *Nose up* alone, its buttons fixed, START firing and BACK levelling (owner, 2026-12-14). Lite shows *Touch* there, its own mode, with no submenu, and steps to *Tilt and tap · Premium* (#150). The phone's list there has its own *Control mode*, an overlay (§6.7).

  The mode's submenu row follows *Control mode* at once and stays in its place, so no other row moves. In Touch mode it is *Buttons* with the layout's rows, the buttons keeping their layout there (§6.6): no row hides that buttons mode shows, and the tilt rows are in the submenu that is not shown. *Control mode* offers tilt and tap only with the accelerometer and Touch only with a touch screen (§3.1), whether its touch is turned off or not, the two read *Tilt and press* and *Touch (disabled)* in Premium while it is (§6.6, #148), and a mode the watch cannot play, set on the phone, reads *Buttons* there, the mode the game plays (`SettingsMenu.playedMode`); Lite shows it *Buttons*, its own mode, unmarked (#150). *Customise layout* names the current layout and opens its buttons. Select on a button opens its picker (below), and the action picked swaps: the button that had it takes the one it gave up (#65), so the layout keeps each action on one button, and the rows of both buttons show their new values at once, refreshed in place. *Reset to defaults* puts that layout's four buttons back to their defaults at once. Select on the level or fire button opens its picker too, and when the button picked is the other's, the other takes the one it gave up (#69), both rows showing it at once. In a submenu a row's name is short (*UP*, *Nose up*, *Level button*); the phone's say whose they are (*Layout A: UP*, *Tilt: nose up*, *Tilt: level button*). Lite shows the same tree, its rows locked and *Reset to defaults* marked *Premium*, in buttons mode with layout A.
- **The picker** (owner, 2026-12-12, #76). A row whose choice takes from a sibling, a layout's four buttons and the level and fire buttons, does not step on select: a step to the action wanted would swap at every action passed on the way, scrambling the layout's other buttons. Select pushes a picker over the submenu (`ChoicePickerView`): a `Menu2` titled with the row's name (*UP*, *Level button*), an item per choice in the values' order, the focus on the row's own. Under each choice is where it is now, in the fewest words the watch's small font needs: for a layout's button, the button of that layout that has the action now, *Now on DOWN*, and the row's own *This button*; for the level or fire button, what that button does now, *Fire button*, *Level button* or *Nothing*, and the row's own *This one*. Scrolling changes nothing. START on a choice applies it (`SettingsMenu.choose`), one swap with the row that had it, as the settings' rule has it (#65, #69), stores it and applies it as a step does (`App.onSettingsChanged`), then goes back to the submenu with the focus on the row just set and both swapped rows showing their new values. START on the row's own choice changes nothing, and goes back. BACK goes back with nothing changed. The row's setting is written before the peer's, so that a write that fails leaves nothing changed, and should the peer's fail after it the row's is put back: the two never share a value; a step writes in the same order. A change from the phone while a picker is open shows in it at once, as in the open menu (`SettingsMenu.refresh`). Every other row is independent of its siblings, so it keeps stepping on select. In Lite these rows are locked as every other: select opens no picker. The phone's list is unchanged. The button-action picker, a layout's buttons, works on the owner's `epix2pro47mm`, SDK 9.3.0 (`67eaadf`, 2026-12-13, *(proved)*, #7), the owner's overall check; the level and fire buttons' picker and Lite's locked rows were not separately confirmed (#84).
- **Control mode's step** (owner, 2026-12-28, #150). Select on *Control mode* steps to the next mode the watch's hardware can play (`SettingsMenu.choicesOf`: no Buttons on a two-button watch, no Touch on the six products without a touch screen, no tilt and tap without the accelerometer, which is Premium's, Lite's `hasAccelerometer` being `true` since every listed product has one, §3.1), including those the edition or the watch's touch keeps from playing as they are, marked (`SettingsMenu.available`, `subLabel`): in Lite every mode but its own, Buttons on five buttons and Touch on two, in Lite's locked words, *Tilt and tap · Premium*, *Touch · Premium*, its own unmarked and never *disabled*; in Premium, with the watch's touch off (§6.6), Touch alone, *Touch (disabled)*, *Tilt and press* being an ordinary choice. A mode the edition plays is taken and stored, as any step. A marked one is shown in the row for `SHOW_MS` = 3 s and never stored (`SettingsMenu.showing`): then the row reads the mode it has again, the menu asking to be drawn again, a timer's callback being no input after which the watch would draw it (the row reverts by itself, hands off: owner's `epix2pro47mm`, SDK 9.3.1, `0d08584`, 2026-12-29, *(proved)*, watch check 8, #150; `SettingsMenu.revert`, `redraw`, `WatchUi.requestUpdate`; one `Timer.Timer` stopped and started again, stopped as the menu hides and as select on another row, while a mode shows, changes or covers the list, `SettingsMenuDelegate.onSelect`; `ModeShowTimer` wraps it, so that a test records its starts and stops and calls its callback, the watch's timer untouched in every other build). A select while it shows steps on from the one shown, the 3 s starting again, so a Lite player sees all three; leaving the menu, by BACK or the menu closing or a submenu over it, reverts at once (`SettingsMenuView.onHide`). The callback refreshes only the open menu, so one that comes after the menu went touches nothing. A marked mode shown moves no row; a mode stored adds or removes the rows it governs (Buttons to Tilt and tap removes *Thrust* and *Kick fires*). Lite stores nothing, its one mode it plays being the one it has; the development build switched to Lite neither (`stepMode`). Each step reads the watch's touch again first, as the menu does as it shows (`Touch.refresh`, §6.6, #152), so a player who turned touch on or off with the menu open steps by it as it is: Touch taken once touch is on, shown and not taken once it is off. And while the menu shows it reads touch about once a second, its names following within a second without a step, a mode being shown left to its revert (§6.6, *The open menu's poll*, #154; owner's `epix2pro47mm`, SDK 9.3.1, `ad5b3b8`, 2026-12-29, *(proved)*). The step itself was checked on the watch (owner's `epix2pro47mm`, SDK 9.3.1, `0d08584`, 2026-12-29, *(proved)*): Buttons, *Tilt and tap*, *Touch*, each kept; with touch off *Tilt and press* kept and *Touch (disabled)* reverting by itself after about 3 s; Lite's marked modes reverting; every value on one line. Until this the row stepped through the modes in Premium and was locked in Lite; the picker of 1.59's first draft was replaced before release (owner, 2026-12-28).
- *Fire* (#60) sits with the weapons' rows, before *Shot range* and *Own bullets hit ship*, and is never hidden: it acts in both control modes, on whichever button fires. Lite shows it `Single · Premium`, Premium's default and the way Lite fires.
- *Shot range*'s values read `0.5 × radius`, `1 × radius`, `1.5 × radius` and `2 × radius` on the watch and the phone: R is this document's unit, not a word a player knows (#56).
- *Reset best score* follows the settings, the menu's last row: an action, not a setting of §16.1, so it is in no table and not on the phone. Its sub-label is the best score as it stands, the game in progress's once it beats the stored one (the stored one on the title and game-over screens), *Best 340*, in the game-over screen's words, and it is live in every edition, Lite included (§14).
- The phone's settings are a flat list that cannot hide rows or follow the current layout, so it has every row of §16.1, in its order: control mode, layout, each layout's buttons with its reset, the level and fire buttons, nose up, then the rest. There, too, the assists, *Auto-shield* among them, act only with *Auto mode* on. Where a setting cannot act, a layout's *reset* is a list the player sets to *reset*: the game applies it when it reads the settings, and sets it back to *keep*. Nor can the list swap a layout's buttons: one set to another's action leaves two with it, until the game reads the settings and makes the layout whole, the button changed there keeping its action and the other taking the one left free (§6.2, #65). The level and fire buttons set to one button there are made apart the same way, the one changed there keeping it (§6.2, #69). The watch shows no reset rows; it has *Reset to defaults*.
- Many rows: group them under submenus that match §10 to §13 (Controls, Weapons, Assists, Shield, World) if the flat list is too long on the watch. Decide at the first sideload.

### 16.4 About

A row of the menu a long UP opens, on every screen and in every edition (§14): the fourth in play, after *Settings* (#67), and the second on the title and game-over screens (#46): *About*, sub-label *Build information*. It is not in the Settings menu, being no setting (owner, 2026-12-12, #67; until 1.31 it was that menu's last row too). It pushes a plain `View` with the version, the build commit (seven hex digits, `-dirty` for uncommitted work) and the contact, stamped in at build time by `make`. The playbook's `reference/settings.md`, *An About entry*, has the mechanism, its guards and its traps; copy them.

## 17. Build variants, repositories and gating

### 17.1 Three builds

One codebase, three apps, in the playbook's shape (`reference/editions.md`, *The shape* and *Three builds*). Every build is `monkey.jungle;[tool jungles;]<build>.jungle`, the build's jungle last; `monkey.jungle` names no manifest, so opening it alone fails loudly.

| Build | Command | Jungle | Manifest | Ships |
|---|---|---|---|---|
| Lite | `make build EDITION=lite` | `lite.jungle`: excludes `premium`, `dev` | `manifest.xml` | free store listing |
| Premium | `make build EDITION=premium` | `premium.jungle`: adds `premium/source`, `premium/resources-base`; excludes `lite`, `dev` | `manifest-premium.xml` | paid store listing |
| Development | `make build`, `EDITION=dev` | `dev.jungle`: adds `premium/source`, `dev/source`, `dev/resources-base`; excludes `lite`, `premium` | `manifest-dev.xml` | sideloaded only |

`EDITION ?= dev`, so a slip never builds Premium.

The development build carries both editions with a Lite/Premium switch in its own menu, and the instruments: frame-time distribution and fps, the input-event log (as in the simulator's *Firmware events* panel), the touch probe (§18.3), the accelerometer sample logger, memory. M0's probe app (§18.3) is its first version. `tools/check-store.py` proves no development string reaches a store build, on the release `.prg` files (`make check-store`) and in the signed bundle itself (`make check-bundle`), and no Premium string reaches Lite's.

### 17.2 Seams

Edition-specific behaviour sits behind seams, chosen in one place: the `Edition` module. Each build defines it once:

| File | Annotation | On the path of | `Edition` returns |
|---|---|---|---|
| `source/edition/EditionLite.mc` | `(:lite)` | every build; excluded by Premium and dev | the Lite implementations |
| `premium/source/EditionPremium.mc` | `(:premium)` | Premium, dev; excluded by dev | the Premium implementations |
| `dev/source/EditionDev.mc` | `(:dev)` | dev only | either set, by the switch, at run time |

The Lite implementations live in `source/seams/`, unannotated, because the development build needs them too; Premium's live in `premium/source/`. The shared code calls `Edition`, never an annotation, as the playbook recommends: `Edition.isPremium()` and the seams then reach the development build's switch (§17.7).

With the development build's switch on Lite, the game reads no Premium settings, so the records of what it last read, `layoutsSeen` and `tiltSeen` (§6.2), are not updated: a change made on the phone then is judged against the older record once the switch is back on Premium. Only the development build has the switch, so no player meets it.

| Seam | Lite (`source/seams/`) | Premium (`premium/source/`) |
|---|---|---|
| `Edition.isPremium()` | `false` | `true` |
| Config | constants from Appendix A.9 | `PremiumConfig`, which reads `Application.Properties` (§16.1) |
| Shield | `update` no-op, `isActive` false | §10 |
| Autopilot | `step` no-op | §13 |
| RockPhysics | `collide` no-op (pass through) | §9.4 |
| SelfHit | `check` no-op | §9.5 |
| Motion | no sensor listener; roll and pitch 0; no shake | §11, §12 |
| `Edition.hasAccelerometer()`, `Edition.hasTouchScreen()` | `hasAccelerometer` `true`, so that Lite shows the rows locked; `hasTouchScreen` the touch screen as built (`Layouts.touchScreen`), as Premium's, so that Lite's *Control mode* steps to Touch only where the watch has one (#150) | what the watch has (§3.1): the accelerometer's API, and the touch screen as built (`Layouts.touchScreen`), turned off or not (#148) |
| Settings rows | locked (§16.3) | live |

Whether the watch has two buttons (`Layouts.twoButtons`, §6.7) is no seam: it is the watch's, fixed at build time and the same in every edition, and `Config`, Lite's values, plays Touch there. Nor are whether it has a touch screen (`Layouts.touchScreen`, §3.1) and whether its player turned touch off (`Touch.disabled`, §6.6), the same in every edition. Against 0.3.0, Lite shows nothing new from #148: it plays as before, and its *Control mode* never says disabled (#150). Lite takes one feature with 0.3.1, by the owner's call (2026-12-28), as it took the two-button scheme (§6.7): its *Control mode* row steps, through every mode the watch can play, the ones only Premium plays shown marked for 3 s, and stores nothing (§16.3, #150).

Shared and ungated: the game loop, input bindings, kick thrust, drag, wrap, waves, their cap (§8.4) and speed ramp, ship, bullet and rock collisions, scoring, rendering, the pause menu, the Settings menu shell, About and the high score.

The arrangement fails closed:

| Mistake | Result |
|---|---|
| `premium.jungle` or `dev.jungle` misses an exclusion | two `Edition` modules → redefinition error |
| `premium/source` put on Lite's path | Lite's release PRG changes → `make check-lite` fails |
| Exclusions swapped between jungles | compiles; the `EditionTest` pair fails, because each edition asserts its own `AppName` |
| A manifest id swapped or regenerated | `make check-manifests` fails against the pinned ids |

Do not gate with a `const PREMIUM` flag tested in `if` statements: both paths would still compile into both builds.

### 17.3 Per-build files

| | Lite | Premium | Development |
|---|---|---|---|
| Manifest | `manifest.xml` | `manifest-premium.xml` | `manifest-dev.xml` |
| Application id | pinned | pinned | pinned |
| `AppName` | `resources/` | `premium/resources-base/` | `dev/resources-base/` |
| Properties | the `settingsSchema` marker | + Premium's table | + Premium's table, + the switch |
| Phone settings | none | `settings.xml` | `settings.xml` |
| Permissions | none | `Sensor` if the accelerometer needs it | as Premium |

The three ids live in one place that `make check`, `make export` and CI check every manifest against; a check that reads the expected ids from the manifests themselves cannot catch a swap, which would publish Premium free under Lite's listing. `tools/check-manifests.py` holds the product lists identical and allows only id, version and permissions to differ (as Ferrata Time's allows for its demo app), so the free app asks for no permission it does not use.

### 17.4 CI

CI follows the playbook (`reference/ci.md`), with `build.yml` and `release.yml` copied from the siblings as `copy-kit.md` says, on **GitHub-hosted runners**, which cost nothing on a public repository.

- **Runner.** `runs-on: ubuntu-latest`. The owner's rule: self-hosted runners are for private repositories only. On a public one, anyone's pull request could run code on the machine.
- **Image.** Our tester image, `ghcr.io/wkusnierczyk/connectiq-tester`, pinned by digest with the release tag in a trailing comment, as the playbook's *Shared infrastructure* table gives it. It is private: the jobs need `credentials` and `permissions: packages: read`, and the owner grants this repository read access on the package once, in the package's settings (*Manage Actions access*). A pull request from a fork cannot pull the image, so it runs only the jobs on a bare runner.
- **Triggers.** Pushes to `main` and `dev-*`, and every pull request (`release.md`, *The release branch*).
- **Jobs.** A checks job (`make check`: the manifests, the settings, `docs/how-it-works.md`'s snippets against the code, the product site's simulator in `docs/`, the design's in preview, the tools' tests, the release check's refusals, the help); a build matrix over `EDITION` (`lite`, `premium`, `dev`): one product per `deviceFamily` from `tools/ci-devices.py` (the oldest Connect IQ in each), `make check-mip` and `make check-device-table`, `make check-icons` on the Lite leg (it sizes the icons from the device definitions, which only the image has), and for the store editions `make export` (which compiles every product) and `make check-bundle` on the bundle, as `release.yml` runs them; unit tests per edition in the container, one job each (two simulator sessions in one job hang), on `epix2pro47mm`, and the development build's once more on `vivoactive6`, a watch with two buttons (§6.7); the device gate, `make gate` (§3.3), in a job of its own; `make check-lite` on the Lite leg; the bundle's build stamp checked as `release.yml` checks it.
- **The three traps** (`reference/ci.md`): `actions/checkout` with `lfs: true` and `git-lfs` in the container; `HOME: /root` on the container jobs; no process substitution, and a guard against an empty device list. Read the log of a green run once before trusting the badge.
- **Before pushing:** `make check` and `make test` on the owner's watch only; other products are CI's.

### 17.5 Repository

One **public** repository, `garmin-rockits` (`garmin-asteroids` until 2026-12-11), holds everything: all three builds, tests, tools, CI, store texts, this document and the simulator. This is the playbook's default shape, as in Matrix Time (`reference/editions.md`, *One repo, per-edition jungles*).

- **The Premium source is public.** Anyone with the SDK and a developer key could build and sideload Premium. Accepted: few store users would, and the store keys on the application id, so a copy cannot take over the listing. The MIT licence lets a copy be republished too, under another name (§19).
- **Outside contributions** may arrive as pull requests. Before code from someone else ships in Premium, get their agreement to that, for example through a short contributor licence agreement. Until that exists, do not merge outside code.
- **No secret goes into the repository.** The developer key lives only in the `release` environment (§17.6), never as a repository secret, and never in a file.

### 17.6 Releases

As the playbook's `release.md` says, with nothing specific to this app:

- Every release goes through `dev-<version>`: issues labelled `release:<version>`, one PR per issue, each squash-merged after its independent review and CI; the owner fast-forwards `main`; the tag `v<version>` goes on `main`'s head.
- A `v*` tag is a code release of the repository. Each edition's version is its own manifest's; no manifest is ever ahead of the tag. `CHANGELOG.md` headings read `## X.Y.Z -- YYYY-MM-DD`; `store/<edition>/description.txt` exists for each edition, and `whats-new-<version>.txt` for each edition at the tag's version. `tools/release-notes.py` refuses a tag without them.
- `release.yml` refuses a tag that is not on `main` or that `tools/release-notes.py` refuses (`make check-release VERSION=x.y.z` runs the same check before the tag), builds both bundles in the `release` environment, which holds the developer key and admits only `v*` tags (three API calls, made when the environment is created; `docs/development.md`, *Releases*), checks each bundle's name, build stamp and contents (`make check-bundle`), and drafts the GitHub release. The owner uploads to the store.
- **Lite frozen once Premium exists:** Lite takes defect fixes only; features go to Premium (`reference/editions.md`, *Freezing Lite*). The owner's exceptions so far: the two-button watches' fixed scheme (§6.7, 2026-12-14) and *Control mode*'s step (§17.2, #150, 2026-12-28).

### 17.7 Departures from the playbook

| Playbook | Here | Why |
|---|---|---|
| Watch-face material: always-on, burn-in, font scaler, frozen-clock captures, `garmin-<name>-time` | Not applicable | A device app with system fonts and no always-on scene |
| Edition manifests differ only in id and version | Permissions may differ too (§17.3) | Lite does not read the accelerometer |
| Edition choices by annotation or at run time, case by case | Always through the `Edition` module (§17.2) | One place to read, and the development build's switch reaches every choice |
| The device gate, `tools/check-devices.py --run`: every group of limits, run from the real clock, the needed share found by bisection | `make gate` (`tools/device-gate.sh`, §3.3): one product, the weakest listed, the worst-case scene held, at 75 % of its watchdog and memory, pass or fail, in CI | `check-devices.py` hooks a watch face's `onUpdate`; a game's heaviest frame needs a scene set up, not the clock. One product suffices because the limits are ordered: `fr255` and `fr255s` have the least watchdog (120,000) and memory (512 KB) of every listed product, and the rest share their Connect IQ generation; the shares on the others (30 to 40 %) were found once by bisection (§3.3) |

## 18. Testing and validation

### 18.1 Unit tests

The playbook's rules apply (`reference/testing.md`): the arithmetic lives in pure modules (`source/core/`, `premium/source/`) with `(:test)` functions beside them in `source/tests/` and `premium/source/tests/`; `make test` is gated on the runner's summary line and runs on the owner's watch only in the simulator; CI runs it per edition. Private members are unreachable from a test, so design for testability rather than for encapsulation.

Coverage of the pure core:

- wrap: crossing, margin, no double flip on the next frame
- `segHit`, `contactTime`, `predictHit`, `aimSolution`, `missDistance` (Appendix B)
- impulse: momentum and the head-on Δv table in §10.4; rock against rock, with masses r²
- kick: cap, the no-drag deadband, press-then-undo restores velocity exactly
- drag: frame-rate independence (one 0.1 s step equals two 0.05 s steps)
- speed ramp and `SPEED_CAP` value; the waves' curve, min(wave, cap)
- the waves' cap (§8.4), from fixed figures: at 2 % lost or less the curve goes on, over it the count holds, over 5 % one fewer, never below one; the time lost from the buckets, a few slow frames among many not holding the waves; `Pace.CLAMP` equal to `DT_CLAMP`; *Rocks* off and on deciding nothing; frames off a wave not counted; a restart keeps the count; a new game has no cap
- shake detector: a 5 Hz shake at 2.2 to 3 g passes, a single 2.4 g flick fails, the refractory window holds
- heading remap between 16, 32 and 64 steps
- the edition guards: the `EditionTest` pair; Lite's locked rows never write a property, nor open a picker (§16.3)
- the watch's pickers (§16.3, #76): each choice and where it is now, one swap a choice with the focus back on the row, nothing written by BACK or by the row's own choice, and only the buttons' rows picking

### 18.2 Golden values from the simulator

The watch is tested against the simulator's output, never against its own (playbook `reference/testing.md`, *Golden values from a browser simulator*, Climber Time's `tools/make-golden.py`). `make golden` copies `design/simulator/rockits.html`, appends a probe inside the page's script, runs headless Chrome with `--dump-dom`, reads a JSON `data-` attribute back and writes a `(:test)` Monkey C module of constants.

- Seed both random generators identically (`Rng` on the watch, a seeded replacement for `Math.random` in the probe), so a wave layout reproduces.
- Pin more than positions: sizes, speeds, wave plans, shield states, scores after scripted inputs. A draw that changes only a size never moves a position.
- If the watch and the simulator disagree, this document governs. Fix whichever is wrong, update the simulator in `design/simulator/` and republish it, regenerate the product site's simulator (`make simulator-page`), then regenerate the goldens.

The design's simulator has the watch's touch as a knob, *Touch screen*, *On* or *Turned off* (#148), which takes effect at once, as the watch's switch does while the app runs (#152), the open menu's names too (#154), a mode shown for 3 s left to its revert under the name it was shown with (`chooseSetting` keeps it through the knob), the other modes' radios renamed at once, where the watch's one row has none: turned off, the screen sends nothing, on any screen, *Control mode*'s two modes that use it read *Tilt and press* and *Touch (disabled)* in Premium, and the title and game-over screens show §6.6's notes. Its *Control mode* radios step as the watch's row does (#150): a mode the edition or the touch keeps from playing, in Lite *Tilt and tap · Premium* and *Touch · Premium* (never disabled), in Premium with touch off *Touch (disabled)*, shows checked for 3 s and reverts, stored never; Lite stores nothing.

**Two simulators from one file** (#108). The design's, `design/simulator/rockits.html`, has every layout and knob, the telemetry and the firmware events log; it is not on the product site. The product site's, `docs/simulator.html`, is the same file with its first line's `<html>` made `<html data-preview>`, and the link preview's tags (a description, Open Graph and Twitter, the site's `images/preview.jpg` for the picture; `design/simulator/preview-head.html`, #143) before its `</head>`, which `make simulator-page` writes (`tools/simulator-page.py`) and `make check-simulator` (in `make check`) holds byte for byte, so the two cannot drift. The design's file goes without the tags: it is also the claude.ai artifact, and they name the site's address. In that preview mode the page is for players: the settings the watch has, by its names and values, with the *Auto mode* section first in a red outline, right after the watch at every width, and every assist on at first (the game's own defaults, §16.1, are unchanged); a two-sentence intro, with the keys beside the legend, and, stacked, the legend, the keys and the shake button after the settings (on a touch screen the keys hidden); the Lite and Premium switch after the settings; layout A alone, as *Buttons* with rows *UP*, *START*, *DOWN*, *BACK* and a *Reset to defaults* button; the switch named *Edition*; the bezel labels, the legend and the tilt pad in the settings' words (*Turn left*, *Thrust*, *tip forward*); the title screen's *Hold UP for menu*, as the watch's; the watch's menu answering on the page, *Settings* scrolling to the settings with the game paused, *About* showing the edition on the screen; none of the simulator's own knobs (*Firmware UP events*, *Display*, *Timer*, *Hitboxes*) but the watch, *Your watch*, five buttons or two and touch (§6.7, #44), and its touch, *Touch*, on or off (§6.6, #148), no wrist flick, telemetry or log; plain hints; and nothing saved between visits, so that every visit starts with every assist on. The game's behaviour is the same in both. In both the watch stays in sight while the settings scroll: beside the settings the stage sticks; stacked, on a phone, the watch alone sticks at the top, smaller, and smaller still on a phone on its side. Where the bezel labels do not fit beside the watch (on a phone, and in two columns under about 1010 px) they are hidden; the legend says the same.

### 18.3 Hardware probes

Milestone M0 builds the first version of the development build's instruments (§17.1), which logs, on each of the owner's watches:

1. Every input event with timestamps: press, release, `onKey`, `onMenu`, for each button, short and long presses, and two-button chords.
2. Timer intervals over a minute at 50 ms, idle and with a full redraw.
3. Frame cost: time for 32 rock outlines, the HUD and 4 bullets.
4. Accelerometer samples: axis orientation at known tilts, shaking, flicking, normal wrist play.
5. Backlight behaviour while the app holds it on.
6. Touch in play (#75), with the *Touch probe* row on: every touch event a device app gets during a game, `onSwipe` (direction), `onFlick` (direction, distance, speed, end point), `onDrag` (start, moves, stop, with coordinates; the moves logged at most every 50 ms, all counted), `onTap`, `onHold` and `onRelease` (coordinates), and every meaning the firmware makes of a gesture, `onBack`, `onMenu`, `onSelect`, `onNextPage`, `onPreviousPage`, `onNextMode`, `onPreviousMode`, each with its time, all of them only while the row is on (with it off, `onBack` and `onMenu` alone, as before); a meaning that follows a key's press is the key's and counted apart. The *Touch* page counts them since *Clear figures*, says whether touch is on as the watch reports it (`getTouchEventsConfiguration`, API 5.2.0), and gives the time from a drag's start, the finger landing, to the same touch's first `onSwipe` and first `onBack` (median and worst); the log has those, and the times to the first `onFlick`, `onSelect` and `onNextPage` or `onPreviousPage`, each with its own figures. An answer is timed only from the touch it belongs to: while the finger is down or within 100 ms of its lifting, and within 2 s of its landing, never from an older touch. It is to answer, on the owner's `epix2pro47mm`: which gestures reach the game in play, and whether a swipe to the right arrives as `onBack` (§6.1) and no `onSwipe`; how long after the finger lands a swipe is recognised; whether `onDrag` comes often enough to steer by; and whether swipes and taps are told apart at the speed of play. The owner's script is in `docs/development.md`, *What to find out on the watch*; the results, from the owner's photographs of the *Touch* page and the device log (2026-12-12, `epix2pro47mm`, 20cee5a, SDK 9.3.0), *(proved)*: right swipes 0 of 10 to `onSwipe`, all 10 as `onBack`; left, up and down swipes 12, 10 and 11, each after its page meaning; 21 flicks for the 20 fast swipes; from the finger landing to the swipe 150 ms median, 1,235 ms worst (31 swipes), to a swipe's back 131 ms median; every swipe and swipe's back 6 to 8 ms after the drag's stop; 43 drags with 242 moves, a move every 41 to 44 ms; 5 taps, each `onSelect` then `onTap`; 1 hold of 2. They are in §6.1 and decided the Touch control mode (§6.6).

**The 0.1.0 run** (#7) was on the owner's `epix2pro47mm`, SDK 9.3.0, alone: the fēnix 7X Solar was not run (#84), so every figure here is the epix Pro's. From the development build's logs (2026-12-11, and those read on 2026-12-12), the owner's photographs of *Instruments* (2026-12-12) and the owner's checks on the watch (2026-12-12 and 2026-12-13), *(proved)*:

1. **Input**: in §6.1, *Found on the watch*. `onKey` comes at the release; a long UP's press at once and `onMenu` about 0.6 s after (555 to 622 ms); short UP taps 65 to 200 ms.
2. **Timer intervals**, in ordinary play (build `b4bf216`, 3,335 frames, about 3 minutes, four rocks on screen, #11): median 57 ms, 95th percentile 87 ms, worst 166 ms, against the 50 ms the timer asks. So play runs at about **17.5 frames a second**, about 11.5 at the 95th percentile. The update's median is 8 ms and the draw's 16 ms, each a median of its own, so they do not add up to the median frame's cost. Why the median interval is 7 ms over the timer's 50 was **unconfirmed** in this run: the timer's lateness or the system's scheduling of the redraw may add to it, but not all of a frame's work is timed. The draw figure times `_render.draw` alone, not the *Instruments* page's own text (`Probe.onDrawn`) nor any other work in the callbacks, so the cause was open (#86). Since 1.53 the *Frames* page times the rest as well (§18.5), and the 0.3.0 run below likely answers it: the system's own work after the draw, about 28 ms a frame (*after*), likely presenting the frame, an inference from the timed pieces which assumes an overdue timer fires as soon as the system is free (#136). The first log's 65 ms median (about 15 fps) probably mixed in title-screen frames; the cumulative figures that followed suggest the title and game-over screens, whose text is dear to draw, run at about 10 frames a second, which no photograph has separated yet. The game's speed is right whatever the rate: it steps by the measured interval, up to `DT_CLAMP` (§4.2).
3. **Frame cost**, the same play: update (`onTick`) 8, 24 and 75 ms (median, 95th percentile, worst), draw (`Render.draw`) 16, 29 and 52 ms. The logs that followed are cumulative since *Clear figures*, so they mix the later waves with the rest (#11): over them the update's 95th percentile rose to 34 ms and the draw's to 32. The owner found the game slowing in later waves, which the waves' cap is meant to answer (§8.4). *Worst case*, 32 rocks (§17.1), and a second play run: below, *(proved)* (#11). Memory: 80 of the 763 KB the watch gives the app (§3.3). Battery: 0.3 % in the 3 minutes, about 6 % an hour of play, as in the first log (97.7 % to 96.2 % over a quarter of an hour).
4. **Accelerometer**: the axes, from play: x grows as 3 o'clock goes down (2026-12-12, #30), and tipping 12 o'clock away from the player thrusts, which proves the sign of y (`67eaadf`, 2026-12-13), §11.2. **Still open:** no samples were logged, so the shake's thresholds (§12.1) and how often `getInfo()` has a new sample (§11.2) are unmeasured (#84).
5. **Backlight**: **still open**, whether the screen stays lit through a long game (§4.2, #84).
6. **Touch in play**: above.

Seen on the watch in the same run, each *(proved)* on the owner's `epix2pro47mm`, SDK 9.3.0: a long UP opens the pause menu and the menu answers touch, and layout A (called C then) plays (`cf34a15`, firmware 28.08, 2026-12-12); the button-action picker (§16.3), the thicker flame (§15.2), one rock in wave 1 (§8.3), Auto-shield with Auto mode on (§10), and Touch mode overall with its turn speed (§6.6) (`67eaadf`, 2026-12-13), each as the owner's overall check. Not separately confirmed: the level and fire buttons' picker, Lite's locked rows, today's layout C and Touch mode's single behaviours (#84).

**Frames, play and *Worst case*** (items 2 and 3, a second run; #11): the development build of `67eaadf` at Premium, with its default settings as far as anyone knows (the run's settings were not recorded), on the owner's `epix2pro47mm`, SDK 9.3.0, 2026-12-13, *(proved)*, read from the *Frames* page after *Clear figures*; for both runs the owner was asked to keep *Instruments* off while playing and to switch to *Frames* only to read it (§8.4); in ms, median / 95th percentile / worst:

| | Play, about 2.5 min, 2,593 frames | *Worst case*, about 2 min, 511 frames (32 rocks, 4 shots) |
|---|---|---|
| interval | 57 / 86 / 206 | 250 or more / 250 or more / 586 |
| update (`onTick`) | 10 / 21 / 36 | 168 / 187 / 266 |
| draw (`Render.draw`) | 15 / 21 / 33 | 110 / 121 / 132 |
| waves' cap, when photographed | 8, its maximum; the last wave lost 0.0 % | (the held scene is not a wave) |
| memory | 95 of 763 KB | 95 of 763 KB |

The probe's histogram has a bucket a millisecond up to 249 ms and one for 250 and over (`FrameStats`), so the *Worst case* interval's median and 95th percentile read 250: with update and draw at about 280 ms between them at their medians, a frame takes about that, **about 3.5 fps** (a sum of medians, and the run's length too rough for a closer figure; the system's part after the draw was not timed then, and with the 0.3.0 run's 28 ms it would be nearer 3.3, so read it as 3.5 or fewer), the game at about a third of real time. Play runs at **about 17.5 fps** at the median and 11.6 at the 95th percentile, as on `b4bf216` (item 2), and again with about 25 ms of timed work at the medians, so the gap to the interval stayed unconfirmed (item 2, §8.4) until the run below. From play to 32 rocks the update's median grows about 17 times and the draw's about 7 times; with the rocks in play not recorded, that is consistent with the rock pairs of *Bounce*, Premium's default, dominating the update at many rocks, not shown (§9.4). Memory was 95 KB in this build, against 80 in `b4bf216`; the battery fell 0.3 % in about 3 minutes since *Clear figures*, roughly 6 % an hour from a short run, as in item 3. Published in `docs/performance.md` (§18.5).

**Frames after #86, play and *Worst case*** (items 2 and 3, the 0.3.0 run; #136): the development build of `3240dc0` (`dev-0.3.0` with #86) at Premium, with its default settings, on the owner's `epix2pro47mm`, SDK 9.3.0, 2026-12-14, *(proved)*, read from the owner's photographs of the *Frames* page after *Clear figures*, *Instruments* off while playing; in ms, median / 95th percentile / worst:

| | Play, about 4 min, 4,494 frames | *Worst case*, 2 to 3 min, 969 frames (32 rocks, 4 shots) |
|---|---|---|
| interval | 51 / 78 / 208 | 174 / 238 / 411 |
| update (`onTick`) | 8 / 16 / 73 | 74 / 102 / 142 |
| draw (`Render.draw`) | 13 / 20 / 44 | 73 / 87 / 104 |
| wait | 1 / 9 / 28 | 0 / 14 / 16 |
| own (`Probe.onDrawn`) | 1 / 1 / 80 | 1 / 4 / 104 |
| after | 30 / 42 / 71 | 27 / 36 / 65 |
| waves' cap, when photographed | 8, its maximum; the last wave lost 0.0 % | 8; the last wave lost 0.0 % (the held scene is not a wave) |
| memory | 101 of 763 KB | 101 of 763 KB |
| battery | −0.5 % in 4 min | −0.4 % in 2 min |

Play runs at **about 19.6 fps** at the median, the timer's rate, and 12.8 at the 95th percentile (17.5 and 11.6 on `67eaadf`). *Worst case* runs at **about 5.7 fps** (3.5 or fewer on `67eaadf`, update and draw alone), the game at a little over half of real time; its update's median fell 56 % (168 to 74 ms) and its draw's 34 % (110 to 73 ms). The instruction counts predicted about 95 and 77 ms (§18.5): the draw came out close to the prediction and the update did better, though `67eaadf` predates the new look (#120, #125: `Render.mc`, `ShipShape.mc`, `Palette.mc`), so the comparison mixes builds. *After* is the remainder to the next timer call by construction, so the pieces add up to the interval by bookkeeping (74 + 73 + 0 + 1 + 27 = 175 ms against 174 in *Worst case*). **The untimed part is *after***, about 27 to 30 ms at the median in both runs. In *Worst case* the timer is already overdue when a frame ends, 174 ms against 50, so, if an overdue repeating timer fires as soon as the system is free (not verified), those 27 ms are not the wait for the timer but likely the system's own work after the draw returns, presenting the frame to the 416 px screen. That is an inference from the timed pieces, not a figure the watch gives. So a frame costs the update, the draw and about 28 ms of the system; in play 8 + 13 + 1 + 1 + 28 ≈ 51 ms, against the timer's 50, which leaves almost no slack: about 22 ms of each frame are the game's, and it already uses them (23 at the medians). The worst *own*, 80 and 104 ms, is probably a frame drawn while the *Frames* page was being read, not shown. The battery figures are coarse, the page giving the battery to 0.1 % and the minutes rounded down (the minutes are the wall time since *Clear figures*, menus and the page included: 4 to 5 and 2 to 3 minutes; the 969 frames at a median of 174 ms suggest nearly 3, roughly, since a median is not a mean): roughly 6 to 7.5 % an hour of play, as before, and roughly 8.5 % an hour in *Worst case*, a run too short to compare. Published in `docs/performance.md` (§18.5).

The results confirm or replace the device-dependent assumptions in §6.1, §11.2 and §12. Record each as *(proved)* with the SDK version and device, here and, where it is generic Connect IQ knowledge, in the playbook's reference.

### 18.4 Device checklist

Sideload with `make sideload` (`tools/sideload.sh`), each edition, and check on the watch:

- BACK never exits during play; it exits from the title and game-over screens. On a round touch watch with two buttons, the steps of §6.7's *Unproved* list.
- Long-press UP opens the menu and never kicks the ship as it does. It opens the menu on the owner's `epix2pro47mm`, firmware 28.08, SDK 9.3.0 (2026-12-12, `cf34a15`, *(proved)*).
- Worst-case play (32 rocks, *Worst case*): measure its frames and record them in §18.3 and `docs/performance.md`. The first draft asked for 18 fps or better; on the owner's `epix2pro47mm` it ran at about 3.5 fps or fewer (update and draw alone, §18.3) with Premium's default *Bounce*, the run's settings not recorded (2026-12-13, *(proved)*, #11), slower than real time. The waves' cap (§8.4) keeps real play from it. #86 made its update about 43 % and its draw about 30 % cheaper in instructions (§18.5), and it now runs at about 5.7 fps at Premium's defaults, still slower than real time (`3240dc0`, 2026-12-14, *(proved)*, §18.3, #136). *Split* with every assist on was not measured.
- Late waves keep real time (§8.4): the development build's *Instruments*, *Frames*, show the wave cap and the time the last wave lost to the clamp (read with the page off while playing, §8.4); where the cap settles on each of the owner's watches is recorded here and in `docs/performance.md`.
- No visible stutter over a 5-minute session.
- Lite's locked rows and Premium's live ones both read correctly on the watch (§16.3).
- MIP: trails are acceptable and the palette is legible in sunlight.

### 18.5 Performance, measured and published

The playbook's rule for every project (`reference/performance.md`, *Every face: measured and published*), adapted to a game: on the owner's watches, the frame time as a distribution (median, 95th percentile, worst) split into update, collisions and drawing; the fps reached; peak memory; and the battery drain per 10 minutes of play against the watch idle on its own face. Published as `docs/performance.md`, and as a note in the product page's *Performance* section (`docs/index.html`, #34), first for 0.1.0 (#11) and again for 0.3.0 (#136): the epix Pro's play and *Worst case*, memory and the battery. Not yet measured on a watch: the update split into collisions and the rest (it is timed as a whole), the fēnix 7X, and the battery against the watch idle on its own face.

**The rest of the frame** (#86). Besides the interval, update and draw, the development build's *Frames* page and its log time the rest of each frame, in whole milliseconds from `System.getTimer()`, so that the interval is accounted for to a millisecond or two: *wait*, from the end of the timer's call (`GameView.onTick`) to the start of the draw, the system's scheduling of the redraw; *own*, the instruments' own work after the draw (`Probe.onDrawn`: holding *Worst case* and drawing the page shown); and *after*, from there to the next timer call, the system's presentation of the frame and, when the work takes less than the timer's 50 ms, the wait for the timer. A gap while the view is hidden is left out (`NoProbe.onShow`). A frame drawn twice has one *wait*, from its first draw, two *own* and one *after*, from its second; `Probe.onFrame`'s own work, with the log's summary once a minute, falls in none of them. Read on the watch for 0.3.0 (§18.3, #136): *wait* and *own* take a millisecond or so at the median, and *after* about 27 to 30 ms, in play and in *Worst case* alike. In *Worst case* the timer is overdue when a frame ends, so, if an overdue timer fires as soon as the system is free, *after* is likely the system's work after the draw, the frame's presentation (an inference from the timed pieces), and that is likely the gap between the work and the interval.

**Where a frame's work goes, in instructions** (#86, *(proved)* in the simulator, SDK 9.3.0, `epix2pro47mm`). The simulator runs at the computer's speed, but its watchdog counts the instructions a callback runs, 240,000 at most on the `epix2pro47mm`, the same on every computer. A scratch build of the development build (not in the repository; the method is the playbook's, `reference/performance.md`, *Count a frame's instructions with the watchdog*, wkusnierczyk/garmin-playbook#88) set up Premium's defaults in *Worst case*, 32 rocks and 4 shots, played 40 frames, then in one timer call ran one piece of the frame and after it a loop counting until the watchdog tripped: what the piece leaves of the budget, against the loop alone, is its cost, to about 230 instructions; a piece run twice gave the same count both times. The frame measured had the shield up. Before and after #86, in instructions for one frame:

| Piece | Before | After |
|---|---:|---:|
| update (`Game.update`) | 42,800 | 24,400 |
| the rock pairs (`RockPhysics.collide`, *Bounce*) | 19,700 | 14,300 |
| bullets against rocks (`Game.hitRocks`) | 16,700 | 3,800 |
| the rocks' and bullets' moves | 2,700 | 2,700 |
| the shield's look-ahead (`Shield.imminent`) | 2,900 | 2,900 |
| the autopilot with all three assists on, not in the update above (assists off) | 3,200 | 3,200 |
| draw (`Render.draw`) | 30,800 | 21,500 |
| the rocks' outlines (`Render.drawRocks`) | 28,300 | 19,000 |

Against the watch's figures for the same scene before #86 (update 168 ms, draw 110 ms at the median, §18.3), that is about 3.9 and 3.6 µs an instruction. That is consistent with a frame's time on the watch following its instructions closely, the drawing calls themselves costing little, but it is an inference from one time a piece, and the watch run's settings were not recorded (§9.4, §18.3) while the counts are at Premium's defaults. At those rates *Worst case* would take about 95 ms to update and 77 to draw, about 6 frames a second rather than 3.5 or fewer. The watch measured 74 and 73 ms (§18.3, #136, *(proved)*): the draw close to the prediction, about 3.4 µs an instruction, and the update better, about 3.0, its time down 56 % where its count fell 43 %. So the time an instruction takes is not fixed. Why was not measured: the instructions removed may have been dearer than the average, the run before was at settings not recorded, and its build, `67eaadf`, predates the new look (#120, #125: `Render.mc`, `ShipShape.mc`, `Palette.mc`) while the counts before were taken on the code with it, so the rates before mix two builds. That a count ranks the update's pieces as the watch would is an inference: they were never timed apart on the watch. The frame, about 5.7 fps, landed near the predicted 6 because the update's gain about cancels the system's 28 ms after the draw, which the prediction left out. The compiler's optimisation levels change nothing here: `-O 2` and `-O 3p` count the same update and draw as the default to within the measurement. The game is unchanged: the goldens and the unit tests pass as they were, `ShotsTest` and `PairsTest` hold the new loops to copies of the old ones over random fields and the edges of reach, a scratch test of 600 frames of *Worst case* in *Bounce*, in *Split* with every assist, and of play, prints every rock's place, bit for bit, the same from the code before and after, and frozen captures of *Worst case* are the same pixel for pixel.

## 19. Risks and open questions

| Item | Status | Notes |
|---|---|---|
| Name and trademark | Settled | "Asteroids" is a trademark held by Atari, so the game is **Rockits** and the repository `garmin-rockits` (owner, 2026-12-11). A web search found no game of that name; the nearest are ROKiT Games, a publisher, and LeapFrog's RockIt Twist learning toys. No trademark search was made; get advice if in doubt. |
| Visual similarity to the original | Reviewed | The ship is a space shuttle, in outline since 1.6 and filled since 1.48 (§15.2). The §15.5 review gate passed on 2026-12-12; a lawyer's review is still recommended before the commercial release. |
| Two- and three-button touch watches | Two buttons settled in the simulator; the firmware unproved | The eight with two buttons at Connect IQ 5.2.0 and up play by touch, a held BACK the menu (§6.7, #44); what their firmware does with BACK, a long START and touch is unproved until one is run. Three buttons and one: none at the API. |
| Long-press UP event sequence | Settled on the epix Pro; the fēnix 7X not run | On the epix Pro the UP press arrives at once and `onMenu` after about 0.6 s (555 to 622 ms), and short taps last 65 to 200 ms (§6.1, *(proved)*, #7), so both kick-timing modes work as written (§6.5). Only the epix Pro was tested for 0.1.0 (#84). |
| Two-button chords | Settled | DOWN + START locks the watch, so the shield chord is gone (§6.1, §10.3); it is also turning with DOWN while firing with START, in layouts C and D. Rotating while firing on other buttons is still to be measured: the 0.1.0 run did not (#84). |
| Monkey C performance | Measured on the epix Pro; #86, #136 | Per-frame drawing cost and O(n²) rock collisions. On the owner's `epix2pro47mm`, on `67eaadf`: about 17.5 fps in play, about 3.5 or fewer in *Worst case*, where the update's median was 168 ms (§18.3, *(proved)*, #11), consistent with the rock pairs dominating it (§9.4). #86 made the pairs, the bullets' tests and the rocks' drawing cheaper, the game unchanged (§18.5); on `3240dc0`, with #86 and the new look, about 19.6 fps in play and 5.7 in *Worst case*, the update's median 74 ms (§18.3, *(proved)*, #136). The rest of the interval is likely about 28 ms of the system's work after the draw, presenting the frame (an inference that assumes an overdue timer fires at once, §18.3), so play sits at the timer's 50 ms with almost no slack. The waves' cap (§8.4) keeps a slow watch at real time, with fewer rocks. |
| Accelerometer axes and thresholds | Axes settled; thresholds open | x across the face and y along it, both signs *(proved)* on the epix Pro (§11.2, #30, #7). The shake's thresholds and how often `getInfo()` has a new sample are still to measure: the 0.1.0 run logged no samples (#84). |
| Screen lit through a long game | Open | `Attention.backlight` throws after about a minute on a screen with burn-in protection, and the watch's own timeout applies then (§4.2); whether that keeps the screen lit through play was not checked in the 0.1.0 run (#84). |
| VAT on sales | Open | Check the first sales report. |
| Repository licence | Settled | MIT, as in every other Garmin repository (owner, 2026-12-11). Everything is public, Premium included, so anyone may republish a Premium build under another name; accepted with the public Premium source (§17.5). |
| Premium source public | Accepted | Anyone can build and sideload Premium from the repository (§17.5). |
| Lite's teaser menu length | M3 | Seventeen locked rows and the controls' submenus may be too many; more submenus if so (§16.3). |
| Instinct (monochrome, small) | Later | May need its own palette and HUD layout. |

## 20. Milestones

Tracking follows the playbook (`reference/tracking.md`): the label taxonomy, a release and a backlog milestone per edition, a project board with Status `Pending` / `Parked` / `Progressing` / `Done`, the issue templates, and one issue per piece of work below.

| Milestone | Scope | Done when |
|---|---|---|
| M0. Settle and probe | The questions in §20.1. The development build's first instruments (§18.3) | Answers recorded; event sequences, timer jitter, frame cost and sensor axes recorded for each of the owner's watches |
| M1. Lite core | The repository in the §4.3 layout from the first commit, all three jungles and manifests (Premium empty), the `Makefile`, tracking, `build.yml` on GitHub-hosted runners; loop, ship (rotate, fire, kick), rocks, splitting, waves and speed ramp, collisions, lives, score, pause menu, Settings menu with locked rows and About, high score; `make golden` | Playable on the watch at real speed, the waves' cap holding where the frames do not (§8.4); unit tests and goldens pass; CI green with its log read once |
| M2. Lite release | MIP palette and the display-type verdict, the product list, the title, launcher icons, store texts and imagery, `release.yml` and the `release` environment | §15.5 review gate passed; Lite published; `docs/performance.md` |
| M3. Premium subsystems | In order of risk: settings infrastructure (§16), shield, rock physics, tilt, shake, autopilot, self-hit. Lite frozen | Each subsystem passes its tests, its goldens and its device checklist items |
| M4. Premium release | Premium's icon with its mark, cover, store texts and imagery; priced at its first upload | Premium published |

### 20.1 Settle with the owner first

Before M1, in one round (playbook `new-face.md`, step 0, adapted):

1. ~~**The product name**~~ Rockits (2026-12-11), and with it the Premium `AppName` (`<Name> Premium`) and the repository's new name.
2. **The watch the owner wears** for on-wrist checks: the `Makefile`'s default `DEVICE` and the test reference.
3. **The display-type policy**, after building for one AMOLED and one MIP product and looking at both.
4. **Tracking**: the milestones, and whether the game gets an entry in `garmin-watch-faces`.
5. ~~**The repository's licence**~~ MIT (2026-12-11, §19).

## 21. Appendix A. Constants

All distances in R (screen radius), speeds in R/s, times in seconds unless marked.

### A.1 Loop

| Name | Value |
|---|---|
| Timer interval | 50 ms |
| `DT_CLAMP` | 0.1 |

### A.2 Ship

| Name | Value |
|---|---|
| `SHIP_R` | 0.06 |
| `KICK` | 0.18 |
| `VMAX` | 0.6 |
| Stop threshold | \|v\| < 0.004 |
| Flame after kick | 0.15 |
| Flame dot (§15.2) | centre 1.17·`SHIP_R` behind the ship's centre, radius 0.27·`SHIP_R` × 0.85 to 1.0, at least 1.5 px |
| Silhouette (§15.2) | (0, −1.2), (0.27, −0.75), (0.3, −0.05), (0.74, 0.67), and the last three mirrored, in units of `SHIP_R`, the nose up |
| `ROT_DELAY` | 0.15 |
| Rotation rate | N/2 steps per second |

### A.3 Bullets

| Name | Value |
|---|---|
| `BULLET_V` | 1.3 |
| `BULLET_R` | 0.014 |
| `MAX_BULLETS` | 4 |
| `MIN_SHOT` | 0.08, after any shot: a press, a tap, auto-shoot (§6.4) |
| `AUTOFIRE` | 0.22, after any shot: held and continuous fire, the nose; auto-shoot after its own (§6.4) |
| Lifetime | range / `BULLET_V` |
| Spawn offset | 1.2·`SHIP_R` along the heading |
| `SELF_ARM` | 0.12 |

### A.4 Input

| Name | Value |
|---|---|
| `SHORT_TAP` | 400 ms |
| `MENU_HOLD` | 600 ms of BACK held, a buzz and the menu at the release, on a two-button watch whose firmware sends none (§6.7) |
| `BACK_SWALLOW` | 1 s after a held BACK opened the menu on a two-button watch, in which one `onBack` is the hold's (§6.7) |
| `TOUCH_TURN` | ½ turn a screen's width of drag (§6.6) |
| `AXIS_LOCK` | 0.06 R of travel, 0.03 of the screen's width (§6.6) |
| `BRAKE` | 0.18 R/s off the speed a swipe down, a kick's (§6.6) |
| Menu long press | about 0.6 s (firmware; 555 to 622 ms measured on the owner's epix Pro, the logs of 2026-12-11 and 2026-12-12, §6.1) |

### A.5 Rocks and waves

| Name | Value |
|---|---|
| Sizes | see §8.1 |
| Outline | 11 vertices, radius factor 0.72 to 1.05, spin −1 to 1 rad/s |
| Spawn distance | 1 + 0.95·r, aimed at radius 0.1 to 0.6 |
| Split spread | ±0.4 to 1.0 rad |
| `ghost` | 0.4 |
| Wave size | min(wave, cap); cap 8 (`Rocks.WAVE_MAX`) at a new game (§8.4) |
| Waves' cap: hold, drop | a wave that lost over 2 % of its time to `DT_CLAMP` holds the count, over 5 % one fewer, never below 1 |
| Waves' cap: least frames, buckets | 20 frames; 42 buckets of 5 ms, the last over 200 ms |
| Wave delay | 1.2 (first wave 0.5) |
| `SPEED_STEP` | 0.1 |
| `SPEED_CAP` | ((`SHIP_R` + 0.055)/`DT_CLAMP` − `VMAX` − 0.03)/0.38 ≈ 1.368 |

### A.6 Game

| Name | Value |
|---|---|
| Lives | 3 |
| Dying | 1.6 |
| Invulnerability | 2.5 after respawn, 1.5 at new game and wave restart |
| "WAVE n" message | 1.4 |

### A.7 Shield, autopilot, shake

| Name | Value |
|---|---|
| `SHIELD_R` | 0.095 |
| `SHIELD_LOOKAHEAD` | 0.2 |
| Shield flicker | last 0.4 s, period 0.08 s |
| Inverse masses (shield bounce) | large 0, medium 1, small 4; ship 1 |
| Auto-rotate horizon, margin | 2.5, 0.03 |
| Auto-shoot hit radius | 0.85·r + `BULLET_R` |
| Auto-thrust horizon, margin, interval, minimum gain | 0.9, 0.02, 0.35, 0.01 |
| Aim solver's near-linear bound ε on \|A\| ([aimSolution](#b4-aimsolution)) | 1e-6 |
| Miss-distance horizon | 2.0 |
| Shake | 25 Hz, 1.5 g, 3 alternating peaks (2 reversals), 0.8 s window, 2 s refractory |

### A.8 Tilt

| Name | Value |
|---|---|
| Roll deadzone, full | 4°, 22° |
| Pitch deadzone, full | 5°, 22° |
| Turn period at full roll | 1.6 s |
| Thrust at full pitch down | 0.55 R/s² |
| Brake at full pitch up | 0.9 R/s² (*Nose up* brake) |
| Fire while pitched up | every 0.22 s, `AUTOFIRE` (*Nose up* fire) |
| Filter τ | 0.12 |

### A.9 Lite fixed values

layout A, steer buttons (on a round touch watch with two buttons, Touch, START firing and BACK kicking, §6.7), thrust kick, kickTiming release, headings 32, shake off, fireMode single, range 1.5, selfShoot off, autoMode on, autoShoot off, autoRotate off, autoThrust off, shield off (*Auto-shield*), rocks on, rockHits pass, difficulty speed, drag arcade. Auto mode on is what Lite's menu shows, Premium's default (§16.3); with every assist off, Auto-shield included, and no autopilot or shield in Lite, no assist acts.

## 22. Appendix B. Algorithms

Pseudocode. p and v are positions and velocities; `·` is the dot product.

### B.1 segHit

Point-to-segment distance for swept bullets.

```
segHit(a, b, c, rr):
  d = b − a;  L2 = d·d
  t = L2 > 0 ? clamp(((c − a)·d) / L2, 0, 1) : 0
  q = a + t·d − c
  return q·q < rr²
```

### B.2 contactTime

First time relative motion reaches distance R, or none.

```
contactTime(p, v, R):
  c = p·p − R²;  if c ≤ 0: return 0          already in contact
  b = p·v;       if b ≥ 0: return none       moving apart
  disc = b² − (v·v)·c;  if disc < 0: return none   passes wide
  return (−b − √disc) / (v·v)
```

### B.3 predictHit

Does a bullet at q with velocity w pass through rock a within its life?

```
predictHit(q, w, life, a):
  p = a.pos − q;  v = a.vel − w
  t = v·v > 0 ? clamp(−(p·v)/(v·v), 0, life) : 0
  g = p + v·t
  return g·g < (0.85·a.r + BULLET_R)²
```

### B.4 aimSolution

Lead angle in the ship frame (bullets inherit ship velocity).

```
aimSolution(a):
  p = a.pos − ship.pos;  u = a.vel − ship.vel;  B = BULLET_V
  A = u·u − B²;  Bq = 2(p·u);  C = p·p
  if |A| < ε: t = Bq < 0 ? −C/Bq : none
  else: disc = Bq² − 4AC; if disc < 0: none; t = smallest positive root
  aim = p + u·t
  θ = atan2(aim.x, −aim.y)
  return step = round(θ/(2π)·N) mod N
```

When the rock is as fast as a bullet, A is zero and the equation is linear. The bound ε = 1e-6 (A.7) is one value in the watch's `Solver.interceptTime` and the simulator's `aimSolution`: the watch's 32-bit `Float` holds about seven significant digits, so near B² = 1.69 neighbouring values are 2⁻²³ ≈ 1.2e-7 apart, and a much smaller bound, such as the simulator's 1e-9 until 1.28, would take only an exact zero as linear on the watch.

### B.5 missDistance

Closest-approach gap over the next 2 s for a candidate ship velocity s.

```
missDistance(a, s):
  p = a.pos − ship.pos;  v = a.vel − s
  t = v·v > 0 ? clamp(−(p·v)/(v·v), 0, 2) : 0
  return |p + v·t| − SHIP_R − 0.9·a.r
```

### B.6 Impulse

Used for shield bounce and the bounce of rock against rock.

```
n = (b.pos − a.pos)/|b.pos − a.pos|
vn = (b.vel − a.vel)·n
if vn < 0:
  j = −2·vn / (ia + ib)
  a.vel −= j·ia·n;  b.vel += j·ib·n
  cap both speeds
pen = (ra + rb) − |b.pos − a.pos|
a.pos −= n·pen·ia/(ia + ib);  b.pos += n·pen·ib/(ia + ib)
```

### B.7 Shake detector

```
peaks = 0; lastSign = 0; first = −1
for each sample i with |s_i| ≥ 1.5 g:
  if sign(s_i) ≠ lastSign:
    if peaks == 0: first = i
    peaks += 1; lastSign = sign(s_i)
    if peaks ≥ 3 and (i − first)/25 ≤ 0.8: shake (unless within 2 s of the last one)
```
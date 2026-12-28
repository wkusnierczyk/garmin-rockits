# Development

`make help` lists every target and variable. What you need: the Connect IQ SDK, with the device
definitions of the products in `manifest.xml`; the developer key beside the repository, in
`../garmin-keys/developer_key`, or named with `DEV_KEY=`; Git LFS; Python 3.

## Build and run

| Command | Does |
|:--|:--|
| `make build` | the development build; `EDITION=lite` or `EDITION=premium` for a store one |
| `make run` | builds it and loads it into the simulator |
| `make sideload` | builds it for the watch on the USB cable and installs it (`brew install libmtp`) |
| `make export EDITION=lite` | the store bundle, `export/Rockits-<version>.iq`; `EDITION=premium` for Premium's |

## Test

| Command | Checks |
|:--|:--|
| `make test` | the unit tests, in the simulator; one run for each `EDITION` |
| `make check` | manifests, settings, the snippets [`how-it-works.md`](how-it-works.md) quotes, that the product site's simulator is what `make simulator-page` writes, tools (the release check's refusals among them) and help; needs no SDK |
| `make check-lite` | Lite's release binary is the same without the other builds' files |
| `make check-store` | no store binary holds a string of the development build's, nor Lite one of Premium's |
| `make check-bundle BUNDLE=export/Rockits-<version>.iq` | the same in a bundle `make export` wrote, and that its name and id are its edition's |
| `make check-release VERSION=x.y.z` | a tag `vx.y.z` would be accepted: [Releases](#releases) |
| `make check-golden` | the golden values are what the design's browser simulator, `design/simulator/rockits.html`, gives; needs Chrome |
| `make check-mip`, `make check-icons` | what is generated into `monkey.jungle` is current |
| `make gate` | the worst-case frame runs on the weakest product listed within 75 % of its watchdog and memory; in the tester container only (CI) |
| `make check-device-table` | the list of watches in `docs/devices.md` is the manifest's, from the device definitions |

The golden tests play scripted games from `tools/make-golden.py` in the design's browser simulator,
`design/simulator/rockits.html`, and on the watch's code, with the same random numbers, and compare
places, speeds, scores, waves and shield phases. When the design changes a behaviour, change `design/simulator/` with it and run `make golden`.

## Store images

Each edition's store listing has its texts and images in `store/<edition>/`: `description.txt`,
`whats-new-<version>.txt`, and in `graphics/` the gallery, the raw capture, the hero and the cover.

| Command | Writes |
|:--|:--|
| `make graphics` | the gallery, `<App>1.png` to `<App>5.png` (the watch at 200 px wide) and `<App>Capture.png` (the first scene's screen), for each edition; and every scene's screen, `<App>1-screen.png` and on, in `.dev/scratchpad/screens/` |
| `make preview` | the same scenes at full size, on a contact sheet in `.dev/scratchpad/preview/` |
| `make icons` | the launcher icons and the store covers, `<App>Cover.png` (500 × 500); `make check-icons` checks them |

`<App>` is `Rockits` or `RockitsPremium`. The captures are scenes the game draws in the Connect IQ
simulator, run in a container (Docker, and the tester image CI uses): each is set up once from a
fixed seed and never stepped, so the same scene gives the same picture (`tools/make-graphics.py`).
The five: in play (Premium's with the shield up, a rock bouncing off it), a later wave, the title,
game over, and the pause menu (Lite) or the settings at *Control mode: Touch* (Premium). Run
`make graphics` again whenever what the game draws changes; nothing reports the images stale.

The heroes, `<App>Hero.png` (1440 × 720, the only size the store takes) and `<App>Hero-small.png`
(900 × 450, the hero resized; the README's banner), come from the family's hero generator, `ghg`
([garmin-hero-generator](https://github.com/wkusnierczyk/garmin-hero-generator)): a realistic picture
of five watches drawn by an image model, each watch's screen filled with a raw screen by perspective
warp. The layout is `5a-white`, the owner's: five in a row, the larger centre one facing forward, two
smaller on each side turned slightly outwards. It is being added to the generator
([#27](https://github.com/wkusnierczyk/garmin-hero-generator/issues/27)); until a release has it,
`--layouts` names the directory it is in. After `make graphics`, with `S` the screens' directory:

```sh
ghg generate --layouts LAYOUTS --layout 5a-white \
  --faces S/Rockits3-screen.png S/Rockits5-screen.png S/Rockits1-screen.png \
          S/Rockits2-screen.png S/Rockits4-screen.png \
  -o store/lite/graphics/RockitsHero.png --force
```

and the same with `RockitsPremium` for Premium. The faces go left to right: the title, the fifth
scene, the first in the centre (Premium's shield), the later wave, game over. `make graphics` writes
no hero, so an adopted one survives a capture run, and no CI step needs `ghg`.

The product page shows copies of these in `docs/images/`, as WebP, since Pages serves no LFS file;
`make graphics` does not write them, so convert the changed ones again after it, as the gallery's
comment in `docs/index.html` says. The page's link preview, `docs/images/preview.jpg`, is three raw
screens drawn as watch dials (Lite in play, Lite's title screen and Premium's shield); that comment
gives its recipe, and a script outside the repository draws it. Draw it again when a screen it shows
changes.

The product page's *On the wrist* video, `docs/images/RockitsWrist.mp4` with its poster
`RockitsWrist.webp`, is made outside the repository: a video model draws a wrist with a black watch
screen, and the browser simulator's frames are composited onto it, following the watch through the
clip (OpenCV's ECC alignment on the bezel ring, every frame against one reference frame). It ships
H.264 at CRF 26 with the clips' sound, AAC at 128 kb/s (the owner, 2026-12-14); the page starts it
muted, as browsers play nothing on their own with sound, and its controls turn the sound on. It
joins four clips, one way of playing each: the tram stop (Lite, buttons), the park bench (Premium, tilt
and tap), the gym (Premium, touch) and the sunbed (Premium, auto mode). Nothing regenerates it, so it
shows the game as it was when last made: in 0.2.1 (#98), with 0.2.0's look.

The gallery's clip, `docs/images/RockitsAuto.mp4` with its poster `RockitsAuto.webp`, is Premium's
Auto mode playing by itself for 30 s, recorded from the browser simulator's frames, outside the
repository too: the simulator is served with a seeded `Math.random` and a fake clock, a scripted
player gets to wave 5 on the buttons and switches every assist on, and one frame is captured every
50 ms, masked to the round screen. It ships 416 × 416, 20 fps, silent, H.264 at CRF 26; it shows the
game as it was when made (0.2.0, the new look).

## Releases

A `v*` tag is a release of the repository: one tag, one draft GitHub release, one `CHANGELOG.md`
section (`design/DESIGN.md`, 17.6). Each edition's version is the one in its manifest, `manifest.xml`
for Lite and `manifest-premium.xml` for Premium. Every release carries a bundle of each,
`Rockits-<version>.iq` and `RockitsPremium-<version>.iq`, each at its own manifest's version; an
edition that gets no new version is carried over at its earlier one. The development build is never
released.

Every release goes through a release branch `dev-<version>`. Its last PR, `[DOCS] Release as X.Y.Z`,
sets the version of each edition that gets one, adds the `CHANGELOG.md` section headed
`## X.Y.Z -- YYYY-MM-DD` (two hyphens, and the date the tag is pushed), and each of those editions'
*What's New*, `store/lite/whats-new-<version>.txt` and `store/premium/whats-new-<version>.txt`. Every
release also needs both store descriptions, `store/lite/description.txt` and
`store/premium/description.txt`, in plain text, since the store renders no Markdown. Before tagging:

```sh
make check-release VERSION=X.Y.Z
```

It refuses, naming everything that is missing, unless neither manifest is ahead of `X.Y.Z`,
`CHANGELOG.md` has a dated, non-empty section for it, and the store texts are there. A *What's New* for
`X.Y.Z` in an edition whose manifest is not at it is refused too, as a forgotten bump. Otherwise it
prints the release's notes, which end with both bundles, each marked a new version or carried over.
`make check` tests those refusals in made-up trees (`make test-release`). Then, once `main` has been
fast-forwarded to the release branch:

```sh
git switch main && git pull --ff-only
git log -1 --oneline                # the release PR's commit
make check-release VERSION=X.Y.Z    # and the CHANGELOG.md heading's date is today's
git tag -s vX.Y.Z -m X.Y.Z
git rev-parse 'vX.Y.Z^{commit}'     # that same commit
git push origin vX.Y.Z              # only now: the push starts the signed release
```

The push runs [`.github/workflows/release.yml`](../.github/workflows/release.yml):

| Job | What it does |
|:--|:--|
| `version check` | refuses a tag that is not on `main`, then runs the check above, with no SDK, and writes the notes |
| `signed bundle` | `make export` for Lite and for Premium in the CI image, signed with the developer key; each bundle's name is checked against its manifest's version and its build stamp against the version and the tagged commit; then `make check-bundle` opens it and searches it for anything of the development build, and Lite's for Premium |
| `draft release` | checks that the bundles are exactly the editions', one each at its manifest's version, then a **draft** release for the tag, with that `CHANGELOG.md` section as its notes and both bundles attached |

`build.yml` exports both bundles and runs `make check-bundle` on every push too, with a key made for
the run, so that a tag is never the first time they run.

Nothing is uploaded to the store: publishing the draft and uploading the bundles are done by hand,
each edition's to its own listing, and only an edition with a new version is uploaded. The store
publishes on upload, and its version field is free text: type that edition's manifest's version
exactly and paste its *What's New*.

The developer key is a secret of the `release` environment, `DEVELOPER_KEY`: the DER key
(`developer_key`, not the PEM), base64-encoded. It is never a repository secret. The environment's
only deployment rule admits `v*` tags, so GitHub refuses the secret to a job on any other ref, whatever
workflow asks. Set up once, before the first tag, from the main checkout or a worktree (the key is
beside the main checkout):

```sh
gh api -X PUT repos/wkusnierczyk/garmin-rockits/environments/release --input - <<'JSON'
{"deployment_branch_policy": {"protected_branches": false, "custom_branch_policies": true}}
JSON
gh api -X POST repos/wkusnierczyk/garmin-rockits/environments/release/deployment-branch-policies --input - <<'JSON'
{"name": "v*", "type": "tag"}
JSON
key="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")/../garmin-keys/developer_key"
base64 < "$key" | gh secret set DEVELOPER_KEY --env release
gh api repos/wkusnierczyk/garmin-rockits/environments/release/deployment-branch-policies \
  --jq '.branch_policies[] | .type + " " + .name'   # exactly one line: tag v*
gh secret list --env release   # names DEVELOPER_KEY
gh secret list                 # stays empty
```

Who can push a `v*` tag can sign a release. The workflow's check that the tag is on `main` guards
against a mistake, not against intent. With one account able to push, that is enough. Before adding a
collaborator, add either or both: a **required reviewer** on the `release` environment (*Settings*,
*Environments*, `release`), or a **tag ruleset** restricting who may create `v*` tags (*Settings*,
*Rules*, *Rulesets*).

## How the code is laid out

`source/` is what both editions share and all of what Lite has. `premium/` and `dev/` are never in
Lite. What differs between the builds is behind the `Edition` module: each build compiles its own,
and it hands the game a shield, an autopilot and so on, or an empty one from `source/seams/`.
A shared file never has a `(:premium)` or `(:dev)` member: a choice made by `Edition` is one the
development build's switch can reach.

`source/Game.mc` is the game, one `update(dt)` at a time; it reads no clock and draws nothing.
`source/Render.mc` draws it and changes nothing. [`how-it-works.md`](how-it-works.md) walks through the
code, with snippets of its most interesting parts.

Each snippet there is marked with the file it is quoted from (`<!-- snippet: source/Game.mc -->`), and
`make check-snippets` fails when a snippet is no longer in its file, verbatim: copy it again from the
file when the code changes, or pick another part. It also fails on a block of code with no marker;
a diagram or a formula goes in a plain, `text` or `mermaid` block, which needs none.

## The instruments

The development build's pause menu has five more rows:

| Row | Does |
|:--|:--|
| Edition | switches between Lite and Premium, at once |
| Instruments | shows, over the game: the frame rate and the waves' cap; the frames' times (median, 95th percentile, worst: the interval, the update, the draw, and the rest of the frame as *wait* before the draw, the instruments' *own* work after it and *after* that until the next frame, [performance](performance.md#how-it-was-measured)), memory, battery, and the waves' cap with the share of the last wave's time the clamp lost (`design/DESIGN.md`, 8.4); the buttons the watch reports (`inputButtons`), whether it has a touch screen and whether the game takes it for five buttons or two, then the last button and touch events, each with the milliseconds since the one before; the accelerometer, whose samples also go to the log while this page shows; *Touch*, the touch probe's figures (below) |
| Worst case | 32 rocks and 4 bullets, held there after every frame (rocks shot away come back, spent shots fire again) for nine minutes, the ship safe for ten |
| Touch probe | off at every start; on, it keeps the touch screen on in play, whatever the control mode, and every touch event and every meaning the watch makes of one (`onBack`, `onSelect`, `onNextPage`...) goes to the log; off, only `onBack` and `onMenu` do, as before. A player who turned touch off with the watch's hot key keeps it off, and the row then reads *On, but touch is off* |
| Clear figures | starts the figures again, the touch probe's too; until then the frames' are kept across restarts |

The same goes to the log, `GARMIN/Apps/LOGS/RockitsDev.TXT` (and `.BAK`, what came before it), which `make sideload` creates.

### What to find out on the watch

These are the hardware probes of `design/DESIGN.md`, 18.3. Photograph the page for each.

The first run, for 0.1.0 (#7), was on the owner's `epix2pro47mm` alone (SDK 9.3.0; the fēnix 7X was
not run), and its results are in the design, 18.3, as *(proved)*. Answered: 1, the input; 2,
ordinary play and *Worst case* (#11, and again for 0.3.0 with the rest of the frame, #136,
[`performance.md`](performance.md)); 3's tilt directions, from
play rather than from the page; 6, the touch probe; and the menu by long UP and by touch, layout A
(called C then), the button-action picker (8, a layout's buttons) and Touch mode overall with its
turn speed (9). Still to answer (#84): 3's numbers and the shake, 4, 5, 7, 8's level and fire
buttons and Lite's locked rows, 9's single behaviours, and every step on a second watch.

1. *Input*: press each button briefly; hold UP until the menu opens; press START and DOWN together.
   Does every button give `press`, `release` and `key`, in which order, and does holding UP give
   `press` at once or only on release?
2. *Frames*: two minutes of play, then two of *Worst case*, clearing the figures in between. In a
   late wave, the line `cap N, last wave lost x.x %` says where the waves stopped growing and why.
   The page's text costs draw time in every frame, so play with *Instruments* off and switch to
   *Frames* only to read it.
3. *Sensor*, with the *Edition* row at Premium (Lite reads no wrist): lay the watch flat, then tilt it right, left, away and toward you: which number moves,
   and with which sign? Then, with *Shake restarts wave* on, shake it, read the swing, clear it,
   and do the same for a flick and for hard play. The log keeps only the last half minute or so of
   samples, so stop right after each. `new in N% of frames` says whether the accelerometer keeps up
   with tilt steering.
4. Play for five minutes without stopping: does the screen stay lit?
5. *Touch*: in a game with buttons, tap and swipe the screen: nothing should happen. On the title
   and game-over screens a tap starts a game; with tilt steering (Premium) a tap fires. Then turn
   touch off with the watch's own hot key (LIGHT + BACK), play to game over and quit: is touch still
   off? (Answered: it is, the game's switch on never undoing the player's off; `epix2pro47mm`,
   `0d08584`, 2026-12-29, #154.) Last, with touch on, leave a game in play by the watch's own controls (a long START) rather
   than *Quit*: does touch work on the watch face?
6. *Touch in play* (`design/DESIGN.md`, 18.3, #75). Before: `make sideload`, which creates the empty
   log the watch writes to, and touch on on the watch (LIGHT + BACK). Start a game with the buttons
   (not tilt and tap), hold UP, and set *Touch probe* to *On: touch in play*, *Clear figures*, and
   *Instruments* to *Touch*; *Resume*. Then press no button, wait two seconds between steps, and
   keep the finger in the middle of the screen:
   1. 5 slow swipes, about a second each, to the left; 5 to the right; 5 up; 5 down.
   2. 5 fast swipes, a flick of the finger, to the left; 5 to the right; 5 up; 5 down.
      Photograph the *Touch* page.
   3. 5 taps.
   4. 2 holds: the finger down for two seconds, then lifted.
   5. 2 slow drags: the finger down on the left, across to the right and back over about three
      seconds, then lifted.
   6. Photograph the *Touch* page, then quit through the menu and plug the watch in: the log is
      `GARMIN/Apps/LOGS/RockitsDev.TXT`.

   If the game ends, start another with START, never with a swipe: on the game-over screen the
   game does not keep BACK, and a swipe to the right may close the app. If a gesture opens the
   pause menu or leaves the game, say at which step, resume and go on. The page's first line says
   whether touch is on, as the watch reports it (`touch on`), or, on a watch that cannot say, as the
   game asked (`asked on`); `swipe L R U D` counts the swipes by direction; `to swipe` and
   `to back` give the milliseconds from the finger landing to that touch's swipe and its `onBack`
   (median/worst, and how many); `keys` counts the meanings a button made rather than a gesture.
   The log has every event, and the times to a flick, an `onSelect` and a page too.
7. *The menu off a game*: hold UP on the title screen: does the menu (*Settings*, *About*, *Quit*)
   open, with no game started, and does BACK go back to the title screen? The same on the game-over
   screen. Does a short UP there do nothing? In a game, does the pause menu read *Resume*, *Restart*,
   *Settings*, *About*, then this build's rows and *Quit*, and does *About* open the build page? Does
   *Settings* end with *Reset best score*, with no *About*?
8. *The pickers*, with the *Edition* row at Premium: *Settings*, *Buttons*, *Customise layout A*,
   UP. Does a list open, titled *UP*, with the four actions, the focus on UP's own, each sub-label
   fitting on one line (*This button*, *Now on START*, *Now on BACK*, *Now on DOWN*)? Scroll it:
   nothing should change. BACK: is UP's row unchanged? Open it again and press START on *Fire*: does
   the list close, the focus stay on UP, UP read *Fire* and DOWN *Turn left*, with START and BACK as
   they were? Then in tilt and tap mode, *Fire button*: do the buttons read *Nothing*, *Level
   button*, *This one*, *Nothing*, and does START on START swap the two buttons' rows? Last, with the
   *Edition* row at Lite: does select on UP open nothing?
   *Control mode* (#150), with the *Edition* row at Premium and touch on: does select step Buttons,
   *Tilt and tap*, *Touch*, each kept, and does the step to *Tilt and tap* remove *Thrust* and *Kick
   fires* below it at once, the focus staying on *Control mode*, and the step back to Buttons bring
   them back in their place? Close the menu, turn touch off (LIGHT + BACK) on the title screen and
   open *Settings* again, the app not restarted (#152): does it step Buttons, *Tilt and press*
   (kept), *Touch (disabled)*, which goes back to *Tilt and press* after about three seconds,
   nothing kept? Hands off the watch after that step: does the row change back by itself, with no
   press or scroll (the menu redraws on the timer, #150)? Select twice quickly from *Tilt and
   press*: does the second step on to Buttons? Step onto *Touch (disabled)* and press BACK at once:
   does the row read *Tilt and press* when *Settings* opens again? With the *Edition* row at Lite:
   does it step *Buttons*, *Tilt and tap · Premium*, *Touch · Premium*, each marked one going back
   to *Buttons* by itself after three seconds, untouched, and does a game then play by the buttons?
   Does every value fit on one line? **Answered** (owner's `epix2pro47mm`, `0d08584`, SDK 9.3.1,
   2026-12-29, *(proved)*): Buttons, *Tilt and tap*, *Touch*, each kept; with touch off *Tilt and
   press* kept and *Touch (disabled)* going back by itself, hands off, after about three seconds;
   Lite's marked modes going back by themselves; every value on one line.
9. *Touch mode* (`design/DESIGN.md`, 6.6, #75), with the *Edition* row at Premium and touch on on
   the watch (LIGHT + BACK): *Settings*, *Control mode* to *Touch*; is the submenu below it
   *Buttons*, with the layout? Start a game:
   1. Drag a finger slowly sideways across the screen and back: does the ship turn with the finger,
      about half a turn for the screen's width, and stop when the finger stops? Is the gain right,
      too slow or too fast?
   2. Swipe up a few times, then down as many: does each swipe up kick, with the flame and a buzz,
      at the lift, and each swipe down slow the ship until it stops, never backwards? Does a swipe
      up or down that wanders sideways turn nothing?
   3. A quick sideways swipe: does it only turn, never kick or brake? A swipe to the right: does it
      only turn, never pause or leave the game?
   4. Tap: does each tap fire one shot? With *Fire* at *Continuous*, does a tap switch continuous
      fire on and the next off?
   5. The buttons: does each do what the layout says, and a long UP open the menu? Turn touch off
      (LIGHT + BACK): does the game still play by the buttons?
   6. BACK during a drag and just after one: does it do what the layout gives it (a kick in
      layout A), never leave the game? On the game-over screen, does BACK still close the app?
   7. Play to game over while swiping to the right: does the app stay open?
   8. *Touch turned off* (#148): turn touch off (LIGHT + BACK, or the watch's settings), then start
      the app. *Settings*, *Control mode*: does it read *Touch (disabled)*, and select step through
      *Buttons*, *Tilt and press*, *Touch (disabled)*? With *Touch (disabled)*, does the title
      screen say *Touch is off: buttons only*, the game play by the layout's buttons, and a drag or
      a tap do nothing? With *Tilt and press*: *Touch is off: no tap* on the title screen, tilt
      steering, the fire button firing, and a tap doing nothing? *Instruments* at *Input*: does the
      second line read `screen touch, off`? Turn touch on again on the title screen, the app not
      restarted: within about a second no note, and `screen touch, on`; in *Settings*, *Touch* and
      *Tilt and tap* again. Set *Touch* on the phone with touch off: does it play as above?
      **Answered** in part (owner's `epix2pro47mm`, `0d08584`, SDK 9.3.1, 2026-12-29, *(proved)*):
      the title screen's notes follow LIGHT + BACK within about a second, the app not restarted,
      and *Settings* names the modes for it.
   9. *Touch changed while the app runs* (#152), with *Control mode* at *Touch* and *Instruments* at
      *Input*, touch on. On the title screen, LIGHT + BACK: within about a second, does the title
      screen say *Touch is off: buttons only* and the page's second line read `screen touch, off`,
      with the first line's `no touch`? *Settings*: does *Control mode* read *Touch (disabled)*?
      Back on the title screen, LIGHT + BACK again: do the note and `off` go within a second, and
      *Settings* read *Touch*? With *Settings* open, *Control mode* at *Touch*, LIGHT + BACK (does
      the menu stay open?), then hands off: within about a second, does the row read *Touch
      (disabled)*, and *Touch* again a second after LIGHT + BACK again (#154)? With *Tilt and tap*:
      do the row and the submenu row below it read *Tilt and press*, and does the submenu opened
      then say so in its title? **Answered** (owner's `epix2pro47mm`, SDK 9.3.1, 2026-12-29,
      *(proved)*): the title screen's notes follow within about a second (`0d08584`), and so does
      tilt and tap's submenu title on return; with the settings open and hands off, LIGHT + BACK
      leaves the menu open and turns *Touch* to *Touch (disabled)* and back, and *Tilt and tap* to
      *Tilt and press* and back, within about a second, tilt and tap's page title too, and moving
      between the settings and a mode's page several times shows no error (`ad5b3b8`). Still to
      check: select onto *Touch (disabled)* and LIGHT + BACK while it shows: does the row stay as
      shown until it goes back, about three seconds, then read *Tilt and tap*? Then with touch off,
      select: does the row step to *Touch (disabled)*, shown and not kept, and read *Tilt and press*
      once it goes back? Then play a game in *Buttons* to game over, touch on, and on the game-over
      screen press LIGHT + BACK: does the second line still follow within a second, now that the
      game has switched touch itself? Then a quick START: in *Touch*, touch on, play to game over,
      press LIGHT + BACK and START within a second: the game plays by the reading from before (the
      read is held for a second after the game's own switch), and its game-over screen should say
      *Touch is off: buttons only* within about a second. **Answered** (owner's `epix2pro47mm`,
      `0d08584`, SDK 9.3.1, 2026-12-29, #154): with touch turned off at game over and START at once,
      the Buttons game switched touch off and back on, and after quitting the watch's touch was
      still off: the game's switch on never undoes the player's off *(proved)*. Still to check:
      *Settings* opened within a second of the long UP in a *Buttons* game, LIGHT + BACK just before
      the long UP: does *Control mode* name the modes for touch as it was, then follow within about
      two seconds, hands off (the open menu's poll after the settle, #154)?
10. *A watch with two buttons*, START and BACK (`design/DESIGN.md`, 6.7, #44), once one is at hand:
    the eight listed (`venu3`, `venu3s`, `vivoactive5` send a menu for a held BACK by their
    definitions; `approachs7243mm`, `approachs7247mm`, `venu441mm`, `venu445mm`, `vivoactive6` send
    none, and the game times the hold). Nothing here has run on one: the simulator replays only the
    device definitions. With the *Edition* row at Lite, then at Premium, *Instruments* at *Input*,
    whose first line is the buttons the watch reports, its touch screen and the game's answer
    (`keys 129 touch two`; photograph it, on the fēnix 7X too; the epix Pro reads
    `keys 159 touch five`, #139):
    1. Press BACK briefly, then hold it for two seconds, in a game and on the title screen: does each
       give `press`, `back` and `release`, in which order, and when does `back` come, at the press or
       the release? On the five whose firmware sends no menu, does the watch buzz twice at about
       0.6 s, and the menu open when BACK is let go, with no kick? On the other three, does the
       watch's own hold open it, and when? Does the menu stay open after BACK is let go? On the title
       screen, does a short BACK leave the app, and a held one open the menu without leaving?
    2. Hold START for two seconds: does the watch open a menu of its own, and does the game still
       get the press (a shot)?
    3. In a game: drag sideways, swipe up and down, tap, swipe to the right from the middle and from
       the edge: does the ship turn, kick, brake and fire, and does the swipe to the right do nothing?
       *Touch* page: are the drag's moves about 42 ms apart, as on the epix?
    4. Press START and BACK together, and look for a way to turn touch off: does the game say
       *Touch is off: no turning* on the title screen then?
    5. *Frames*: two minutes of play, then read the page: how fast is this watch, and where does the
       waves' cap settle?
    6. Turn the ship with a finger while pressing START, the watch on the left wrist: can it be
       played?

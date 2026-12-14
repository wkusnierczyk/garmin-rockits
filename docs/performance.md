# Performance

How fast Rockits runs on a watch, how much memory and battery it takes, and how that was measured.
The figures come from one watch, the owner's epix Pro (Gen 2) 47 mm (`epix2pro47mm`); no other watch
has been measured yet.

In short, for release 0.3.0:

- **In play, about 19.6 frames a second** at the median and about 12.8 at the 95th percentile,
  against the 20 the game's timer asks for: the timer's own rate, with almost no time to spare.
  Before 0.3.0 it was about 17.5.
- **With 32 rocks on the screen, about 5.7 frames a second**, against about 3.5 or fewer before 0.3.0
  ([#86](https://github.com/wkusnierczyk/garmin-rockits/issues/86)). That is the development build's
  *Worst case* scene. The game itself runs there at a little over half of real time. In a real game
  the waves stop growing before the watch gets there.
- **About 28 ms of every frame is likely the watch's own work after the game has drawn**,
  bringing the picture to the screen (an inference, below). The game's update and draw take about
  21 ms in play, so the two together fill the timer's 50 ms.
- **Memory**: 101 of the 763 KB the watch gives the app. **Battery**: roughly 6 to 7.5 % an hour of
  play, from a short run.

## The target

The game asks the watch's timer for a frame every 50 ms, **20 frames a second at best**. Each frame
updates the game (`onTick`) and then draws it (`onUpdate`). The game steps by the time that has
really passed since the last frame, so it keeps the same speed at any frame rate down to 10 a
second. A frame longer than 100 ms (`Physics.DT_CLAMP`) steps the game by 100 ms only, so below 10
frames a second the game itself runs slower than real time, not only less smoothly ([design
4.2](../design/DESIGN.md#42-game-loop), [8.4](../design/DESIGN.md#84-the-cap-the-watch-sets)).

## How it was measured

On the owner's `epix2pro47mm`, with the development build of `3240dc0` (release 0.3.0's work, with
[#86](https://github.com/wkusnierczyk/garmin-rockits/issues/86)), built with SDK 9.3.0, on
2026-12-14 ([#136](https://github.com/wkusnierczyk/garmin-rockits/issues/136)). The build's
*Edition* row was at Premium, with Premium's default settings. The development build carries
instruments that the store builds do not ([development](development.md#the-instruments)):

- *Clear figures* in the pause menu, then about four minutes of play. Then *Instruments* at
  *Frames*, photographed.
- *Clear figures* again, then two to three minutes of *Worst case*: 32 rocks and 4 shots, held there
  after every frame (a rock shot away comes back), with the ship safe. Then *Frames*, photographed.

*Instruments* was off while playing and switched to *Frames* only to read it, since the page's own
text costs drawing time in every frame.

Six times are recorded for every frame, in whole milliseconds from `System.getTimer()`:

- **the frame interval**: from one timer call to the next, the time a frame really takes;
- **update**: the work in the timer's call, `GameView.onTick`: the game's step, with its collisions,
  the assists and the backlight;
- **draw**: `Render.draw`, inside `GameView.onUpdate`;
- **wait**: from the end of the timer's call to the start of the draw, the system scheduling the
  redraw;
- **own**: the instruments' own work after the draw (`Probe.onDrawn`), which holds *Worst case* and
  draws the page shown;
- **after**: from there to the next timer call: whatever the system does after the draw and, when
  the frame took less than the timer's 50 ms, the wait for the timer.

Together these make up the interval to a millisecond or two. A frame drawn twice has one *wait*, from
its first draw, two *own* and one *after*, from its second. The instruments' bookkeeping in the
timer's call, with the log's summary once a minute, falls in none of them. A gap while the app was
hidden is left out.

Each is kept as a distribution, one bucket a millisecond up to 249 ms and one for 250 ms and over,
from which the *Frames* page reads the median, the 95th percentile (95 frames in 100 took no longer)
and the worst. The worst is exact; a median or a percentile in the last bucket reads 250 and means
"250 or more". The same figures go to the build's log, `GARMIN/Apps/LOGS/RockitsDev.TXT`, about once
a minute. The figures below were read from the photographs.

The earlier runs, before 0.3.0, timed only the interval, the update and the draw: `67eaadf` on
2026-12-13 and `b4bf216` on 2026-12-12, the same watch and SDK, at Premium, their settings not
recorded (as far as anyone knows Premium's defaults).

## In play

`3240dc0`, Premium at its defaults, about four minutes, 4,494 frames:

| ms | median | 95th percentile | worst |
|:--|--:|--:|--:|
| frame interval (the timer asks 50) | 51 | 78 | 208 |
| update | 8 | 16 | 73 |
| draw | 13 | 20 | 44 |
| wait | 1 | 9 | 28 |
| own | 1 | 1 | 80 |
| after | 30 | 42 | 71 |
| frames a second | 19.6 | 12.8 | 4.8 |

When photographed, the waves' cap was at eight large rocks, its maximum, and the last wave had lost
0.0 % of its time to the 100 ms step ([design 8.4](../design/DESIGN.md#84-the-cap-the-watch-sets)).
How many rocks were on the screen was not recorded.

Before 0.3.0, `67eaadf`, about two and a half minutes, 2,593 frames: interval 57 / 86 / 206 ms
(17.5, 11.6 and 4.9 frames a second), update 10 / 21 / 36 ms, draw 15 / 21 / 33 ms (median / 95th
percentile / worst). An earlier run, `b4bf216`, about three minutes, 3,335 frames, four rocks on the
screen when photographed: interval 57 / 87 / 166 ms, update 8 / 24 / 75 ms, draw 16 / 29 / 52 ms.

## Worst case: 32 rocks

`3240dc0`, Premium at its defaults, 969 frames. The page says 2 minutes: the wall time since *Clear
figures*, menus and the *Frames* page included, in whole minutes rounded down, so 2 to 3. The 969
frames at a median of 174 ms suggest nearly 3, roughly, since a median is not a mean.

| ms | median | 95th percentile | worst |
|:--|--:|--:|--:|
| frame interval | 174 | 238 | 411 |
| update | 74 | 102 | 142 |
| draw | 73 | 87 | 104 |
| wait | 0 | 14 | 16 |
| own | 1 | 4 | 104 |
| after | 27 | 36 | 65 |
| frames a second | 5.7 | 4.2 | 2.4 |

Each frame steps the game by 100 ms at most, so at a median frame of 174 ms the game runs at a little
over half of real time.

Before 0.3.0, `67eaadf`, about two minutes, 511 frames: update 168 / 187 / 266 ms, draw 110 / 121 /
132 ms. The interval's median and 95th percentile fell in the last bucket, "250 or more", its worst
586 ms. The update and the draw took about 280 ms together at their medians, which gave **about 3.5
frames a second or fewer** then. That sum left out the system's part after the draw, which was not
timed yet; if it was about 28 ms then too, a frame took about 305 ms, nearer 3.3 frames a second.
That is an inference, not a measurement.

| Median, ms | Before 0.3.0 (`67eaadf`) | Predicted from the instruction counts | 0.3.0 (`3240dc0`) |
|:--|--:|--:|--:|
| update | 168 | about 95 | 74 (−56 %) |
| draw | 110 | about 77 | 73 (−34 %) |
| frames a second | 3.5 or fewer (3.3 to 3.5) | about 6 | 5.7 |

## Where a frame's time goes

Every millisecond of the interval now falls in one of the six times. That is bookkeeping: *after*
is whatever remains until the next timer call, so the pieces add up to the interval by construction
(in *Worst case* 74 + 73 + 0 + 1 + 27 = 175 ms at the medians, against 174). What matters is what
*after* holds.

**After is likely the system's work, not waiting.** *After* is about 27 to 30 ms at the median in
both runs. In *Worst case* the timer is already overdue when a frame ends, 174 ms against its 50.
Assuming an overdue repeating timer fires as soon as the system is free, which was not verified,
nothing is left to wait for: those 27 ms are the system's own work after the draw returns, likely
presenting the frame to the watch's 416 px screen. **This is an inference from the timed pieces**,
not something the watch reports; nothing in Connect IQ times the presentation itself.

**So play sits at the timer, with almost no slack.** A frame costs the update, the draw and about
28 ms of the system. In play that is 8 + 13 + 1 + 1 + 28 ≈ 51 ms at the medians, against the timer's
50. That is also the likely answer to the old question, why the median interval ran over the timer's
50 ms before 0.3.0: not a late timer, but the system's part after the draw, which with the game's
work filled more than the 50 ms. That leaves the game about 22 ms of each frame, and it already uses
them: 23 ms at the medians.

The other pieces are small. *Wait*, the system scheduling the draw, is 0 or 1 ms at the median.
*Own*, the instruments' work, is 1 ms at the median; its worst, 80 and 104 ms, is probably a frame
drawn while the *Frames* page was on the screen to be read, which the figures do not show.

## What the figures say

- **Play runs at the timer's rate.** At about 19.6 frames a second the game moves at its designed
  speed; at the 95th percentile, about 12.8, a frame is still under the 100 ms past which the game
  would slow.
- **Rocks make the update grow faster than the drawing.** From play to 32 rocks the update's median
  grows about 9 times and the draw's about 6 times; before 0.3.0 it was 17 and 7 times. In
  milliseconds the two are now about equal with 32 rocks, 74 and 73. Premium's rocks
  bounce off each other by default (*Rock against rock*: *Bounce*,
  [design 9.4](../design/DESIGN.md#94-rock-against-rock-premium)), and then every frame tests
  every pair of rocks: for 8 rocks 28 pairs, for 32 rocks 496. How many rocks were on the screen in
  play was not recorded, and the update is timed as a whole, so this is consistent with the pairs
  dominating the update at many rocks, not shown by it.
- **Lite does not pay for the pairs.** Its rocks pass through each other, as in the arcade original,
  so it tests no pair. It has not been measured on its own.
- **A real game stays away from the worst case.** A wave brings at most eight large rocks, and 32 on
  the screen at once means all eight split down to small ones before any of these is shot. The game
  also times its own frames: a wave that lost more than 2 % of its time to the 100 ms step holds the
  next wave to its number of rocks, and one that lost more than 5 % gives the next one rock fewer
  ([design 8.4](../design/DESIGN.md#84-the-cap-the-watch-sets)). A slower watch gets fewer rocks
  rather than a slower game.

## Frames with many rocks made cheaper

[#86](https://github.com/wkusnierczyk/garmin-rockits/issues/86), for release 0.3.0. The change was
made from instruction counts in the simulator, and then measured on the watch (above).

**How it was counted.** The simulator runs at the computer's speed, so its times say nothing about
a watch. But its watchdog counts the instructions a callback runs and stops the app at a fixed
number, 240,000 for the `epix2pro47mm`, the same on any computer. A scratch build of the development
build set up Premium's defaults in *Worst case* (32 rocks, 4 shots), played 40 frames, then in one
timer call ran one piece of a frame, followed by a loop that counted until the watchdog stopped it.
What the piece left of the budget, against the loop alone, is its cost, to about 230 instructions.
The scratch build is not in the repository; the method is the playbook's (`reference/performance.md`,
*Count a frame's instructions with the watchdog*,
[garmin-playbook#88](https://github.com/wkusnierczyk/garmin-playbook/pull/88)). In instructions for
one frame:

| Piece | Before | After |
|:--|--:|--:|
| update | 42,800 | 24,400 |
| rock against rock (*Bounce*) | 19,700 | 14,300 |
| shots against rocks | 16,700 | 3,800 |
| moving the rocks and shots | 2,700 | 2,700 |
| the shield looking ahead | 2,900 | 2,900 |
| the autopilot, all three assists on (not in the update above) | 3,200 | 3,200 |
| draw | 30,800 | 21,500 |
| the rocks' outlines | 28,300 | 19,000 |

**What changed**, none of it in what the game does or draws:

- **Shots against rocks**: each shot's path this frame has a box round it, and a rock whose centre
  is outside the box by more than the largest rock's reach is passed over before the exact test.
  It was the second dearest part of the update, and it fell by more than three quarters.
- **Rock against rock**: every pair is still tried, in the same order, but a box round each rock
  passes over the others far from it on one or two numbers before the exact test. What is left,
  about 29 instructions a pair, is mostly the loop over the 496 pairs itself; a grid was weighed
  and not built, since at 32 rocks its bookkeeping costs about what it would save.
- **Drawing the rocks**: the 11 vertices of an outline are written out rather than looped over,
  with everything they read in local variables first. Same arithmetic, same lines.

**How the game was kept the same.** The golden values and every unit test pass as before. Two tests
hold the new loops to copies of the old ones over random fields and the edges of reach (`ShotsTest`,
`PairsTest`), comparing every place, velocity, split and hit. A scratch
test played 600 frames of *Worst case* with rocks bouncing, 600 with rocks splitting and every assist
on, and two games, and printed every rock's place: the same, bit for bit, from the code before and
after. Frozen pictures of *Worst case* are the same, pixel for pixel.

**What it meant on the watch.** Before, the watch took about 3.9 µs per instruction of the update
and 3.6 of the draw in *Worst case*. At those rates the new counts predicted about 95 ms of update
and 77 of draw. The watch measured 74 and 73 ([above](#worst-case-32-rocks)). Those rates mix two
builds: the watch's run before was `67eaadf`, which predates the game's new look
([#120](https://github.com/wkusnierczyk/garmin-rockits/pull/120),
[#125](https://github.com/wkusnierczyk/garmin-rockits/pull/125): `Render.mc`, `ShipShape.mc`,
`Palette.mc`), while the counts before were taken on the code with it, just before #86.

- **The draw came out close to the prediction**, 73 ms against 77, about 3.4 µs an instruction.
- **The update did better than predicted**, 74 ms against 95, about 3.0 µs an instruction: its time
  fell 56 % where its count fell 43 %. So the time an instruction takes is not fixed. Why was not
  measured: the instructions the change removed may have been dearer than the average, the run
  before was at settings not recorded while the counts are at Premium's defaults, and the builds
  differ as above. That a count ranks the update's pieces as the watch would is an inference too:
  the pieces were never timed apart on the watch.
- **The frame rate landed near the prediction for a reason the prediction did not have.** The
  prediction, about 6 frames a second, added update and draw alone, about 172 ms. The watch spent
  147 ms on them and about 28 ms after the draw ([above](#where-a-frames-time-goes)), 175 ms in all:
  the update's gain over the prediction and the system's untimed part about cancel out.

Ordinary play, with fewer rocks, was not counted. The compiler's optimisation levels (`-O 2`,
`-O 3p`) were tried too and count the same.

## Memory and battery

- **Memory**: 101 of the 763 KB the watch gives the app, the same in play and in *Worst case*. That
  is the development build, instruments included. The store builds' code is smaller; their memory on
  the watch was not measured. Before 0.3.0 the development build used 95 KB (`67eaadf`), and 80 KB
  on `b4bf216`.
- **Battery**, coarse: the page shows the battery to 0.1 % and the time in whole minutes rounded
  down, so a short run gives only a range.
  - In play, −0.5 % in 4 minutes (the page's wall time since *Clear figures*, rounded down: 4 to
    5): **roughly 6 to 7.5 % an hour**, roughly 13 to 17 hours of play from a full charge. If the
    watch's own reading is finer than the 0.1 % shown, the same figures fit anything from about 5.4
    to 8.3 % an hour; if it moves in coarser steps, the range is wider. Before 0.3.0, −0.3 % in
    about three minutes gave roughly 6 % an hour (anything from about 4 to 7).
  - In *Worst case*, −0.4 % in 2 minutes by the page (2 to 3), nearly 3 by its frames, roughly:
    roughly 8.5 % an hour, and on the same terms anything from about 7 to 13.5. Too short a run to
    say whether many rocks drain the battery faster.

## What is not known

- **Other watches.** Only the epix Pro (Gen 2) 47 mm has been measured; the owner's fēnix 7X Solar
  has not. The Connect IQ simulator runs at the computer's speed whatever watch it imitates, so it
  cannot tell how fast another watch is, and Garmin publishes no speed figure for its watches. The
  owner asked Garmin for a simulator that models each watch's speed: [Simulator: model each device's
  speed, so performance can be tested before a device is in
  hand](https://forums.garmin.com/developer/connect-iq/i/bug-reports/simulator-model-each-device-s-speed-so-performance-can-be-tested-before-a-device-is-in-hand).
  Until then, the waves' cap is what adapts the game to a watch nobody has measured.
- **What the system does after the draw.** That *after* is the frame's presentation is inferred from
  the timed pieces (above), not seen, and assumes an overdue timer fires as soon as the system is
  free. Whether it costs the same on a smaller screen, or on a MIP
  screen, is not known.
- **Each part of the update.** The update is timed as a whole; how much of it is the rock pairs, and
  how much the assists (*Auto mode*'s shield looks ahead at every rock), is read from the simulator's
  instruction counts and from how it grows, not measured on the watch.
- **Other settings and screens.** Lite, tilt and touch steering, *Split*, and the assists switched
  off or on were not measured apart. Nor were the title and game-over screens: an earlier log, whose
  figures mixed them with play, suggested they run at about 10 frames a second, since their text is
  dear to draw. They have no game to keep at speed.
- **Battery against the watch at rest.** The drain was not compared with the watch idle on its own
  face, as [design 18.5](../design/DESIGN.md#185-performance-measured-and-published) asks.

## What comes next

Play now sits at the timer's 50 ms with almost no time to spare, so anything that makes an ordinary
frame dearer shows at once as a lower frame rate. Measure again after any change to the update or
the draw, and on a second watch when one is run
([#84](https://github.com/wkusnierczyk/garmin-rockits/issues/84)).

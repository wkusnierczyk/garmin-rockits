# Performance

How fast Rockits runs on a watch, how much memory and battery it takes, and how that was measured.
The figures come from one watch, the owner's epix Pro (Gen 2) 47 mm (`epix2pro47mm`); no other watch
has been measured yet.

In short:

- **In play, about 17.5 frames a second** at the median and about 11.6 at the 95th percentile,
  against the 20 the game's timer asks for. The game keeps its speed at that rate: only the motion
  is less smooth.
- **With 32 rocks on the screen, about 3.5 frames a second**, and the game itself runs at about a
  third of real time. That is the development build's *Worst case* scene. In a real game the waves
  stop growing before the watch gets there.
- **Memory**: 95 of the 763 KB the watch gives the app. **Battery**: roughly 6 % an hour of play.
- **Since then, frames with many rocks are cheaper**
  ([#86](https://github.com/wkusnierczyk/garmin-rockits/issues/86)): in the simulator, a *Worst
  case* frame runs about 38 % fewer instructions, the game itself unchanged. The figures above are
  from before; the watch is to be measured again in
  [#136](https://github.com/wkusnierczyk/garmin-rockits/issues/136).

## The target

The game asks the watch's timer for a frame every 50 ms, **20 frames a second at best**. Each frame
updates the game (`onTick`) and then draws it (`onUpdate`). The game steps by the time that has
really passed since the last frame, so it keeps the same speed at any frame rate down to 10 a
second. A frame longer than 100 ms (`Physics.DT_CLAMP`) steps the game by 100 ms only, so below 10
frames a second the game itself runs slower than real time, not only less smoothly ([design
4.2](../design/DESIGN.md#42-game-loop), [8.4](../design/DESIGN.md#84-the-cap-the-watch-sets)).

## How it was measured

On the owner's `epix2pro47mm`, with the development build of `67eaadf`, built with SDK 9.3.0, on
2026-12-13. The build's *Edition* row was at Premium. The run's settings were not recorded; as far
as anyone knows they were Premium's defaults. The development build carries instruments that the
store builds do not ([development](development.md#the-instruments)):

- *Clear figures* in the pause menu, then about two and a half minutes of play. Then *Instruments*
  at *Frames*, photographed.
- *Clear figures* again, then about two minutes of *Worst case*: 32 rocks and 4 shots, held there
  after every frame (a rock shot away comes back), with the ship safe. Then *Frames*, photographed.

For both, the owner was asked to keep *Instruments* off while playing and to switch to *Frames* only
to read it, since the page's own text costs drawing time in every frame.

Three times are recorded for every frame, in whole milliseconds from `System.getTimer()`:

- **the frame interval**: from one timer call to the next, the time a frame really takes;
- **update**: the work in the timer's call, `GameView.onTick`: the game's step, with its collisions,
  the assists and the backlight;
- **draw**: `Render.draw`, inside `GameView.onUpdate`.

Each is kept as a distribution, one bucket a millisecond up to 249 ms and one for 250 ms and over,
from which the *Frames* page reads the median, the 95th percentile (95 frames in 100 took no longer)
and the worst. The worst is exact; a median or a percentile in the last bucket reads 250 and means
"250 or more". The same figures go to the build's log, `GARMIN/Apps/LOGS/RockitsDev.TXT`, about once
a minute.

## In play

`67eaadf`, Premium, about two and a half minutes, 2,593 frames:

| ms | median | 95th percentile | worst |
|:--|--:|--:|--:|
| frame interval (the timer asks 50) | 57 | 86 | 206 |
| update | 10 | 21 | 36 |
| draw | 15 | 21 | 33 |
| frames a second | 17.5 | 11.6 | 4.9 |

When photographed, the waves' cap was at eight large rocks, its maximum, and the last wave had lost
0.0 % of its time to the 100 ms step ([design 8.4](../design/DESIGN.md#84-the-cap-the-watch-sets)).
How many rocks were on the screen was not recorded.

An earlier run agrees: `b4bf216`, 2026-12-12, about three minutes of play, 3,335 frames, four rocks
on the screen when photographed: interval 57 / 87 / 166 ms, update 8 / 24 / 75 ms, draw 16 / 29 / 52
ms (median / 95th percentile / worst).

## Worst case: 32 rocks

`67eaadf`, Premium, about two minutes of *Worst case*, 511 frames:

| ms | median | 95th percentile | worst |
|:--|--:|--:|--:|
| frame interval | 250 or more | 250 or more | 586 |
| update | 168 | 187 | 266 |
| draw | 110 | 121 | 132 |

The interval's median falls in the last bucket, so the *Frames* page cannot give it. The update and
the draw together take about 280 ms at their medians, so a frame takes about that: **about 3.5
frames a second**. That is a sum of medians, not a median itself, and the run's length, about two
minutes for 511 frames, is too rough to give a closer figure. Each frame steps the game by 100 ms at
most, so the game runs at about a third of real time. The log has three minute lines of the same
run, which agree: update 165 to 169 ms and draw 108 to 110 ms at the median, the worst interval
389 ms and then 586 ms.

## What the figures say

- **Play is smooth enough and keeps its speed.** At about 17.5 frames a second the game moves at its
  designed speed; at the 95th percentile, about 11.6, a frame is still under the 100 ms past which
  the game would slow.
- **The frame takes longer than its work.** In play the update and the draw take about 25 ms between
  them, half the timer's 50 ms, yet the median frame takes 57 ms. Why is not confirmed: the timer
  may fire late, the system may take time to bring the drawing to the screen, and part of each frame
  is not timed at all (below).
- **Rocks cost the update far more than the drawing.** From play to 32 rocks the update's median
  grows about 17 times and the draw's about 7 times. How many rocks were on the screen in play was
  not recorded. Premium's rocks bounce off each other by default (*Rock against rock*: *Bounce*,
  [design 9.4](../design/DESIGN.md#94-rock-against-rock-premium)), and then every frame tests
  every pair of rocks: for 8 rocks 28 pairs, for 32 rocks 496, about 18 times as many. So the
  figures are consistent with the pairs dominating the update at many rocks, growing with the square
  of the rocks, but they do not show it: the update is timed as a whole, and the run's settings were
  not recorded. The draw draws each rock once, so it grows with the rocks themselves.
- **Lite does not pay for the pairs.** Its rocks pass through each other, as in the arcade original,
  so it tests no pair. It has not been measured on its own.
- **A real game stays away from the worst case.** A wave brings at most eight large rocks, and 32 on
  the screen at once means all eight split down to small ones before any of these is shot. The game
  also times its own frames: a wave that lost more than 2 % of its time to the 100 ms step holds the
  next wave to its number of rocks, and one that lost more than 5 % gives the next one rock fewer
  ([design 8.4](../design/DESIGN.md#84-the-cap-the-watch-sets)). A slower watch gets fewer rocks
  rather than a slower game.

## Frames with many rocks made cheaper

[#86](https://github.com/wkusnierczyk/garmin-rockits/issues/86), for release 0.3.0. **The figures
on the watch are still to be measured again by the owner**, in
[#136](https://github.com/wkusnierczyk/garmin-rockits/issues/136); what follows was counted
in the simulator.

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

**What it should mean on the watch.** Before, the watch took about 3.9 µs per instruction of the
update and 3.6 of the draw in *Worst case*. That is consistent with its time following the
instructions closely, but it is an inference from one time for each, and the watch run's settings
were not recorded, while the counts are at Premium's defaults. If it holds, the simulator's counts
suggest *Worst case* at about 6 frames a second rather than 3.5. That is a prediction for the next
run on the watch,
[#136](https://github.com/wkusnierczyk/garmin-rockits/issues/136), not a measurement. Ordinary
play, with fewer rocks, was not counted. The compiler's optimisation levels (`-O 2`, `-O 3p`) were
tried too and count the same.

**The rest of the frame is timed now.** The development build's *Frames* page adds three lines,
which with the update and the draw make up the interval to a millisecond or two:

- **wait**: from the end of the timer's call to the start of the draw, the system scheduling the
  redraw;
- **own**: the instruments' own work after the draw, which holds *Worst case* and draws the page;
- **after**: from there to the next timer call: the system bringing the frame to the screen, and,
  when the work takes less than the timer's 50 ms, the wait for the timer.

A frame drawn twice has one *wait*, from its first draw, two *own* and one *after*, from its second.
The instruments' bookkeeping in the timer's call, with the log's summary once a minute, falls in
none of them. Reading these on the watch is
[#136](https://github.com/wkusnierczyk/garmin-rockits/issues/136).

## Memory and battery

- **Memory**: 95 of the 763 KB the watch gives the app, the same in play and in *Worst case*. That
  is the development build, instruments included. The store builds' code is smaller; their memory on
  the watch was not measured. On `b4bf216` the development build used 80 KB.
- **Battery**: −0.3 % in about three minutes since *Clear figures*, **roughly 6 % an hour** of play,
  so roughly 16 hours of play from a full charge. This is a rough figure from a short first run: the
  page shows the battery to 0.1 % and the time in whole minutes rounded down, so the same reading
  fits anything from about 3.5 to 7 % an hour.

## What is not known

- **Other watches.** Only the epix Pro (Gen 2) 47 mm has been measured; the owner's fēnix 7X Solar
  has not. The Connect IQ simulator runs at the computer's speed whatever watch it imitates, so it
  cannot tell how fast another watch is, and Garmin publishes no speed figure for its watches. The
  owner asked Garmin for a simulator that models each watch's speed: [Simulator: model each device's
  speed, so performance can be tested before a device is in
  hand](https://forums.garmin.com/developer/connect-iq/i/bug-reports/simulator-model-each-device-s-speed-so-performance-can-be-tested-before-a-device-is-in-hand).
  Until then, the waves' cap is what adapts the game to a watch nobody has measured.
- **Why a frame takes longer than the timer's 50 ms.** In the runs above not everything in a frame
  was timed: the development build's own bookkeeping after each drawing (`Probe.onDrawn`, which also
  keeps the *Worst case* scene full), and whatever the system does between the timer's call, the
  drawing and the screen. The development build now times these too (*wait*, *own* and *after*,
  above), but they have not been read on a watch yet (
  [#136](https://github.com/wkusnierczyk/garmin-rockits/issues/136)).
- **Each part of the update.** The update is timed as a whole; how much of it is the rock pairs, and
  how much the assists (*Auto mode*'s shield looks ahead at every rock), is read from how it grows,
  not measured.
- **Other settings and screens.** Lite, tilt and touch steering, *Split*, and the assists switched
  off or on were not measured apart. Nor were the title and game-over screens: an earlier log, whose
  figures mixed them with play, suggested they run at about 10 frames a second, since their text is
  dear to draw. They have no game to keep at speed.
- **Battery against the watch at rest.** The drain was not compared with the watch idle on its own
  face, as [design 18.5](../design/DESIGN.md#185-performance-measured-and-published) asks.

## What comes next

Frames with many rocks are cheaper since release 0.3.0 (above). Still to do, in
[#136](https://github.com/wkusnierczyk/garmin-rockits/issues/136):
measure again on the watch, play and *Worst case*, with the new *Frames* lines that split the rest
of the frame, and update this page with the figures.

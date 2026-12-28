# Settings

Every setting of Rockits. The controls they set are in [Controls](controls.md); the rules behind
them in [`design/DESIGN.md`](../design/DESIGN.md), [16](../design/DESIGN.md#16-settings).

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
| Buttons ▸ Customise layout A ▸ UP, START, DOWN, BACK | Turn left, Turn right, Thrust, Fire; *Reset to defaults* | the layout's, in [Controls](controls.md#buttons) | layout A's |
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

* **Control mode** opens a list of the modes your watch can play, the one in use reading *This one*.
  Choose one, and it is in use. A mode the edition or the watch's touch keeps from playing as it is
  has a word under it: *Premium* in Lite, on the modes only Premium plays, and *Touch disabled* in
  Premium, on Tilt and tap and Touch while the watch's touch is off (below). In Premium a mode
  marked *Touch disabled* can still be chosen; in Lite choosing a mode marked *Premium* does
  nothing, and the list stays open.
* **Lite** has the same menu: every setting is a locked row whose value reads Premium's default
  followed by `· Premium` (`32 · Premium`; *Auto-shield* reads `Off · Premium`, as Lite plays), and
  selecting it does nothing, but on *Control mode*, which shows its list. *Reset best score* works
  in both. Lite has no settings on the phone.
* **Rows that cannot act are hidden** on the watch, and come back in their place when they can: the
  four assists while *Auto mode* is off, *Shield recharge* and *Shield bounce* while there is no
  shield (*Shield recharge* with a permanent one too), *Thrust* and *Kick fires* in tilt and tap
  mode. *Control mode* offers tilt and tap only on a watch with an accelerometer, and Touch only on
  one with a touch screen, and is not shown on a watch with neither. *Shake restarts wave* is not
  shown on a watch without an accelerometer.
* **With the watch's touch turned off** (in its settings, or by its hot key, LIGHT and BACK on many
  watches), Premium's *Control mode* still offers both modes that use the screen, marked *Touch
  disabled* in its list, and its row names them for what is left: *Tilt and press* for tilt and
  tap, which then fires by its fire button alone, and *Touch (disabled)* for Touch, which then plays
  by the buttons. Lite's row never says disabled: on a watch with two buttons it reads `Touch ·
  Premium`. The phone's list keeps the names *Tilt and
  tap* and *Touch*, and plays them the same way. The game reads whether touch is on as the app
  starts, so a change made while it runs shows at its next start.
  [Controls](controls.md#with-touch-turned-off).
* **On a watch with two buttons**, START and BACK (the Venu 3 and 4, the vívoactive 5 and 6, the
  Approach S72; [Controls](controls.md#watches-with-two-buttons)): *Control mode* offers *Touch*, the
  default there, and *Tilt and tap*, not *Buttons*; the phone's list offers the same two there. Touch
  has no submenu there: START fires and BACK thrusts. Tilt and tap's submenu has *Nose up* alone: START
  fires and BACK levels, fixed, and the phone's *Tilt: level button* and *Tilt: fire button*, and its
  layouts' rows, do nothing there. Lite shows *Control mode* as `Touch · Premium`, which is how it
  plays there. The menu opens by holding BACK.
* **The phone's list** is flat: it has every setting, each layout's buttons (*Layout A: UP*) with a
  *reset* each, and the tilt and tap buttons (*Tilt: level button*). How a change there and one on
  the watch differ: [Controls](controls.md#changing-a-layout).
* **Reset best score**, the menu's last row, is an action, not a setting: it shows the best score as
  it stands (*Best 340*) and, once confirmed, starts the best over. From the title or game-over
  screen the best goes to 0; during a game, the game you paused to do it keeps its score, which
  becomes the best, and raises it as you play on.
* **About** is in the menu a long UP opens, not in *Settings*: the version, the build and a contact.

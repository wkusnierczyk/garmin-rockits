# Controls

How Rockits is played, in full: the button layouts and how Premium's change, what a long press does,
the *Fire* setting, the watch's own hot keys, and Premium's two other control modes, *Tilt and tap*
and *Touch*. A summary is in the README's [Controls](../README.md#controls), the settings in
[Settings](settings.md); the rules behind them are in
[`design/DESIGN.md`](../design/DESIGN.md), [6](../design/DESIGN.md#6-input) (input) and
[11](../design/DESIGN.md#11-tilt-steering) (tilt steering).

## Contents

* [Buttons](#buttons)
* [Changing a layout](#changing-a-layout)
* [Long presses and holds](#long-presses-and-holds)
* [Fire](#fire)
* [The watch's hot keys](#the-watchs-hot-keys)
* [Tilt and tap](#tilt-and-tap)
* [Touch](#touch)
* [With touch turned off](#with-touch-turned-off)
* [Watches with two buttons](#watches-with-two-buttons)
* [The menus](#the-menus)

## Buttons

Lite plays on the buttons of layout A, fixed. Premium has four layouts, A (its default), B, C and D,
in the table below. On the watch *Settings*, *Control mode* picks *Buttons*, with the submenu
*Buttons* under it: *Button layout*, and *Customise layout* for the current layout's four buttons.
LIGHT is always the watch's own.

| Button | Layout A (Lite, and Premium's default) | Layout B (Premium) | Layout C (Premium) | Layout D (Premium) |
|:--|:--|:--|:--|:--|
| UP | turns anticlockwise; hold for the menu | thrust: a tap kicks the ship forward; hold for the menu | the same as in B | turns clockwise, a step a press; hold for the menu |
| START | turns clockwise, a step a press | turns clockwise, a step a press | fires; hold to keep firing | the same as in C |
| DOWN | fires; hold to keep firing | turns anticlockwise; hold to keep turning | the same as in B | the same as in B |
| BACK | thrust: kicks the ship forward | fires; hold to keep firing | turns clockwise; hold to keep turning | the same as in A |

## Changing a layout

In Premium each layout is a preset: any of its buttons can be changed to *Turn left*, *Turn right*,
*Thrust* or *Fire*, on the phone or on the watch, and the preset reset to the table's.

Each action is always on exactly one button, so a layout is never without fire:

* **On the watch**, selecting a button lists the four actions, each with the button that has it now
  (*Now on DOWN*; the button's own reads *This button*), and choosing one swaps it with that button,
  the only one that changes. BACK leaves the list with nothing changed. *Reset to defaults* puts the
  layout's four buttons back to the table's at once.
* **On the phone**, a button set to another's action keeps it, and the other button takes the action
  left free when the game next reads the settings. Each layout has a *reset* there (*Layout A: reset*):
  set it to *Reset*, and the game puts the layout back to the table's when it reads the settings, and
  sets the row back to *Keep*.

## Long presses and holds

What a button does with a long press is the button's, whatever action it has:

* **UP**: a long UP always opens the menu, so on UP a turn is a step a press and fire has no
  autofire. Thrust on UP (layouts B and C, as they come) kicks when a short tap is let go, so that a long press can
  open the menu instead; Premium's *Kick fires* can make it kick on the press, taken back if the menu
  opens.
* **START**: a turn on START is a step a press too, since a long START is the watch's own on many
  watches. Fire on START keeps firing on a hold, for a watch whose long START does nothing else.
* **DOWN and BACK**: holds keep turning and firing. Thrust there kicks on the press.

## Fire

Premium's *Fire* setting is how to keep firing without a hold.

* **Single**, the default and Lite's, is the table's: a shot a press, and a hold keeps firing.
* **Continuous**: a press on the fire button, any button that fires in any layout, switches
  continuous fire on, a shot at once and then one every 0.22 s; the next press switches it off. On UP
  it comes on when a short press is let go, so that a long UP still opens the menu without firing.
  Pausing, losing the ship, a new game, a shake or a change of settings switch it off too; a new wave
  does not.

A tap of the screen in tilt and tap mode stays a single shot; in Touch mode it is the fire button's
press, as *Fire* says.

## The watch's hot keys

The watch's own hot keys come before the game, and a game cannot turn them off. If holding DOWN or
START, or pressing two buttons together, does something else on your watch (Do Not Disturb, the
controls menu, the lock, the touch screen), turn that hot key off in the watch's settings while you
play: layout A's autofire needs a long DOWN that does nothing else, and those of layouts C and D a
long START; or, in Premium, set *Fire* to *Continuous*, which needs no hold. If DOWN and START
together lock your watch, turning with DOWN while firing with START in layouts C and D locks it too.

The touch screen is off during a game, except in Premium's *Tilt and tap* mode, which fires by a tap,
and its *Touch* mode, which steers by the screen.

## Tilt and tap

Premium's second control mode: tilt the watch to turn, tip it away from you to thrust and towards you
to brake, and tap the screen to fire. *Nose up* can make tipping it towards you fire instead, as a
held fire button does, with no brake. The layout is not used then.

* **The level button**, START unless you choose another: a press takes the way you hold the watch
  now as level, so that the ship keeps still there.
* **The fire button**, DOWN unless you choose another: hold it to keep firing, except on UP; with
  *Fire* at *Continuous*, a press starts firing and the next stops it.
* The two are never the same button. On the watch, selecting one lists the four buttons, each with
  what it does now (*Fire button*, *Nothing*), and choosing the other's button swaps them; on the
  phone, the one set to the other's button keeps it, and the other takes the button it had when the
  game next reads the settings.
* The other two buttons do nothing, though a long UP still opens the menu.

On the watch, *Settings*, *Control mode* picks the mode, and the submenu under it (*Buttons* or
*Tilt and tap*) has that mode's settings: for tilt and tap, *Nose up*, *Level button* and *Fire
button*. On a watch without an accelerometer the mode is not offered.

## Touch

Premium's third control mode steers by the touch screen.

* **Drag** a finger sideways to turn the ship, like turning a dial: it turns as the finger moves,
  half a turn for a drag across the screen, and stops when the finger stops.
* **Swipe up** to kick, as the thrust button does, and **swipe down** to brake: each swipe down
  takes off the speed of one kick, down to a stop. A swipe counts when the finger lifts, and only if
  it went mostly up or down: one that went mostly sideways only turned the ship.
* **Tap** to fire; with *Fire* at *Continuous*, a tap starts firing and the next stops it.
* A swipe to the right does nothing in a game; the watch reads it as BACK, but the game keeps it.

The buttons keep the layout, so the game plays by them too, with touch switched off or alongside it,
and a long UP opens the menu; the submenu under *Control mode* is *Buttons*, with the layout. Touch
is not offered on a watch without a touch screen, the Forerunner 255 and the Instinct 3 AMOLED among
those listed.

## With touch turned off

A watch's touch screen can be turned off in its settings, or by a hot key (LIGHT and BACK together on
many watches). The game never turns it back on. In Premium both modes that use the screen stay in
*Control mode*, named for what is left of them (Lite's *Control mode* marks only *Premium*):

* **Tilt and press**, tilt and tap with touch off: tilt steers as before, and the fire button fires;
  a tap does nothing. It can be chosen as any mode.
* **Touch (disabled)**, Touch with touch off: stepping onto it shows it for three seconds, and it is
  not kept. A Touch chosen before touch went off, or on the phone, stays: the ship plays by the
  buttons of the layout, and the screen does nothing. On a watch with two buttons, nothing turns the
  ship then: START still fires and BACK still thrusts.

The title and game-over screens say what touch being off takes away: *Touch is off: no tap* in tilt
and tap, *Touch is off: buttons only* in Touch, and *Touch is off: no turning* in Touch on a watch
with two buttons. A mode chosen on the phone plays the same way. Turned off or on while the app
runs, the names follow when the settings menu opens and at each step of *Control mode*, and the
notes within about a second; a change made during a game shows once it is over, or in the menu.

## Watches with two buttons

The round touch watches with two buttons, START (the upper) and BACK (the lower), are played by touch
in both editions: the Venu 3 and 3S, the Venu 4, the vívoactive 5 and 6, and the Approach S72. There
is no UP or DOWN, so no layout of the table above.

| Action | Lite, and Premium's *Touch* (the default there) | Premium's *Tilt and tap* |
|:--|:--|:--|
| Turn | drag a finger sideways, like a dial | tilt the watch left or right |
| Thrust | swipe up, or a short press of BACK | tip it away from you |
| Brake | swipe down | tip it towards you (or fire, with *Nose up* at *Fire*) |
| Fire | tap the screen, or press START; hold START to keep firing, if a long START does nothing else on your watch | tap the screen, or press START |
| Level | | press BACK |
| Menu | hold BACK | hold BACK |

* **The menu** comes of holding BACK, on every screen: *Resume*, *Restart*, *Settings*, *About*,
  *Quit* in a game; *Settings*, *About*, *Quit* on the title and game-over screens. On the Venu 4,
  the vívoactive 6 and the Approach S72 the watch buzzes twice once BACK has been held 0.6 s: let go,
  and the menu opens. On the Venu 3 and 3S and the vívoactive 5 the watch's own long press opens it,
  after the time the watch takes. A BACK pressed within a second of the menu opening is taken as the
  hold's, so press it again to go back. A short BACK in a game thrusts, when it is let go; with
  Premium's *Kick fires* at *On press* it thrusts at once, and holding on for the menu takes that
  back.
* **Starting and leaving**: START or a tap starts a game. On the title and game-over screens, BACK
  (let go before the menu opens) or a swipe to the right leaves the app. In a game neither does:
  leave by *Quit* in the menu.
* **The touch screen stays on during a game**, since it is how the ship turns. If you have turned
  touch off on the watch, the game does not turn it back on, and START still fires and BACK still
  thrusts. With touch off, the title and game-over screens say *Touch is off: no turning* (*Touch is
  off: no tap* in tilt and tap), and Premium's *Control mode* reads *Touch (disabled)* and *Tilt and
  press*; turned off or on while the app runs, they follow without a restart ([With touch turned
  off](#with-touch-turned-off)).
* **A long START** may be your watch's own, a menu of controls as on many Garmin watches: then hold
  nothing, and press START for each shot, or set Premium's *Fire* to *Continuous*.
* In Premium, *Control mode* offers *Touch* and *Tilt and tap*, not *Buttons*. In tilt and tap, START
  fires and BACK levels, and the two cannot be changed there.

These watches have not been played on yet: the controls are checked in the simulator only, which
follows Garmin's description of each watch, not its firmware. If a long BACK, a long START or a
swipe does something else on your watch, say so on the issue tracker.

## The menus

Hold UP in a game to pause it (on a watch with two buttons, hold BACK): *Resume*, *Restart*, *Settings*, *About* and *Quit*. Hold UP on the
title or game-over screen for the menu there too: *Settings*, *About* and *Quit*, without starting a
game. BACK goes back to the screen. *About* shows the version, the build and a contact, from either
menu.

On the title and game-over screens, START (or a tap) starts a game, and BACK leaves the app.

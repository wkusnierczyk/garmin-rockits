import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;


// The touch screen: off while a game is played, unless tilt steering fires by a tap or the Touch
// control mode steers by it (design/DESIGN.md, 6.6). Switched only while the game has the screen:
// from its frames, and on a long UP before the pause menu opens. Never from the view's onHide, where
// the watch throws (#24); make check-touch holds the code to that. The game only ever turns touch
// off and back to what the player had: never on against a player who turned it off.
module Touch {

    // What the player has: whether touch is on, read when the game first switches touch or first
    // asks (read), so before the game has switched anything, and read again while the game has touch
    // as the player left it (refresh, #152). A test sets it.
    var start as Boolean? = null;
    // As last set here, and taken by the watch.
    var on as Boolean = true;
    // False after the watch threw, until the game's view shows again and retry() is called.
    var works as Boolean = true;
    // When the game's own switch was last taken (System.getTimer), or null: for settle ms after it a
    // reading may still be the switch's, not the player's, so refresh reads nothing (#152).
    var switchedAt as Number? = null;
    // How long after the game's own switch refresh waits, in milliseconds; a test sets it.
    var settle as Number = 1000;

    // A test's stand-ins for the watch (#148): the two readings read() takes, null reading the
    // watch's; and, not null, the switches set() asks for, each taken as the watch would, the watch
    // left alone.
    var eventsReading as Boolean? = null;
    var screenReading as Boolean? = null;
    var asked as Array<Boolean>? = null;

    // The notes the screens between games show while touch is disabled (6.6, 6.7, #148), by the mode
    // played: none; Touch on a two-button watch, whose ship cannot turn then; Touch on a five-button
    // one, whose buttons keep the layout; tilt and tap, which fires by its button alone.
    const NO_NOTE = 0;
    const NO_TURNING = 1;
    const BUTTONS_ONLY = 2;
    const NO_TAP = 3;

    // What the player had, at the first call (#148). Off by either of two readings: the watch's touch
    // events switched off (getTouchEventsConfiguration), and the watch saying it has no touch screen
    // in use (isTouchScreen), which is false on a touch screen turned off in the watch's settings or by
    // its hot key, and on a product with none. Both are read before the game switches touch, so neither
    // is the game's own switching. A change the player makes later is taken by refresh.
    function read() as Void {
        if (start != null) {
            return;
        }
        take();
    }

    // What the player has now (#152): both readings again, but only while the game has touch as the
    // player left it, on == start. Then they are the player's: with start false the game never
    // switched touch, and with it true the game last asked for it on. While the game has switched it
    // off, in play, they are its own: isTouchScreen follows the game's configureTouchEvents there
    // (owner's epix2pro47mm, SDK 9.3.1, af71db5, 2026-12-28, proved), so nothing is read; nor for
    // the settle after the game's own switch, when the watch may not have caught up, nor after the
    // watch threw, its touch then unknown. Never at a frame in play, where getDeviceSettings would
    // allocate (4.1): the settings menu, Control mode's step, a game's start, the game's view as it
    // shows and the screens between games call it. A change the player makes within the settle of
    // the game's own switch (game over, the long UP) is taken at the first read after it, the next
    // frame's between games or the open menu's next poll (#154), not at a START or a menu step inside
    // it. Nothing to read on a product without a touch screen, which
    // marks nothing. The game asks for no switch here: a reading that turned on finds the watch's
    // touch on already, and one that turned off is the player's, which set never undoes. Whether it
    // read; declining allocates nothing, so a caller may ask again at once.
    function refresh() as Boolean {
        if (start == null) {
            read();
            return true;
        }
        if (!works || on != start || !Layouts.touchScreen()) {
            return false;
        }
        var at = switchedAt;
        if (at != null && System.getTimer() - at < settle) {
            return false;
        }
        take();
        return true;
    }

    // The two readings taken: start, and on with it, the watch's touch being as the player has it.
    function take() as Void {
        var enabled = eventsReading;
        if (enabled == null) {
            enabled = true;
            if (WatchUi has :getTouchEventsConfiguration) {
                try {
                    enabled = WatchUi.getTouchEventsConfiguration()[:enabled] != false;
                } catch (e) {
                }
            }
        }
        var screen = screenReading;
        if (screen == null) {
            screen = System.getDeviceSettings().isTouchScreen;
        }
        start = (enabled as Boolean) && (screen as Boolean);
        on = start as Boolean;
    }

    // Whether the watch has a touch screen and its player turned touch off (#148): then the Touch and
    // tilt and tap modes are still offered and played, under names that say so, and the screens
    // between games say what is lost. Never on a product without a touch screen, which has no such
    // mode to mark.
    function disabled() as Boolean {
        if (!Layouts.touchScreen()) {
            return false;
        }
        read();
        return start == false;
    }

    // The note for a game played by cfg, one of NO_NOTE to NO_TAP.
    function note(cfg as Config) as Number {
        if (!disabled()) {
            return NO_NOTE;
        }
        if (cfg.tilt) {
            return NO_TAP;
        }
        if (cfg.touch) {
            return Layouts.twoButtons() ? NO_TURNING : BUTTONS_ONLY;
        }
        return NO_NOTE;
    }

    function set(want as Boolean) as Void {
        // A test's stand-in switches on any product, one without the call too (fr255).
        var spy = asked;
        if (!works || (spy == null && !(WatchUi has :configureTouchEvents))) {
            return;
        }
        read();
        var next = want && (start as Boolean);
        if (next == on) {
            return;
        }
        if (spy != null) {
            spy.add(next);
            on = next;
            switchedAt = System.getTimer();
            return;
        }
        try {
            // A false leaves it as it was, to be asked again on the next frame.
            if (WatchUi.configureTouchEvents({:enabled => next} as WatchUi.TouchEventSettings)) {
                on = next;
                switchedAt = System.getTimer();
            }
        } catch (e) {
            works = false;
        }
    }

    // The game's view shows again: a watch that threw is asked again.
    function retry() as Void {
        works = true;
    }

}

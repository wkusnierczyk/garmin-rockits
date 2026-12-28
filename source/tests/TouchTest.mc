import Toybox.Lang;
import Toybox.Test;


(:test)
class TouchTest {

    // A player who had touch off keeps it off: the game never turns it on (6.6). The module's state
    // is put back after.
    (:test)
    static function touchStaysOffForAPlayerWhoTurnedItOff(logger as Test.Logger) as Boolean {
        var start = Touch.start;
        var on = Touch.on;
        Touch.start = false;
        Touch.on = false;
        Touch.set(true);
        Test.assert(!Touch.on);
        Touch.start = start;
        Touch.on = on;
        return true;
    }

    // Touch is disabled where the watch has a touch screen and its player turned touch off; never on
    // a product without one (#148).
    (:test)
    static function touchIsDisabledOnlyOnATouchScreenTurnedOff(logger as Test.Logger) as Boolean {
        try {
            Check.touch(true, true);
            Test.assert(Touch.disabled());
            Check.touch(true, false);
            Test.assert(!Touch.disabled());
            Check.touch(false, true);
            Test.assert(!Touch.disabled());
            Check.touch(false, false);
            Test.assert(!Touch.disabled());
        } finally {
            Check.touchOn();
        }
        return true;
    }

    // The screens between games say what touch turned off takes away, by the mode played (6.6, 6.7,
    // #148): Touch on a five-button watch keeps the buttons, on a two-button one cannot turn, and tilt
    // and tap fires by its button alone; buttons mode, touch on, or no touch screen, no note.
    (:test)
    static function theNoteSaysWhatTouchTurnedOffTakes(logger as Test.Logger) as Boolean {
        try {
            Check.five();
            var cfg = new Config();
            Check.touch(true, true);
            Check.equal(Touch.note(cfg), Touch.NO_NOTE, "buttons");
            cfg.touch = true;
            Check.equal(Touch.note(cfg), Touch.BUTTONS_ONLY, "Touch on five buttons");
            TwoButtonTest.two(false);
            Check.equal(Touch.note(cfg), Touch.NO_TURNING, "Touch on two buttons");
            cfg.touch = false;
            cfg.tilt = true;
            Check.equal(Touch.note(cfg), Touch.NO_TAP, "tilt and tap on two buttons");
            Check.five();
            Check.equal(Touch.note(cfg), Touch.NO_TAP, "tilt and tap on five buttons");
            Check.touch(true, false);
            Check.equal(Touch.note(cfg), Touch.NO_NOTE, "touch on");
            Check.touch(false, true);
            Check.equal(Touch.note(cfg), Touch.NO_NOTE, "no touch screen");
        } finally {
            TwoButtonTest.own();
            Check.touchOn();
        }
        return true;
    }

}

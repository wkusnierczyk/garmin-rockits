import Toybox.Lang;
import Toybox.System;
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

    // The two readings from the watch, as Touch.read takes them (#148): each read with nothing read
    // before, the watch's switch stood in for, so that the test reaches the code that reads them.
    private static function fresh(events as Boolean, screen as Boolean) as Void {
        Layouts.touch = true;
        Touch.start = null;
        Touch.on = true;
        Touch.works = true;
        Touch.eventsReading = events;
        Touch.screenReading = screen;
        Touch.asked = [] as Array<Boolean>;
    }

    private static function own() as Void {
        Touch.eventsReading = null;
        Touch.screenReading = null;
        Touch.asked = null;
        Check.touchOn();
    }

    // Either reading off makes touch disabled, both on not.
    (:test)
    static function eitherReadingOffDisablesTouch(logger as Test.Logger) as Boolean {
        try {
            fresh(true, true);
            Test.assert(!Touch.disabled());
            fresh(false, true);
            Test.assert(Touch.disabled());
            fresh(true, false);
            Test.assert(Touch.disabled());
            fresh(false, false);
            Test.assert(Touch.disabled());
        } finally {
            own();
        }
        return true;
    }

    // The readings are taken once, before the game's own switching: a reading that follows the game
    // turning touch off in play changes nothing.
    (:test)
    static function theReadingIsKeptFromBeforeTheGameSwitches(logger as Test.Logger) as Boolean {
        try {
            fresh(true, true);
            Touch.set(false);
            Test.assertEqual((Touch.asked as Array<Boolean>).toString(), [false].toString());
            // The watch now reports what the game did.
            Touch.eventsReading = false;
            Touch.screenReading = false;
            Test.assert(!Touch.disabled());
            Touch.set(true);
            Test.assertEqual((Touch.asked as Array<Boolean>).toString(), [false, true].toString());
        } finally {
            own();
        }
        return true;
    }

    // With either first reading off the game never asks for touch on, nor needs to turn it off.
    (:test)
    static function theGameNeverAsksForTouchOnWhenItWasOff(logger as Test.Logger) as Boolean {
        try {
            for (var i = 0; i < 2; i++) {
                fresh(i != 0, i == 0);
                Touch.set(true);
                Touch.set(false);
                Touch.set(true);
                Check.equal((Touch.asked as Array<Boolean>).size(), 0, "switches asked for");
                Test.assert(!Touch.on);
                // Turned on later by the player, it is still read as off until the next start.
                Touch.eventsReading = true;
                Touch.screenReading = true;
                Touch.set(true);
                Check.equal((Touch.asked as Array<Boolean>).size(), 0, "switches asked for after");
                Test.assert(Touch.disabled());
            }
        } finally {
            own();
        }
        return true;
    }

    // The build-time touch screen is the device definition's, which the simulator replays as
    // isTouchScreen with touch on (#148): the six without one, fr255 among them, have none, the
    // others one. Holds monkey.jungle's no-touch mapping to the definitions on whatever product the
    // tests run on.
    (:test)
    static function theTouchScreenIsTheDefinitions(logger as Test.Logger) as Boolean {
        Layouts.touch = null;
        Test.assertEqual(Layouts.touchScreen(), System.getDeviceSettings().isTouchScreen);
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

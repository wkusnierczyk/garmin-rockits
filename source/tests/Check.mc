import Toybox.Lang;
import Toybox.Test;


// What the tests share.
(:test)
module Check {

    // Float arithmetic has 24 bits, so a place is right to about this.
    const CLOSE = 0.0001;

    // The message is built only on failure: building it every time is most of a long test.
    function near(got as Float, want as Float, within as Float, what as String) as Void {
        var off = got - want;
        if (off > within || off < -within) {
            Test.assertMessage(false, what + ": " + got + ", not " + want);
        }
    }

    // A five-button watch from here on, whatever the watch the tests run on: the tests written for
    // the layouts call it first, so that they hold on a two-button product too (6.7, #44). A test of
    // two buttons sets its own (TwoButtonTest.two).
    function five() as Void {
        Layouts.two = false;
        Layouts.heldMenu = false;
    }

    // The watch's touch screen from here on, whatever the watch the tests run on and whatever its
    // player had (#148): screen, whether it has one, the build-time fact (Layouts.touch), and off,
    // whether its player has its touch turned off (Touch.start, and the readings Touch.refresh takes
    // again, #152, so that the menu's reading keeps it). A test of a watch whose touch is off sets it,
    // and touchOn() after.
    function touch(screen as Boolean, off as Boolean) as Void {
        Layouts.touch = screen;
        Touch.start = !off;
        Touch.on = !off;
        Touch.eventsReading = true;
        Touch.screenReading = !off;
    }

    // The watch's own touch screen, its touch on: what the tests of the menu's names expect. The
    // readings stand in for the watch's too, so that a test reads touch on whatever the simulator has.
    function touchOn() as Void {
        Layouts.touch = null;
        Touch.start = true;
        Touch.on = true;
        Touch.eventsReading = true;
        Touch.screenReading = true;
    }

    function equal(got as Number, want as Number, what as String) as Void {
        if (got != want) {
            Test.assertMessage(false, what + ": " + got + ", not " + want);
        }
    }

    // A game under way with an empty field and no wave due, by the given settings.
    function emptyGame(cfg as Config) as Game {
        var g = new Game(1);
        g.configure(cfg);
        g.newGame();
        g.w.clear();
        g.waveT = 1000.0;
        g.invT = 0.0;
        return g;
    }

    // A rock put by hand: no spin, and past its grace period.
    function rock(g as Game, size as Number, x as Float, y as Float, vx as Float, vy as Float) as Number {
        g.w.addRock(g.rng, size, x, y, vx, vy, 0.0);
        return g.w.rocks - 1;
    }

    function run(g as Game, frames as Number, dt as Float) as Void {
        for (var i = 0; i < frames; i++) {
            g.update(dt);
        }
    }

}

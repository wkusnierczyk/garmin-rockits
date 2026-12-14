import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;
import Toybox.WatchUi;


// The round touch watches with two buttons, START and BACK (design/DESIGN.md, 3.1, 6.2, 6.6, #44): a
// drag turns, a swipe up kicks and down brakes, a tap or START fires, a short BACK kicks and a held
// BACK opens the menu, in every edition; on the title and game-over screens a short BACK leaves at
// its release. Each test plays such a watch, whatever the one it runs on, and puts the watch's own
// answer back after, so that the other tests see the watch they run on.
(:test)
class TwoButtonTest {

    // A two-button watch, whose firmware sends a menu for a held BACK or not, from here on.
    static function two(firmwareMenu as Boolean) as Void {
        Layouts.two = true;
        Layouts.heldMenu = firmwareMenu;
    }

    // The watch's own answers again.
    static function own() as Void {
        Layouts.two = null;
        Layouts.heldMenu = null;
    }

    // A game in play on a two-button watch, with Lite's values there.
    static function game() as Game {
        return Check.emptyGame(new Config());
    }

    // Lite's values on a two-button watch: Touch mode, START firing and BACK kicking, the kick on a
    // short release; tilt and tap's buttons START firing and BACK levelling, fixed (owner,
    // 2026-12-14). A layout cannot move them. A five-button watch keeps layout A.
    (:test)
    static function liteOnTwoButtons(logger as Test.Logger) as Boolean {
        try {
            two(false);
            var cfg = new Config();
            Test.assert(cfg.touch);
            Test.assert(!cfg.tilt);
            Test.assertEqual(cfg.buttons.toString(), [Input.NONE, Input.FIRE, Input.NONE, Input.KICK].toString());
            Test.assert(!cfg.kickOnPress);
            Check.equal(cfg.tiltFire, Layouts.START, "tilt's fire");
            Check.equal(cfg.tiltLevel, Layouts.BACK, "tilt's level");
            cfg.setLayout(Config.LAYOUT_B);
            Test.assertEqual(cfg.buttons.toString(), [Input.NONE, Input.FIRE, Input.NONE, Input.KICK].toString());
            var input = new Input(Check.emptyGame(cfg));
            Check.equal(input.actionOf(WatchUi.KEY_ENTER), Input.FIRE, "START");
            Check.equal(input.actionOf(WatchUi.KEY_ESC), Input.KICK, "BACK");
            Check.equal(input.actionOf(WatchUi.KEY_UP), Input.NONE, "no UP");
            Check.equal(input.actionOf(WatchUi.KEY_DOWN), Input.NONE, "no DOWN");
        } finally {
            own();
        }
        Layouts.two = false;
        try {
            var cfg = new Config();
            Test.assert(!cfg.touch);
            Test.assertEqual(cfg.buttons.toString(), Layouts.defaults(Config.LAYOUT_A).toString());
        } finally {
            own();
        }
        return true;
    }

    // A short BACK kicks at its release, a long one not; START fires on the press and a hold
    // autofires, as on any button off the menu button.
    (:test)
    static function backKicksOnAShortReleaseAndStartFires(logger as Test.Logger) as Boolean {
        try {
            two(false);
            var g = game();
            var input = new Input(g);
            Test.assert(input.pressed(WatchUi.KEY_ESC, 1000));
            Check.near(g.vy, 0.0, 0.0, "pressed");
            Test.assert(input.back());
            input.released(WatchUi.KEY_ESC, 1300);
            Check.near(g.vy, -0.18, Check.CLOSE, "released in time");
            Test.assert(!input.leaves());
            input.pressed(WatchUi.KEY_ESC, 2000);
            input.released(WatchUi.KEY_ESC, 2400);
            Check.near(g.vy, -0.18, Check.CLOSE, "too long");
            input.pressed(WatchUi.KEY_ENTER, 3000);
            Check.equal(g.w.bullets, 1, "START fires");
            Test.assert(g.heldFire);
            input.released(WatchUi.KEY_ENTER, 3100);
            Test.assert(!g.heldFire);
        } finally {
            own();
        }
        return true;
    }

    // Where the firmware sends no menu, a BACK held 0.6 s opens it, once, and takes back the kick
    // its press made with Kick fires at On press; the release after it kicks nothing. Where it sends
    // one, the game leaves the hold to it.
    (:test)
    static function aHeldBackIsTheMenu(logger as Test.Logger) as Boolean {
        try {
            two(false);
            var g = game();
            var input = new Input(g);
            input.pressed(WatchUi.KEY_ESC, 1000);
            Test.assert(!input.held(1599));
            // The buzz, once; the menu only at the release.
            Test.assert(input.held(1600));
            Test.assert(!input.held(1700));
            Test.assert(!input.opensMenu());
            input.released(WatchUi.KEY_ESC, 1800);
            Test.assert(input.opensMenu());
            Test.assert(!input.opensMenu());
            Test.assert(!input.leaves());
            Test.assert(input.menu());
            Check.near(g.vy, 0.0, 0.0, "no kick after the menu");
            // A short one opens nothing.
            input.pressed(WatchUi.KEY_ESC, 2000);
            input.released(WatchUi.KEY_ESC, 2300);
            Test.assert(!input.opensMenu());
            g.vy = 0.0;
            var cfg = new Config();
            cfg.kickOnPress = true;
            g.configure(cfg);
            input.pressed(WatchUi.KEY_ESC, 3000);
            Check.near(g.vy, -0.18, Check.CLOSE, "kicked on the press");
            Test.assert(input.held(3600));
            input.released(WatchUi.KEY_ESC, 3700);
            Test.assert(input.opensMenu());
            input.menu();
            Check.near(g.vy, 0.0, 0.000001, "undone");
        } finally {
            own();
        }
        try {
            two(true);
            var input = new Input(game());
            input.pressed(WatchUi.KEY_ESC, 1000);
            Test.assert(!input.held(5000));
        } finally {
            own();
        }
        return true;
    }

    // On the title and game-over screens a BACK whose onBack comes while it is down is kept, and its
    // short release leaves; held, it opens the menu and leaves nothing. One whose onBack comes after
    // the release, and a swipe to the right, leave at once. In play nothing leaves.
    (:test)
    static function backLeavesAtItsReleaseBetweenGames(logger as Test.Logger) as Boolean {
        try {
            two(false);
            var g = game();
            g.state = Game.OVER;
            var input = new Input(g);
            Test.assert(!input.pressed(WatchUi.KEY_ESC, 1000));
            Test.assert(input.back());
            Test.assert(!input.leaves());
            input.released(WatchUi.KEY_ESC, 1200);
            Test.assert(input.leaves());
            Test.assert(!input.leaves());
            // Held: the menu, at the release, and nothing leaves.
            input.pressed(WatchUi.KEY_ESC, 2000);
            Test.assert(input.back());
            Test.assert(input.held(2600));
            input.released(WatchUi.KEY_ESC, 2700);
            Test.assert(!input.leaves());
            Test.assert(input.opensMenu());
            input.menu();
            // The onBack after the release.
            input.pressed(WatchUi.KEY_ESC, 3000);
            input.released(WatchUi.KEY_ESC, 3100);
            Test.assert(!input.leaves());
            Test.assert(!input.back());
            // A swipe to the right.
            Test.assert(!input.back());
            // In play.
            g.state = Game.PLAY;
            input.pressed(WatchUi.KEY_ESC, 4000);
            Test.assert(input.back());
            input.released(WatchUi.KEY_ESC, 4100);
            Test.assert(!input.leaves());
        } finally {
            own();
        }
        return true;
    }

    // The pause menu a held BACK opened swallows the hold's one onBack, within BACK_SWALLOW, once;
    // on a five-button watch it swallows none.
    (:test)
    static function theMenuSwallowsTheHoldsBack(logger as Test.Logger) as Boolean {
        var app = Application.getApp() as App;
        var held = new PauseMenuDelegate(app, 1000);
        Test.assert(held.swallows(1500));
        Test.assert(!held.swallows(1600));
        Test.assert(!new PauseMenuDelegate(app, 1000).swallows(1000 + PauseMenuDelegate.BACK_SWALLOW));
        Test.assert(!new PauseMenuDelegate(app, null).swallows(1000));
        return true;
    }

    // Lite's Touch there: a drag turns, a swipe up kicks, a swipe down brakes, a tap fires.
    (:test)
    static function liteSteersByTouch(logger as Test.Logger) as Boolean {
        try {
            two(true);
            var g = game();
            var input = new Input(g);
            input.width = TouchModeTest.WIDTH;
            TouchModeTest.dragBy(input, 0, 200, TouchModeTest.WIDTH, 0, 16);
            Check.equal(g.h, 16, "half a turn");
            input.drag(WatchUi.DRAG_TYPE_START, 200, 300);
            input.drag(WatchUi.DRAG_TYPE_CONTINUE, 200, 100);
            input.drag(WatchUi.DRAG_TYPE_STOP, 200, 100);
            Test.assert(input.swipe(WatchUi.SWIPE_UP));
            Check.near(g.vy, 0.18, Check.CLOSE, "kicked, heading down");
            input.drag(WatchUi.DRAG_TYPE_START, 200, 100);
            input.drag(WatchUi.DRAG_TYPE_CONTINUE, 200, 300);
            input.drag(WatchUi.DRAG_TYPE_STOP, 200, 300);
            Test.assert(input.swipe(WatchUi.SWIPE_DOWN));
            Check.near(g.vy, 0.0, Check.CLOSE, "braked");
            Test.assert(input.tap());
            Check.equal(g.w.bullets, 1, "a tap fires");
        } finally {
            own();
        }
        return true;
    }

}

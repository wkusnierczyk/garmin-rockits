import Toybox.Lang;
import Toybox.Test;
import Toybox.WatchUi;


// The Touch control mode (design/DESIGN.md, 6.6): a drag turns the ship like a dial, a swipe up
// kicks and a swipe down brakes at the lift, a tap fires, and the buttons keep their layout.
(:test)
class TouchModeTest {

    // The epix Pro's width, which the tests' figures are worked out for.
    static const WIDTH = 416;

    static function touchGame(headings as Number) as Game {
        var cfg = new Config();
        cfg.touch = true;
        cfg.headings = headings;
        return Check.emptyGame(cfg);
    }

    static function inputOf(g as Game) as Input {
        var input = new Input(g);
        input.width = WIDTH;
        return input;
    }

    // A drag from (x, y) by dx and dy, in moves of the given pixels across, then its stop.
    static function dragBy(input as Input, x as Number, y as Number, dx as Number, dy as Number, steps as Number) as Void {
        input.drag(WatchUi.DRAG_TYPE_START, x, y);
        for (var i = 1; i <= steps; i++) {
            input.drag(WatchUi.DRAG_TYPE_CONTINUE, x + dx * i / steps, y + dy * i / steps);
        }
        input.drag(WatchUi.DRAG_TYPE_STOP, x + dx, y + dy);
    }

    // A drag across the screen's width turns half a turn, either way, whatever the heading steps:
    // 16 of 32, 32 of 64, 8 of 16. A still finger turns nothing more.
    (:test)
    static function aDragAcrossTheScreenTurnsHalfATurn(logger as Test.Logger) as Boolean {
        Check.five();
        var counts = [16, 32, 64] as Array<Number>;
        for (var c = 0; c < counts.size(); c++) {
            var n = counts[c];
            var g = touchGame(n);
            var input = inputOf(g);
            dragBy(input, 0, 200, WIDTH, 0, 16);
            Check.equal(g.h, n / 2, "to the right, of " + n);
            dragBy(input, WIDTH, 200, -WIDTH, 0, 16);
            Check.equal(g.h, 0, "and back, of " + n);
            // Half the width to the left, then the finger held still.
            input.drag(WatchUi.DRAG_TYPE_START, 300, 200);
            input.drag(WatchUi.DRAG_TYPE_CONTINUE, 300 - WIDTH / 2, 200);
            Check.equal(g.h, n - n / 4, "a quarter turn to the left, of " + n);
            input.drag(WatchUi.DRAG_TYPE_CONTINUE, 300 - WIDTH / 2, 200);
            input.drag(WatchUi.DRAG_TYPE_STOP, 300 - WIDTH / 2, 200);
            Check.equal(g.h, n - n / 4, "a still finger, of " + n);
        }
        return true;
    }

    // The travel is kept in fractions of a step: at 32 steps a step is 26 pixels on 416, so 13 turns
    // nothing and the next 13 a step; the rest of a drag is dropped at its end.
    (:test)
    static function theTravelIsKeptInFractions(logger as Test.Logger) as Boolean {
        Check.five();
        var g = touchGame(32);
        var input = inputOf(g);
        input.drag(WatchUi.DRAG_TYPE_START, 100, 200);
        input.drag(WatchUi.DRAG_TYPE_CONTINUE, 113, 200);
        Check.equal(g.h, 0, "half a step");
        input.drag(WatchUi.DRAG_TYPE_CONTINUE, 126, 200);
        Check.equal(g.h, 1, "a step");
        input.drag(WatchUi.DRAG_TYPE_CONTINUE, 139, 200);
        input.drag(WatchUi.DRAG_TYPE_CONTINUE, 126, 200);
        Check.equal(g.h, 1, "half a step each way");
        input.drag(WatchUi.DRAG_TYPE_CONTINUE, 100, 200);
        Check.equal(g.h, 0, "back a step");
        input.drag(WatchUi.DRAG_TYPE_STOP, 87, 200);
        Check.equal(g.h, 0, "half a step to the left");
        // A new drag starts from nothing: another half step to the left turns nothing.
        input.drag(WatchUi.DRAG_TYPE_START, 200, 200);
        input.drag(WatchUi.DRAG_TYPE_CONTINUE, 187, 200);
        input.drag(WatchUi.DRAG_TYPE_STOP, 187, 200);
        Check.equal(g.h, 0, "the half step before is gone");
        return true;
    }

    // Until the finger is 0.06 R from where it landed, 12.48 pixels on 416, it turns nothing; then a
    // mostly sideways drag turns, from where it landed, and a mostly vertical one never turns.
    (:test)
    static function theAxisLocksAfterTheFirstTravel(logger as Test.Logger) as Boolean {
        Check.five();
        var g = touchGame(32);
        var input = inputOf(g);
        input.drag(WatchUi.DRAG_TYPE_START, 200, 200);
        input.drag(WatchUi.DRAG_TYPE_CONTINUE, 212, 205);
        Test.assertMessage(!g.touchTurning, "not yet a turn");
        input.drag(WatchUi.DRAG_TYPE_CONTINUE, 226, 200);
        Check.equal(g.h, 1, "a turn, with the travel before the lock");
        Test.assertMessage(g.touchTurning, "the player steers");
        // Locked as a turn, the finger going up turns nothing more, and its swipe up kicks nothing.
        input.drag(WatchUi.DRAG_TYPE_CONTINUE, 226, 100);
        input.drag(WatchUi.DRAG_TYPE_STOP, 226, 60);
        Check.equal(g.h, 1, "up after the lock");
        Test.assertMessage(!g.touchTurning, "the lift ends it");
        Test.assert(input.swipe(WatchUi.SWIPE_UP));
        Check.near(g.vy, 0.0, 0.0, "a turn's swipe up");
        // Mostly vertical: sideways after it turns nothing, and its swipe up kicks.
        g.h = 0;
        input.drag(WatchUi.DRAG_TYPE_START, 200, 300);
        input.drag(WatchUi.DRAG_TYPE_CONTINUE, 208, 285);
        input.drag(WatchUi.DRAG_TYPE_CONTINUE, 300, 250);
        input.drag(WatchUi.DRAG_TYPE_STOP, 300, 200);
        Check.equal(g.h, 0, "a slide turns nothing");
        Test.assertMessage(!g.touchTurning, "nor steers");
        Test.assert(input.swipe(WatchUi.SWIPE_UP));
        Check.near(g.vy, -Physics.KICK, Check.CLOSE, "a slide's swipe up kicks");
        // A swipe with no drag before it kicks too.
        Test.assert(input.swipe(WatchUi.SWIPE_UP));
        Check.near(g.vy, -2 * Physics.KICK, Check.CLOSE, "a swipe with no drag");
        return true;
    }

    // A swipe up kicks, as the thrust button does, with its flame; a swipe down takes a kick's speed
    // off, toward zero and stopping there, the direction kept. With thrust off a swipe up does
    // nothing; a swipe to the left does nothing.
    (:test)
    static function swipesKickAndBrake(logger as Test.Logger) as Boolean {
        Check.five();
        var g = touchGame(32);
        var input = inputOf(g);
        g.h = 8;
        input.swipe(WatchUi.SWIPE_UP);
        Check.near(g.vx, Physics.KICK, Check.CLOSE, "a kick to the right");
        Test.assertMessage(g.flameT > 0.0, "its flame");
        input.swipe(WatchUi.SWIPE_UP);
        g.h = 0;
        input.swipe(WatchUi.SWIPE_DOWN);
        Check.near(g.vx, 2 * Physics.KICK - Physics.BRAKE, Check.CLOSE, "braked, still to the right");
        Check.near(g.vy, 0.0, Check.CLOSE, "whatever the heading");
        input.swipe(WatchUi.SWIPE_DOWN);
        Check.near(g.vx, 0.0, 0.0, "stopped");
        input.swipe(WatchUi.SWIPE_DOWN);
        Check.near(g.vx, 0.0, 0.0, "and stays stopped");
        Check.near(g.vy, 0.0, 0.0, "not backwards");
        input.swipe(WatchUi.SWIPE_LEFT);
        Check.equal(g.h, 0, "a swipe to the left");
        Check.near(g.vy, 0.0, 0.0, "nor moves");
        var cfg = new Config();
        cfg.touch = true;
        cfg.thrust = false;
        g.configure(cfg);
        input.swipe(WatchUi.SWIPE_UP);
        Check.near(g.vy, 0.0, 0.0, "no kick with thrust off");
        // While the ship is down nothing happens.
        cfg = new Config();
        cfg.touch = true;
        g.configure(cfg);
        g.state = Game.DYING;
        Test.assert(input.swipe(WatchUi.SWIPE_UP));
        Check.near(g.vy, 0.0, 0.0, "the ship down");
        return true;
    }

    // With the kick on UP and Kick fires on press, undo on menu (6.5): UP held kicks, a swipe down
    // brakes, and the menu the long press opens takes back only what is left of the kick, so the ship
    // does not drift backwards (Codex on #81).
    (:test)
    static function theMenuUndoesOnlyWhatTheBrakeLeft(logger as Test.Logger) as Boolean {
        Check.five();
        var cfg = new Config();
        cfg.touch = true;
        cfg.setLayout(Config.LAYOUT_B);
        cfg.kickOnPress = true;
        var g = Check.emptyGame(cfg);
        var input = inputOf(g);
        input.pressed(WatchUi.KEY_UP, 0);
        Check.near(g.vy, -Physics.KICK, Check.CLOSE, "kicked on the press");
        input.swipe(WatchUi.SWIPE_DOWN);
        Check.near(g.vy, 0.0, 0.0, "braked to a stop");
        Test.assert(input.menu());
        Check.near(g.vx, 0.0, 0.0, "still, across");
        Check.near(g.vy, 0.0, 0.0, "still, not backwards");
        // Moving before the kick: two kicks' speed, a brake takes a third off, the menu takes back the
        // kick's share of what is left, leaving the speed from before scaled the same.
        g.vy = -Physics.KICK;
        input.pressed(WatchUi.KEY_UP, 1000);
        input.swipe(WatchUi.SWIPE_DOWN);
        input.menu();
        Check.near(g.vy, -Physics.KICK / 2, Check.CLOSE, "the speed from before, braked by its share");
        return true;
    }

    // A tap fires, once a tap; with Fire at Continuous a tap switches continuous fire on, with a
    // shot, and the next off.
    (:test)
    static function aTapFires(logger as Test.Logger) as Boolean {
        Check.five();
        var g = touchGame(32);
        var input = inputOf(g);
        Test.assert(input.tap());
        Check.equal(g.w.bullets, 1, "a shot");
        Check.run(g, 2, 0.05);
        input.tap();
        Check.equal(g.w.bullets, 2, "another");
        Check.run(g, 6, 0.05);
        Check.equal(g.w.bullets, 2, "and no more");
        var cfg = new Config();
        cfg.touch = true;
        cfg.continuousFire = true;
        g.configure(cfg);
        g.w.clear();
        Check.run(g, 2, 0.05);
        input.tap();
        Test.assertMessage(g.fireOn, "continuous fire on");
        Check.equal(g.w.bullets, 1, "with a shot");
        Check.run(g, 5, 0.05);
        Check.equal(g.w.bullets, 2, "and another 0.22 s later");
        input.tap();
        Test.assertMessage(!g.fireOn, "and off");
        return true;
    }

    // In other modes touch does not steer: a drag turns nothing and a swipe is not the game's.
    (:test)
    static function touchSteersInTouchModeAlone(logger as Test.Logger) as Boolean {
        Check.five();
        var g = Check.emptyGame(new Config());
        var input = inputOf(g);
        dragBy(input, 0, 200, WIDTH, 0, 8);
        Check.equal(g.h, 0, "a drag with buttons");
        Test.assert(!input.swipe(WatchUi.SWIPE_UP));
        Check.near(g.vy, 0.0, 0.0, "a swipe up with buttons");
        Test.assert(!input.tap());
        Check.equal(g.w.bullets, 0, "a tap with buttons");
        return true;
    }

    // The buttons keep the layout in Touch mode, and a long UP opens the menu, taking back its turn.
    (:test)
    static function theButtonsKeepTheirLayout(logger as Test.Logger) as Boolean {
        Check.five();
        var g = touchGame(32);
        var input = inputOf(g);
        Check.equal(input.actionOf(WatchUi.KEY_UP), Input.LEFT, "UP");
        Check.equal(input.actionOf(WatchUi.KEY_ENTER), Input.RIGHT, "START");
        Check.equal(input.actionOf(WatchUi.KEY_DOWN), Input.FIRE, "DOWN");
        Check.equal(input.actionOf(WatchUi.KEY_ESC), Input.KICK, "BACK");
        input.pressed(WatchUi.KEY_ESC, 0);
        Check.near(g.vy, -Physics.KICK, Check.CLOSE, "BACK kicks");
        Test.assert(input.back());
        input.released(WatchUi.KEY_ESC, 50);
        input.pressed(WatchUi.KEY_UP, 100);
        Check.equal(g.h, 31, "UP turns");
        Test.assert(input.menu());
        Check.equal(g.h, 0, "and the menu turns it back");
        return true;
    }

    // A swipe to the right comes as onBack with no press of BACK before it. One ending a drag begun in
    // play stays the game's even if the game ended before the lift; one begun on the game-over screen
    // leaves the app, as the BACK key pressed there does.
    (:test)
    static function aSwipesBackIsToldFromTheKeys(logger as Test.Logger) as Boolean {
        Check.five();
        var g = touchGame(32);
        var input = inputOf(g);
        input.drag(WatchUi.DRAG_TYPE_START, 100, 200);
        input.drag(WatchUi.DRAG_TYPE_CONTINUE, 204, 200);
        Check.equal(g.h, 4, "the drag turned");
        g.state = Game.OVER;
        input.drag(WatchUi.DRAG_TYPE_STOP, 300, 200);
        Test.assertMessage(input.back(), "the swipe of a drag begun in play");
        Check.equal(g.h, 4, "and does nothing");
        input.drag(WatchUi.DRAG_TYPE_START, 100, 200);
        input.drag(WatchUi.DRAG_TYPE_STOP, 300, 200);
        Test.assertMessage(!input.back(), "a swipe on the game-over screen leaves");
        input.pressed(WatchUi.KEY_ESC, 1000);
        Test.assertMessage(!input.back(), "and so does the key");
        // In play, after a drag, the key's onBack is the key's: it kicks on its press, and stays.
        g.newGame();
        g.invT = 0.0;
        input.drag(WatchUi.DRAG_TYPE_START, 100, 200);
        input.drag(WatchUi.DRAG_TYPE_STOP, 100, 200);
        g.state = Game.OVER;
        input.pressed(WatchUi.KEY_ESC, 2000);
        Test.assertMessage(!input.back(), "the key pressed on the game-over screen leaves");
        return true;
    }

    // A press of BACK whose onBack never came, then the game's screen gone (release): the next swipe
    // to the right is still a swipe, kept as the end of a drag begun in play.
    (:test)
    static function aBackPressWithoutItsBackIsForgotten(logger as Test.Logger) as Boolean {
        Check.five();
        var g = touchGame(32);
        var input = inputOf(g);
        g.state = Game.OVER;
        input.pressed(WatchUi.KEY_ESC, 0);
        input.release();
        g.newGame();
        input.drag(WatchUi.DRAG_TYPE_START, 100, 200);
        input.drag(WatchUi.DRAG_TYPE_CONTINUE, 300, 200);
        g.state = Game.OVER;
        input.drag(WatchUi.DRAG_TYPE_STOP, 300, 200);
        Test.assertMessage(input.back(), "the swipe of a drag begun in play, not the key");
        return true;
    }

}

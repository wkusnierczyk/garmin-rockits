import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;
import Toybox.WatchUi;


(:test)
class DevTest {

    // The switch reaches every seam, both ways (design/DESIGN.md, 17.1).
    (:test)
    static function theSwitchChangesEdition(logger as Test.Logger) as Boolean {
        Test.assertEqual(Application.loadResource(Rez.Strings.AppName) as String, "Rockits Dev");
        var g = new Game(1);
        for (var i = 0; i < 2; i++) {
            Edition.toggle();
            g.rebuild();
            var premium = Edition.isPremium();
            Test.assertEqual(g.shield instanceof Shield, premium);
            Test.assertEqual(g.pilot instanceof Autopilot, premium);
            Test.assertEqual(g.rockPhysics instanceof RockPhysics, premium);
            Test.assertEqual(g.selfHit instanceof SelfHit, premium);
            Test.assertEqual(g.motion instanceof Motion, premium);
            Test.assertEqual(g.cfg instanceof PremiumConfig, premium);
        }
        return true;
    }

    (:test)
    static function frameTimesAsADistribution(logger as Test.Logger) as Boolean {
        var stats = new FrameStats("test");
        stats.clear();
        for (var i = 1; i <= 100; i++) {
            stats.add(i);
        }
        stats.add(4000);
        Check.equal(stats.total(), 101, "frames");
        Check.equal(stats.within(0.5), 51, "median");
        Check.equal(stats.within(0.95), 96, "95th");
        stats.save();
        Test.assertEqual(new FrameStats("test").text(), "51 / 96 / 4000");
        stats.clear();
        return true;
    }

    (:test)
    static function theWorstCaseRuns(logger as Test.Logger) as Boolean {
        var g = new Game(1);
        g.newGame();
        new Probe().worstCase(g);
        Check.equal(g.w.rocks, 32, "rocks");
        Check.run(g, 40, 0.05);
        return true;
    }

    // The Sensor page runs the accelerometer listener whatever tilt and shake are set to.
    (:test)
    static function theSensorPageListens(logger as Test.Logger) as Boolean {
        var motion = new LoggedMotion();
        LoggedMotion.logging = false;
        Test.assert(!motion.listens());
        LoggedMotion.logging = true;
        Test.assert(motion.listens());
        LoggedMotion.logging = false;
        return true;
    }

    // The load is held, frame after frame, whatever the shots destroy, and a restart ends it.
    (:test)
    static function theWorstCaseIsHeld(logger as Test.Logger) as Boolean {
        var g = new Game(1);
        g.newGame();
        var probe = new Probe();
        probe.worstCase(g);
        var shot = 0;
        for (var i = 0; i < 200; i++) {
            var before = g.score;
            g.update(0.05);
            if (g.score != before) {
                shot++;
            }
            probe.hold(g);
            Check.equal(g.w.rocks, 32, "rocks after frame " + i);
            Check.equal(g.w.bullets, World.BULLETS, "bullets after frame " + i);
        }
        Test.assertMessage(shot > 0, "the shots hit nothing, so nothing was put back");
        g.newGame();
        probe.hold(g);
        Check.equal(g.w.rocks, 0, "rocks after a restart");
        return true;
    }

    // The touch probe's figures: swipes by direction, and from the finger landing to the swipe, the
    // flick and the meaning of the same touch, each once per touch and only within PAIR of it.
    (:test)
    static function theTouchProbePairsATouch(logger as Test.Logger) as Boolean {
        var t = new TouchTally();
        t.down(1000);
        t.move(1020);
        t.move(1050);
        t.meaning(TouchTally.NEXT_PAGE, 1100);
        t.swipe(TouchTally.UP, 1120);
        t.up(1130);
        t.flick(1140);
        // A second swipe and flick of the same touch are counted, not paired.
        t.swipe(TouchTally.UP, 1200);
        t.flick(1210);
        t.down(2000);
        t.up(2090);
        t.swipe(TouchTally.LEFT, 2300);
        // Too long after its touch to be its swipe.
        t.down(3000);
        t.swipe(TouchTally.RIGHT, 3000 + TouchTally.PAIR + 1);
        Check.equal(t.swipes[TouchTally.UP], 2, "up");
        Check.equal(t.swipes[TouchTally.LEFT], 1, "left");
        Check.equal(t.swipes[TouchTally.RIGHT], 1, "right");
        Check.equal(t.swipes[TouchTally.DOWN], 0, "down");
        Check.equal(t.drags, 3, "drags");
        Check.equal(t.moves, 2, "moves");
        // Gaps 20, 30, 80 and 90.
        Check.equal(t.gapMs(), 55, "gap");
        Check.equal(t.toSwipe.n, 2, "swipes paired");
        Check.equal(t.toSwipe.median(), 120, "swipe median");
        Check.equal(t.toSwipe.worst, 300, "swipe worst");
        Check.equal(t.toFlick.n, 1, "flicks paired");
        Check.equal(t.toFlick.worst, 140, "flick");
        Check.equal(t.toMeaning.median(), 100, "meaning");
        Check.equal(t.counts[TouchTally.FLICK], 2, "flicks");
        Check.equal(t.counts[TouchTally.NEXT_PAGE], 1, "next page");
        return true;
    }

    // A meaning a key made is the key's, unless a touch came between: then it is the touch's.
    (:test)
    static function theTouchProbeTellsKeysFromTouches(logger as Test.Logger) as Boolean {
        var t = new TouchTally();
        t.key(TouchTally.BACK);
        Test.assert(t.meaning(TouchTally.BACK, 0));
        Test.assert(!t.meaning(TouchTally.BACK, 0));
        t.key(TouchTally.SELECT);
        t.count(TouchTally.TAP);
        Test.assert(!t.meaning(TouchTally.SELECT, 0));
        t.key(TouchTally.MENU);
        t.down(0);
        Test.assert(!t.meaning(TouchTally.MENU, 0));
        Check.equal(t.counts[TouchTally.KEYED], 1, "keyed");
        Check.equal(t.counts[TouchTally.BACK], 1, "back");
        Check.equal(t.counts[TouchTally.SELECT], 1, "select");
        Check.equal(t.counts[TouchTally.MENU], 1, "menu");
        Check.equal(t.counts[TouchTally.TAP], 1, "tap");
        return true;
    }

    // The lower median, the worst and the count go on past the times kept.
    (:test)
    static function aLatencyKeepsItsOrder(logger as Test.Logger) as Boolean {
        var l = new Latency();
        Check.equal(l.median(), -1, "empty");
        Test.assertEqual(l.text(), "-");
        l.add(300);
        l.add(100);
        l.add(200);
        l.add(400);
        Check.equal(l.median(), 200, "median");
        for (var i = 0; i < Latency.SIZE; i++) {
            l.add(1000 + i);
        }
        l.add(5);
        Check.equal(l.n, Latency.SIZE + 5, "count");
        Check.equal(l.worst, 1000 + Latency.SIZE - 1, "worst");
        // The four first, then 1000 on: the 32nd of 64 is 1027.
        Check.equal(l.median(), 1000 + (Latency.SIZE - 1) / 2 - 4, "median of those kept");
        return true;
    }

    // The row switches touch on in play, in this build alone, and every callback has a name in the
    // log.
    (:test)
    static function theTouchProbesRow(logger as Test.Logger) as Boolean {
        var g = new Game(1);
        var probe = new Probe();
        Test.assert(!new NoProbe().touch());
        Test.assert(!probe.touch());
        var item = new WatchUi.MenuItem("Touch probe", "Off", :devTouch, null);
        Test.assert(probe.onRow(item, g));
        Test.assert(probe.touch());
        var meanings = [:onBack, :onMenu, :onSelect, :onNextPage, :onPreviousPage, :onNextMode,
            :onPreviousMode] as Array<Symbol>;
        for (var i = 0; i < meanings.size(); i++) {
            probe.onTouch(meanings[i], null);
        }
        var keys = [:onKeyPressed, :onKeyReleased, :onKey] as Array<Symbol>;
        for (var i = 0; i < keys.size(); i++) {
            probe.onInput(keys[i], WatchUi.KEY_ESC);
        }
        Test.assert(probe.onRow(item, g));
        Test.assert(!probe.touch());
        return true;
    }

}

import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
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

    // The touch probe's figures: swipes by direction, and from the finger landing to each kind of
    // answer, the first of its kind from that touch alone: while the finger is down or within LIFTED
    // of its lifting, and within PAIR of its landing.
    (:test)
    static function theTouchProbePairsATouch(logger as Test.Logger) as Boolean {
        var t = new TouchTally();
        t.down(1000);
        t.move(1020);
        t.move(1050);
        t.meaning(TouchTally.NEXT_PAGE, 1100);
        t.swipe(TouchTally.UP, 1120);
        Check.equal(t.lag, 120, "the swipe's time");
        t.up(1130);
        t.flick(1140);
        // A second swipe and flick of the same touch are counted, not timed.
        t.swipe(TouchTally.UP, 1200);
        Check.equal(t.lag, -1, "a second swipe");
        t.flick(1210);
        // Too long after the lifting to be that touch's.
        t.meaning(TouchTally.BACK, 1231);
        Check.equal(t.lag, -1, "a late onBack");
        t.down(2000);
        t.up(2090);
        t.swipe(TouchTally.LEFT, 2150);
        // Too long after its landing, though the finger is still down.
        t.down(3000);
        t.swipe(TouchTally.RIGHT, 3000 + TouchTally.PAIR + 1);
        // A tap's onSelect, after its drag.
        t.down(5000);
        t.up(5040);
        t.meaning(TouchTally.SELECT, 5050);
        t.count(TouchTally.TAP);
        Check.equal(t.swipes[TouchTally.UP], 2, "up");
        Check.equal(t.swipes[TouchTally.LEFT], 1, "left");
        Check.equal(t.swipes[TouchTally.RIGHT], 1, "right");
        Check.equal(t.swipes[TouchTally.DOWN], 0, "down");
        Check.equal(t.drags, 4, "drags");
        Check.equal(t.moves, 2, "moves");
        // Gaps 20, 30, 80, 90 and 40.
        Check.equal(t.gapMs(), 52, "gap");
        var swipe = t.lags[TouchTally.TO_SWIPE];
        Check.equal(swipe.n, 2, "swipes timed");
        Check.equal(swipe.median(), 120, "swipe median");
        Check.equal(swipe.worst, 150, "swipe worst");
        Check.equal(t.lags[TouchTally.TO_FLICK].n, 1, "flicks timed");
        Check.equal(t.lags[TouchTally.TO_FLICK].worst, 140, "flick");
        Check.equal(t.lags[TouchTally.TO_PAGE].median(), 100, "page");
        Check.equal(t.lags[TouchTally.TO_BACK].n, 0, "back");
        Check.equal(t.lags[TouchTally.TO_SELECT].median(), 50, "select");
        Check.equal(t.counts[TouchTally.FLICK], 2, "flicks");
        Check.equal(t.counts[TouchTally.BACK], 1, "backs");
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

    // The row switches touch on in play, in this build alone; with it off, only onBack and onMenu
    // reach the log, as before the probe, and nothing is counted.
    (:test)
    static function theTouchProbesRow(logger as Test.Logger) as Boolean {
        var g = new Game(1);
        g.newGame();
        var probe = new Probe();
        probe.onDrawn(DevTest.screen(), g, 0);
        Test.assert(!new NoProbe().touch());
        Test.assert(!probe.touch());
        var logged = probe.logged;
        probe.onTouch(:onSelect, null);
        probe.onTouch(:onNextPage, null);
        Check.equal(probe.logged, logged, "lines with the probe off");
        probe.onTouch(:onBack, null);
        probe.onTouch(:onMenu, null);
        Check.equal(probe.logged, logged + 2, "onBack and onMenu with the probe off");
        Check.equal(probe.tally.counts[TouchTally.BACK], 0, "counted with the probe off");
        var item = new WatchUi.MenuItem("Touch probe", "Off", :devTouch, null);
        Test.assert(probe.onRow(item, g));
        Test.assert(probe.touch());
        Test.assert(probe.onRow(item, g));
        Test.assert(!probe.touch());
        return true;
    }

    // In play with the probe on: a BACK press's onBack is the key's; a drag's moves go to the log at
    // most every MOVE_EVERY, all counted, and the onBack and the swipe that follow its stop are timed
    // from its start; every meaning has a name and a count.
    (:test)
    static function theTouchProbeInPlay(logger as Test.Logger) as Boolean {
        var g = new Game(1);
        g.newGame();
        var probe = new Probe();
        Test.assert(probe.onRow(new WatchUi.MenuItem("Touch probe", "Off", :devTouch, null), g));
        probe.onDrawn(DevTest.screen(), g, 0);
        var t = probe.tally;
        probe.onInput(:onKeyPressed, WatchUi.KEY_ESC);
        probe.onTouch(:onBack, null);
        Check.equal(t.counts[TouchTally.KEYED], 1, "BACK's onBack");
        Check.equal(t.counts[TouchTally.BACK], 0, "BACK's onBack as a gesture's");
        probe.dragged(WatchUi.DRAG_TYPE_START, [200, 200] as [Number, Number], 10000);
        var logged = probe.logged;
        for (var i = 0; i < 10; i++) {
            probe.dragged(WatchUi.DRAG_TYPE_CONTINUE, [200 - 10 * i, 200] as [Number, Number], 10000 + 10 * i);
        }
        probe.dragged(WatchUi.DRAG_TYPE_STOP, [100, 200] as [Number, Number], 10100);
        // The first move, the one 50 ms on, and the stop.
        Check.equal(probe.logged - logged, 3, "drag lines");
        Check.equal(t.moves, 10, "moves");
        Check.equal(t.drags, 1, "drags");
        probe.meant(:onBack, 10120);
        probe.swiped(TouchTally.LEFT, 10130);
        Check.equal(t.counts[TouchTally.BACK], 1, "a swipe's onBack");
        Check.equal(t.swipes[TouchTally.LEFT], 1, "left");
        Check.equal(t.lags[TouchTally.TO_BACK].median(), 120, "to back");
        Check.equal(t.lags[TouchTally.TO_SWIPE].median(), 130, "to swipe");
        var meanings = [:onBack, :onMenu, :onSelect, :onNextPage, :onPreviousPage, :onNextMode,
            :onPreviousMode] as Array<Symbol>;
        for (var i = 0; i < meanings.size(); i++) {
            probe.meant(meanings[i], 50000);
        }
        var kinds = [TouchTally.MENU, TouchTally.SELECT, TouchTally.NEXT_PAGE, TouchTally.PREVIOUS_PAGE,
            TouchTally.NEXT_MODE, TouchTally.PREVIOUS_MODE] as Array<Number>;
        for (var i = 0; i < kinds.size(); i++) {
            Check.equal(t.counts[kinds[i]], 1, "meaning " + kinds[i]);
        }
        Check.equal(t.counts[TouchTally.BACK], 2, "backs");
        probe.clicked(:onTap, [208, 208] as [Number, Number], 30000);
        probe.clicked(:onHold, [208, 208] as [Number, Number], 31000);
        probe.clicked(:onRelease, [208, 208] as [Number, Number], 32000);
        probe.flicked(270, 120, 900.0, [80, 208] as [Number, Number], 33000);
        Check.equal(t.counts[TouchTally.TAP] + t.counts[TouchTally.HOLD] + t.counts[TouchTally.RELEASE]
            + t.counts[TouchTally.FLICK], 4, "taps, holds, releases and flicks");
        return true;
    }

    // The Touch page fits the round screen with a margin, every figure at its longest, as it is
    // drawn: the lines centred one under another in the smallest font.
    (:test)
    static function theTouchPageFits(logger as Test.Logger) as Boolean {
        var dc = DevTest.screen();
        var probe = new Probe();
        var t = probe.tally;
        t.down(0);
        t.move(99);
        for (var i = 0; i < 4; i++) {
            t.swipes[i] = 99;
        }
        for (var i = 0; i < TouchTally.KINDS; i++) {
            t.counts[i] = 99;
        }
        t.drags = 99;
        t.moves = 9999;
        for (var i = 0; i < 99; i++) {
            t.lags[TouchTally.TO_SWIPE].add(9999);
            t.lags[TouchTally.TO_BACK].add(9999);
        }
        var lines = probe.touchPage();
        // The longest first line, where the watch cannot say whether touch is on.
        lines[0] = "touch asked off, no probe";
        var font = Graphics.FONT_XTINY;
        var height = dc.getFontHeight(font);
        var size = dc.getWidth();
        var r = size / 2;
        var top = (dc.getHeight() - lines.size() * height) / 2;
        for (var i = 0; i < lines.size(); i++) {
            // The row's edge farther from the centre is where the circle is narrowest.
            var a = (top + i * height - r).abs();
            var b = (top + (i + 1) * height - r).abs();
            var d = a > b ? a : b;
            var room = 2 * Math.sqrt(r * r - d * d) - 2 * 12;
            var width = dc.getTextWidthInPixels(lines[i], font);
            Test.assertMessage(width <= room, "\"" + lines[i] + "\" is " + width + " px, room " + room.toNumber());
        }
        return true;
    }

    // A screen-sized drawing surface.
    static function screen() as Graphics.Dc {
        var size = System.getDeviceSettings().screenWidth;
        return (Graphics.createBufferedBitmap({ :width => size, :height => size }).get() as Graphics.BufferedBitmap).getDc();
    }

}

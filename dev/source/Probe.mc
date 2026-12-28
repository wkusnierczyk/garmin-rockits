import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Sensor;
import Toybox.System;
import Toybox.WatchUi;


// The development build's instruments, which are the hardware probes of design/DESIGN.md 18.3:
// the frames' times, the raw input events, the accelerometer, a worst-case scene, and the touch
// screen's events in play. Each has a screen of its own over the game, to photograph, as well as
// lines in the log.
class Probe extends NoProbe {

    // What shows over the game.
    private static const PAGES = ["Off", "Fps", "Frames", "Input", "Sensor", "Touch"] as Array<String>;
    private static const TOUCH_PAGE = 5;
    // What the log calls each callback.
    private static const NAMES = {
        :onKeyPressed => "press", :onKeyReleased => "release", :onKey => "key",
        :onTap => "tap", :onMenu => "menu", :onBack => "back",
        :onSwipe => "swipe", :onFlick => "flick", :onDrag => "drag", :onHold => "hold",
        :onRelease => "touch release", :onSelect => "select", :onNextPage => "next page",
        :onPreviousPage => "previous page", :onNextMode => "next mode", :onPreviousMode => "previous mode"
    } as Dictionary<Symbol, String>;
    // The meanings the touch probe counts, by callback.
    private static const MEANINGS = {
        :onBack => TouchTally.BACK, :onMenu => TouchTally.MENU, :onSelect => TouchTally.SELECT,
        :onNextPage => TouchTally.NEXT_PAGE, :onPreviousPage => TouchTally.PREVIOUS_PAGE,
        :onNextMode => TouchTally.NEXT_MODE, :onPreviousMode => TouchTally.PREVIOUS_MODE
    } as Dictionary<Symbol, Number>;
    // A drag's moves go to the log no closer together than this, in milliseconds, the first and the
    // stop always; all of them are counted.
    private static const MOVE_EVERY = 50;
    private static const EVENTS = 9;
    // Milliseconds between the log's summaries.
    private static const SUMMARY = 60000;

    private var _page as Number = 0;
    private var _interval as FrameStats = new FrameStats("interval");
    private var _update as FrameStats = new FrameStats("update");
    private var _draw as FrameStats = new FrameStats("draw");
    // The rest of the frame, which neither update nor draw takes in (#86): from the end of the timer's
    // call to the start of the draw, the instruments' own work after the draw, and from there to the
    // next timer call. With the update and the draw they make up the interval, to a millisecond or two
    // a frame.
    private var _wait as FrameStats = new FrameStats("wait");
    private var _own as FrameStats = new FrameStats("own");
    private var _after as FrameStats = new FrameStats("after");
    // When the last timer call ended, or -1 once a draw has taken it as its wait's start: a frame
    // drawn twice has one wait, from its first draw, and one not drawn has none. When the last draw's
    // instruments were done, or -1 once a timer call has taken it as its after's start: a frame drawn
    // twice adds own twice and has one after, from its second draw. onFrame's own work, the log's
    // summary once a minute among it, falls in no figure: it is between update and wait.
    private var _tickEnd as Number = -1;
    private var _drawnEnd as Number = -1;
    private var _recent as Float = 50.0;
    private var _summaryAt as Number = 0;
    private var _events as Array<String> = [] as Array<String>;
    private var _eventAt as Number = 0;
    // Frames with a reading, and those whose reading was a new one: how fresh getInfo() is.
    private var _readings as Number = 0;
    private var _fresh as Number = 0;
    private var _accel as Array<Number> = [0, 0, 0] as Array<Number>;
    private var _battery as Float = -1.0;
    private var _since as Number = 0;
    // The touch probe: touch kept on in play, off until the row turns it on, and its figures.
    private var _touch as Boolean = false;
    var tally as TouchTally = new TouchTally();
    // Whether a game is in play, as of the last frame drawn: only then is a touch counted.
    private var _playing as Boolean = false;
    // Lines written to the log by the input events, which a test counts.
    var logged as Number = 0;
    // The drag's moves so far, and when one last went to the log.
    private var _moves as Number = 0;
    private var _moveAt as Number = 0;

    function initialize() {
        NoProbe.initialize();
        _since = System.getTimer();
    }

    function onStop() as Void {
        summary();
        _interval.save();
        _update.save();
        _draw.save();
        _wait.save();
        _own.save();
        _after.save();
    }

    // A gap while the view was hidden is no part of a frame.
    function onShow() as Void {
        _tickEnd = -1;
        _drawnEnd = -1;
    }

    function onFrame(interval as Number, update as Number) as Void {
        var end = System.getTimer();
        if (_drawnEnd >= 0) {
            // The timer's call began update ms ago.
            _after.add(end - update - _drawnEnd);
            _drawnEnd = -1;
        }
        _interval.add(interval);
        _update.add(update);
        _recent += (interval - _recent) * 0.05;
        if (_battery < 0.0) {
            _battery = System.getSystemStats().battery;
        }
        if (_page == 4) {
            read();
        }
        var now = System.getTimer();
        if (now - _summaryAt > SUMMARY) {
            _summaryAt = now;
            summary();
        }
        _tickEnd = System.getTimer();
    }

    private function read() as Void {
        var accel = Sensor.getInfo().accel;
        if (accel == null || accel.size() < 3) {
            return;
        }
        _readings++;
        if (accel[0] != _accel[0] || accel[1] != _accel[1] || accel[2] != _accel[2]) {
            _fresh++;
        }
        _accel = accel;
    }

    private function summary() as Void {
        System.println("frames " + _interval.total() + " interval " + _interval.text()
            + " update " + _update.text() + " draw " + _draw.text()
            + " wait " + _wait.text() + " own " + _own.text() + " after " + _after.text()
            + " battery " + System.getSystemStats().battery.format("%.1f")
            + " memory " + System.getSystemStats().usedMemory);
        if (_touch) {
            System.println("touch figures; " + tally.log());
        }
    }

    function onInput(event as Symbol, key as Number) as Void {
        if (event == :onKeyPressed && counting()) {
            // The meanings this key may make, so that they are not taken for a gesture's.
            if (key == WatchUi.KEY_ESC) {
                tally.key(TouchTally.BACK);
            } else if (key == WatchUi.KEY_ENTER) {
                tally.key(TouchTally.SELECT);
            } else if (key == WatchUi.KEY_DOWN) {
                tally.key(TouchTally.NEXT_PAGE);
            } else if (key == WatchUi.KEY_UP) {
                tally.key(TouchTally.PREVIOUS_PAGE);
                tally.key(TouchTally.MENU);
            } else if (key == WatchUi.KEY_MENU) {
                tally.key(TouchTally.MENU);
            }
        }
        log((NAMES[event] as String) + " " + keyName(key), System.getTimer());
    }

    // A touch event or a meaning. With the touch probe on, each goes to the log, and in play to its
    // figures; with it off, only onBack and onMenu go to the log, as before the probe. The event
    // comes before the game acts on it, and the log says nothing of what the game did.
    function onTouch(event as Symbol, e as Object?) as Void {
        if (!_touch && event != :onBack && event != :onMenu) {
            return;
        }
        var now = System.getTimer();
        if (event == :onSwipe) {
            swiped(swipeIndex((e as WatchUi.SwipeEvent).getDirection()), now);
        } else if (event == :onFlick) {
            var flick = e as WatchUi.FlickEvent;
            flicked(flick.getDirection(), flick.getDistance(), flick.getVelocity(), flick.getCoordinates(), now);
        } else if (event == :onDrag) {
            var drag = e as WatchUi.DragEvent;
            dragged(drag.getType(), drag.getCoordinates(), now);
        } else if (event == :onTap || event == :onHold || event == :onRelease) {
            clicked(event, (e as WatchUi.ClickEvent).getCoordinates(), now);
        } else {
            meant(event, now);
        }
    }

    // What follows takes an event's figures rather than the event, which a test cannot make.

    function swiped(direction as Number, now as Number) as Void {
        if (counting()) {
            tally.swipe(direction, now);
        }
        touchLog(:onSwipe, " " + ["up", "right", "down", "left"][direction], now);
    }

    function flicked(direction as Number, distance as Number, velocity as Float, xy as [Number, Number],
            now as Number) as Void {
        if (counting()) {
            tally.flick(now);
        }
        touchLog(:onFlick, " " + direction + " deg, " + distance + " px, " + velocity.format("%.0f")
            + " px/s, to " + at(xy), now);
    }

    function dragged(type as WatchUi.DragType or Number, xy as [Number, Number], now as Number) as Void {
        var detail = "";
        if (type == WatchUi.DRAG_TYPE_START) {
            _moves = 0;
            if (counting()) {
                tally.down(now);
            }
            detail = " start " + at(xy);
        } else if (type == WatchUi.DRAG_TYPE_CONTINUE) {
            _moves++;
            if (counting()) {
                tally.move(now);
            }
            if (_moves > 1 && now - _moveAt < MOVE_EVERY) {
                return;
            }
            _moveAt = now;
            detail = " move " + at(xy) + " #" + _moves;
        } else {
            if (counting()) {
                tally.up(now);
            }
            detail = " stop " + at(xy) + ", " + _moves + " moves";
        }
        log((NAMES[:onDrag] as String) + detail + (_playing ? "" : ", not in play"), now);
    }

    function clicked(event as Symbol, xy as [Number, Number], now as Number) as Void {
        if (counting()) {
            tally.count(event == :onTap ? TouchTally.TAP : event == :onHold ? TouchTally.HOLD : TouchTally.RELEASE);
        }
        log((NAMES[event] as String) + " " + at(xy) + (_playing ? "" : ", not in play"), now);
    }

    function meant(event as Symbol, now as Number) as Void {
        var detail = "";
        if (counting()) {
            if (tally.meaning(MEANINGS[event] as Number, now)) {
                detail = " by a key";
            } else if (tally.lag >= 0) {
                detail = ", " + tally.lag + " ms from landing";
            }
        }
        log((NAMES[event] as String) + detail + (_playing ? "" : ", not in play"), now);
    }

    // A swipe or a flick, with the time from its landing if it was paired with one.
    private function touchLog(event as Symbol, detail as String, now as Number) as Void {
        if (counting() && tally.lag >= 0) {
            detail += ", " + tally.lag + " ms from landing";
        }
        log((NAMES[event] as String) + detail + (_playing ? "" : ", not in play"), now);
    }

    // Whether a touch is counted: with the probe on, in play.
    private function counting() as Boolean {
        return _touch && _playing;
    }

    // A line to the log and the Input page.
    private function log(text as String, now as Number) as Void {
        logged++;
        // The time since the event before, which is what tells a held press from a tap.
        var line = "+" + (now - _eventAt) + " " + text;
        _eventAt = now;
        _events.add(line);
        if (_events.size() > EVENTS) {
            _events = _events.slice(1, null) as Array<String>;
        }
        System.println(now + " " + line);
    }

    private function at(xy as [Number, Number]) as String {
        return xy[0] + "," + xy[1];
    }

    // The tally's index for a direction.
    private function swipeIndex(direction as WatchUi.SwipeDirection) as Number {
        switch (direction) {
            case WatchUi.SWIPE_RIGHT: return TouchTally.RIGHT;
            case WatchUi.SWIPE_DOWN: return TouchTally.DOWN;
            case WatchUi.SWIPE_LEFT: return TouchTally.LEFT;
            default: return TouchTally.UP;
        }
    }

    // The Touch page: whether touch is on, as the watch says where it can, else as the game asked,
    // then the figures.
    function touchPage() as Array<String> {
        var on = null as Boolean?;
        if (WatchUi has :getTouchEventsConfiguration) {
            try {
                on = WatchUi.getTouchEventsConfiguration()[:enabled] != false;
            } catch (e) {
            }
        }
        // Short enough for the top of the smallest circle the largest font is drawn in (venu3s, #44).
        var first = on == null ? "asked " + (Touch.on ? "on" : "off") : "touch " + (on ? "on" : "off");
        var lines = [_touch ? first : first + ", no probe"] as Array<String>;
        return lines.addAll(tally.lines()) as Array<String>;
    }

    // Whether touch stays on in play: the touch probe's row.
    function touch() as Boolean {
        return _touch;
    }

    private function keyName(key as Number) as String {
        switch (key) {
            case WatchUi.KEY_UP: return "UP";
            case WatchUi.KEY_DOWN: return "DOWN";
            case WatchUi.KEY_ENTER: return "START";
            case WatchUi.KEY_ESC: return "BACK";
            case WatchUi.KEY_MENU: return "MENU";
            case WatchUi.KEY_LIGHT: return "LIGHT";
            default: return key.toString();
        }
    }

    function onDrawn(dc as Graphics.Dc, g as Game, draw as Number) as Void {
        var from = System.getTimer();
        if (_tickEnd >= 0) {
            // The draw began draw ms ago.
            _wait.add(from - draw - _tickEnd);
            _tickEnd = -1;
        }
        _draw.add(draw);
        hold(g);
        _playing = g.playing();
        if (_page != 0) {
            show(dc, g);
        }
        var end = System.getTimer();
        _own.add(end - from);
        _drawnEnd = end;
    }

    // The page over the game.
    private function show(dc as Graphics.Dc, g as Game) as Void {
        var lines = [] as Array<String>;
        if (_page == 1) {
            lines = [(1000 / _recent).format("%.1f") + " fps, " + g.w.rocks + " rocks, cap " + g.pace.cap] as Array<String>;
        } else if (_page == 2) {
            var stats = System.getSystemStats();
            lines = ["50 / 95 / worst, ms", "frame " + _interval.text(), "update " + _update.text(),
                "draw " + _draw.text(), "wait " + _wait.text(), "own " + _own.text(),
                "after " + _after.text(), _interval.total() + " frames",
                "cap " + g.pace.cap + ", last wave lost " + Pace.percent(g.pace.last),
                "memory " + stats.usedMemory / 1024 + " of " + stats.totalMemory / 1024 + " K",
                "battery -" + (_battery - stats.battery).format("%.1f") + "% in "
                    + (System.getTimer() - _since) / 60000 + " min"] as Array<String>;
        } else if (_page == 3) {
            // The buttons as the watch reports them, its touch screen, and the game's build-time
            // answer, for the owner to read on any watch (6.7, #44); then the game's touch screen,
            // the build-time fact, and whether it reads touch as turned off (#148); then the events.
            var settings = System.getDeviceSettings();
            lines = ["keys " + settings.inputButtons + (settings.isTouchScreen ? " touch" : " no touch")
                + (Layouts.twoButtons() ? " two" : " five"),
                !Layouts.touchScreen() ? "screen none" : Touch.disabled() ? "screen touch, off"
                    : "screen touch, on"] as Array<String>;
            // Room for the two lines above: the last EVENTS - 1 events, so the page keeps its height.
            var from = _events.size() - (EVENTS - 1);
            lines.addAll(from > 0 ? _events.slice(from, null) as Array<String> : _events);
        } else if (_page == TOUCH_PAGE) {
            lines = touchPage();
        } else {
            lines = ["x " + _accel[0] + "  y " + _accel[1] + "  z " + _accel[2],
                "new in " + (_readings == 0 ? 0 : 100 * _fresh / _readings) + "% of frames",
                "swing " + LoggedMotion.peak, "roll " + g.motion.roll.format("%.0f") + "  pitch "
                    + g.motion.pitch.format("%.0f")] as Array<String>;
        }
        var font = Graphics.FONT_XTINY;
        var height = dc.getFontHeight(font);
        var y = _page == 1 ? dc.getHeight() * 3 / 4 : (dc.getHeight() - lines.size() * height) / 2;
        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_BLACK);
        for (var i = 0; i < lines.size(); i++) {
            dc.drawText(dc.getWidth() / 2, y + i * height, font, lines[i], Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    function addRows(menu as WatchUi.Menu2) as Void {
        menu.addItem(new WatchUi.MenuItem("Edition", Edition.label(), :devEdition, null));
        menu.addItem(new WatchUi.MenuItem("Instruments", PAGES[_page], :devPage, null));
        menu.addItem(new WatchUi.MenuItem("Worst case", "32 rocks, 4 shots", :devWorst, null));
        menu.addItem(new WatchUi.MenuItem("Touch probe", touchLabel(), :devTouch, null));
        menu.addItem(new WatchUi.MenuItem("Clear figures", _interval.total() + " frames", :devClear, null));
    }

    function onRow(item as WatchUi.MenuItem, g as Game) as Boolean {
        var id = item.getId();
        if (id == :devEdition) {
            Edition.toggle();
            g.rebuild();
            item.setSubLabel(Edition.label());
        } else if (id == :devPage) {
            _page = (_page + 1) % PAGES.size();
            LoggedMotion.logging = _page == 4;
            item.setSubLabel(PAGES[_page]);
        } else if (id == :devTouch) {
            _touch = !_touch;
            System.println(System.getTimer() + " touch probe " + (_touch ? "on" : "off"));
            item.setSubLabel(touchLabel());
        } else if (id == :devWorst) {
            worstCase(g);
            item.setSubLabel("Set: resume");
        } else if (id == :devClear) {
            _interval.clear();
            _update.clear();
            _draw.clear();
            _wait.clear();
            _own.clear();
            _after.clear();
            _tickEnd = -1;
            _drawnEnd = -1;
            _readings = 0;
            _fresh = 0;
            LoggedMotion.peak = 0;
            _battery = -1.0;
            _since = System.getTimer();
            tally = new TouchTally();
            item.setSubLabel("0 frames");
        } else {
            return false;
        }
        return true;
    }

    // Touch stays on only where the player had it on: a player who turned it off with the watch's
    // hot key keeps it off (design/DESIGN.md, 6.6); a watch without a touch screen has none (#148).
    private function touchLabel() as String {
        return !_touch ? "Off" : !Layouts.touchScreen() ? "On, no touch screen"
            : Touch.disabled() ? "On, but touch is off" : "On: touch in play";
    }

    // As many rocks as there can be, spread over the screen, all four shots in flight, and the ship
    // safe for ten minutes. The scene is held, not only set: after every frame, rocks shot away are
    // put back and those split off past ROCKS dropped, and spent shots fired again, so the figures
    // measure this load for as long as it lasts. It stops once less than WORST_HELD of the safety
    // is left, which is also what a restart or a respawn leaves, since each sets a shorter one.
    private static const ROCKS = 32;
    private static const WORST_SAFE = 600.0;
    private static const WORST_HELD = 60.0;
    private var _worst as Boolean = false;

    function worstCase(g as Game) as Void {
        g.w.clear();
        g.state = Game.PLAY;
        g.invT = WORST_SAFE;
        _worst = true;
        hold(g);
    }

    // After a frame's update, so its dead rocks are compacted away and w.rocks counts live ones.
    function hold(g as Game) as Void {
        if (!_worst) {
            return;
        }
        if (g.state != Game.PLAY || g.invT < WORST_HELD) {
            _worst = false;
            return;
        }
        var w = g.w;
        if (w.rocks > ROCKS) {
            w.rocks = ROCKS;
        }
        for (var i = w.rocks; i < ROCKS; i++) {
            var a = i * 8;
            var d = 0.3 + 0.2 * (i % 4);
            w.addRock(g.rng, i % 3, d * Trig.SIN[a], -d * Trig.SIN[(a + Trig.QUARTER) & Trig.MASK],
                g.fx.between(-0.2, 0.2), g.fx.between(-0.2, 0.2), 0.0);
        }
        for (var b = w.bullets; b < World.BULLETS; b++) {
            var a = 32 + b * 64;
            w.addBullet(0.0, 0.0, Trig.SIN[a], Trig.SIN[(a + Trig.QUARTER) & Trig.MASK], 1.2);
        }
    }

}

import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;


// The buttons, as the game's actions, and in Touch mode the touch screen (design/DESIGN.md, 6). The
// delegate passes the firmware's raw events here with the time, so a test can play them. Every
// function says whether the event was the game's; one that was not goes on to the system, which is
// how BACK leaves the app from the title and game-over screens and from nowhere else.
//
// The menu button is the one whose long press opens the menu: UP, or on a round touch watch with two
// buttons BACK (#44). What a long UP rules out on a five-button watch, its long press rules out there:
// a kick told from the menu, a turn by the press alone, no autofire, continuous fire at a short
// release. A two-button watch whose firmware sends no onMenu for a held BACK has the game time the
// hold itself (held), and on the title and game-over screens of every two-button watch a short BACK
// leaves at its release, so that a held one can open the menu there too.
class Input {

    static const NONE = 0;
    static const LEFT = 1;
    static const RIGHT = 2;
    static const FIRE = 3;
    static const KICK = 4;
    // Tilt steering's neutral attitude is the one the watch is in now (11.1): tilt and tap mode's
    // level button.
    static const LEVEL = 5;

    // Milliseconds: a press on UP, when it kicks, shorter than this kicks.
    static const SHORT_TAP = 400;
    // Milliseconds: BACK held this long opens the menu on a two-button watch, as a long UP does on a
    // five-button one (6.1, #44).
    static const MENU_HOLD = 600;

    // Touch mode's gesture (6.6), from the drag's start to the swipe the firmware makes of it at the
    // lift: none, or ended and its swipe taken; open, the finger down and not yet far enough from
    // where it landed to tell; a turn, mostly sideways, which turns the ship as it moves and whose
    // swipe, back or page does nothing; a slide, mostly up or down, which turns nothing and whose
    // swipe up kicks and swipe down brakes.
    static const DRAG_NONE = 0;
    static const DRAG_OPEN = 1;
    static const DRAG_TURN = 2;
    static const DRAG_SLIDE = 3;
    // A drag across the screen's width turns the ship this share of a whole turn, like a dial.
    static const TOUCH_TURN = 0.5;
    // How far, as a share of the screen's width, the finger goes before the gesture is a turn or a
    // slide: 0.06 R, 12 pixels on the epix Pro's 416.
    static const AXIS_LOCK = 0.03;

    private var _g as Game;
    // The menu button, UP or on a two-button watch BACK, as a key and as 0 to 3 in a layout's order.
    private var _menuKey as Number = WatchUi.KEY_UP;
    private var _menuButton as Number = 0;
    // When BACK went down on a two-button watch, while it is down.
    private var _backAt as Number? = null;
    // The game times BACK's hold, the firmware sending no onMenu for it (#44).
    private var _timesHold as Boolean = false;
    // A two-button watch's BACK on the title or game-over screen, kept at its onBack while it is down:
    // its release leaves the app, if the menu has not opened first.
    private var _leaveOnRelease as Boolean = false;
    private var _leaving as Boolean = false;
    // BACK, where the game times its hold, has been down MENU_HOLD: its release opens the menu.
    private var _holdReady as Boolean = false;
    private var _menuOnRelease as Boolean = false;
    // When UP went down, while a release may still kick.
    private var _upAt as Number? = null;
    // When UP went down, while its release may switch continuous fire on (6.4).
    private var _upFireAt as Number? = null;
    // UP is down and has kicked, and the menu would undo it.
    private var _kicked as Boolean = false;
    // UP is down and has turned the ship by this step, which the menu turns back.
    private var _upTurned as Number = 0;
    // Which of UP, START, DOWN and BACK are down in play. A layout never has one action on two
    // buttons (6.2, #65); sync still works the held state out from all four.
    private var _down as Array<Boolean> = [false, false, false, false] as Array<Boolean>;
    // BACK went down during play, so it is the game's even if the game ended before the system
    // asks what to do with it.
    private var _backInPlay as Boolean = false;
    // BACK's press came and its onBack has not: an onBack without one is a swipe to the right (6.1).
    private var _backKey as Boolean = false;

    // The screen's width in pixels, which a drag's travel is measured against. A test sets it.
    var width as Number;
    private var _drag as Number = DRAG_NONE;
    // Where the finger landed, and where it was when the drag last turned the ship.
    private var _fromX as Number = 0;
    private var _fromY as Number = 0;
    private var _lastX as Number = 0;
    // Heading steps the drag has travelled and not yet turned.
    private var _turnAcc as Float = 0.0;
    // The gesture began during play, so that its swipe to the right is the game's even if the game
    // ended before the lift, as BACK's press is.
    private var _dragInPlay as Boolean = false;

    function initialize(game as Game) {
        _g = game;
        width = System.getDeviceSettings().screenWidth;
        if (Layouts.twoButtons()) {
            _menuKey = WatchUi.KEY_ESC;
            _menuButton = Layouts.BACK;
            _timesHold = !Layouts.firmwareMenu();
        }
    }

    // The action a key stands for (6.2): by the layout's buttons, or in tilt and tap mode by its level
    // and fire buttons. A kick is nothing with thrust off.
    function actionOf(key as Number) as Number {
        return actionAt(buttonOf(key));
    }

    // UP, START, DOWN and BACK as 0 to 3, the order of a layout; -1 for any other key.
    private function buttonOf(key as Number) as Number {
        return key == WatchUi.KEY_UP ? 0 : key == WatchUi.KEY_ENTER ? 1
            : key == WatchUi.KEY_DOWN ? 2 : key == WatchUi.KEY_ESC ? 3 : -1;
    }

    private function actionAt(button as Number) as Number {
        if (button < 0) {
            return NONE;
        }
        var cfg = _g.cfg;
        if (cfg.tilt) {
            // No layout: the other two buttons do nothing, and thrust is by pitch alone. Fire first,
            // as the phone's settings would have it if the two were the same.
            return button == cfg.tiltFire ? FIRE : button == cfg.tiltLevel ? LEVEL : NONE;
        }
        var action = cfg.buttons[button];
        return action == KICK && !cfg.thrust ? NONE : action;
    }

    // The game's held state, from every button that is down: a turn is held while any of its
    // buttons is, and keeps turning while one of them is DOWN or BACK (6.3); fire autofires while
    // a button off UP holds it, unless fire is continuous, where a hold adds nothing (6.4). On a
    // two-button watch BACK is the menu button, which neither keeps turning nor autofires.
    private function sync() as Void {
        var left = false;
        var right = false;
        var holdsLeft = false;
        var holdsRight = false;
        var fire = false;
        for (var b = 0; b < _down.size(); b++) {
            if (!_down[b]) {
                continue;
            }
            var action = actionAt(b);
            var holds = (b == 2 || b == 3) && b != _menuButton;
            if (action == LEFT) {
                left = true;
                holdsLeft = holdsLeft || holds;
            } else if (action == RIGHT) {
                right = true;
                holdsRight = holdsRight || holds;
            } else if (action == FIRE && b != _menuButton && !_g.cfg.continuousFire) {
                fire = true;
            }
        }
        _g.heldLeft = left;
        _g.heldRight = right;
        _g.holdsLeft = holdsLeft;
        _g.holdsRight = holdsRight;
        _g.heldFire = fire;
    }

    function pressed(key as Number, now as Number) as Boolean {
        // Only BACK's own press: another button pressed while it is held says nothing about it.
        if (key == WatchUi.KEY_ESC) {
            _backInPlay = _g.playing();
            _backKey = true;
            if (_menuKey == WatchUi.KEY_ESC) {
                _backAt = now;
            }
        }
        if (!_g.playing()) {
            if (key == WatchUi.KEY_ENTER) {
                start();
                return true;
            }
            return false;
        }
        var action = actionOf(key);
        if (action == NONE) {
            return false;
        }
        _down[buttonOf(key)] = true;
        var alive = _g.state == Game.PLAY;
        if (action == LEVEL) {
            // Taken from the next reading, as when a game starts (11.1).
            _g.motion.capture();
            return true;
        }
        if (action == KICK) {
            if (alive && key != _menuKey) {
                // Off the menu button, a kick is on the press: no other has a long press to tell it from.
                _g.kick();
            } else if (alive && _g.cfg.kickOnPress) {
                _g.kickToUndo();
                _kicked = true;
            } else if (alive) {
                _upAt = now;
            }
            return true;
        }
        // No autofire on the menu button, whose long press opens the menu, and only DOWN and BACK keep
        // turning, a long START being the watch's controls (6.2, 6.3): sync() knows.
        sync();
        if (action == FIRE && _g.cfg.continuousFire) {
            // A press switches continuous fire on, with a shot at once, and the next press off; on
            // any button that fires (6.4). Not while the ship is down. On UP it comes on at the
            // release of a short press, as the kick does: a long UP opens the menu, and must not
            // fire on the way.
            if (alive && _g.fireOn) {
                _g.fireOn = false;
            } else if (alive && key == _menuKey) {
                _upFireAt = now;
            } else if (alive) {
                startFiring();
            }
            return true;
        }
        if (action == FIRE) {
            _g.fire(Game.MIN_SHOT);
            return true;
        }
        var step = action == RIGHT ? 1 : -1;
        if (!alive) {
            return true;
        }
        _g.rotate(step);
        if (key == _menuKey) {
            _upTurned = step;
        }
        return true;
    }

    function released(key as Number, now as Number) as Boolean {
        if (key == _menuKey) {
            _upTurned = 0;
        }
        if (key == WatchUi.KEY_ESC) {
            _backAt = null;
            // Held MENU_HOLD where the game times it: the menu opens now, at the release, and BACK
            // neither leaves nor kicks (6.7). Else, kept at its onBack on the title or game-over
            // screen: a short BACK leaves now.
            _menuOnRelease = _holdReady;
            _leaving = _leaveOnRelease && !_holdReady;
            _leaveOnRelease = false;
            _holdReady = false;
        }
        var action = actionOf(key);
        var button = buttonOf(key);
        if (button >= 0) {
            _down[button] = false;
        }
        // A kick off the menu button was made on the press; only its tells a tap from the menu (6.5).
        if (action == KICK && key == _menuKey) {
            var at = _upAt;
            _upAt = null;
            // The menu opening at this release takes the press's kick back (6.7).
            _kicked = _kicked && _menuOnRelease;
            if (at != null && now - at < SHORT_TAP && _g.state == Game.PLAY) {
                _g.kick();
            }
        }
        // Continuous fire on the menu button comes on at a short press's release, with no menu since
        // (6.4).
        if (action == FIRE && key == _menuKey) {
            var fireAt = _upFireAt;
            _upFireAt = null;
            if (fireAt != null && now - fireAt < SHORT_TAP && _g.state == Game.PLAY) {
                startFiring();
            }
        }
        sync();
        return action != NONE && _g.playing();
    }

    // Continuous fire on, with a shot at once.
    private function startFiring() as Void {
        _g.fireOn = true;
        _g.fire(Game.MIN_SHOT);
    }

    // The whole key event.
    function key(key as Number) as Boolean {
        if (key == WatchUi.KEY_ESC) {
            return back();
        }
        if (!_g.playing()) {
            return false;
        }
        return actionOf(key) != NONE;
    }

    // BACK, or a swipe to the right: whether the game keeps it, rather than leave the app (6.1).
    // The system asks onBack first, and onKey only if that says no, so both end up here. A swipe's
    // comes with no press of BACK before it, at the lift (6.6), and does nothing in play but stay
    // the game's: a drag begun in play keeps its swipe, as a press of BACK in play keeps the key.
    // On a two-button watch, BACK's own on the title or game-over screen while the button is still
    // down is kept too, and its release leaves (leaves), so that a hold can open the menu first; one
    // that comes after the release leaves at once (#44).
    function back() as Boolean {
        var swipe = !_backKey;
        _backKey = false;
        var kept = _backInPlay || _g.playing() || (swipe && _dragInPlay);
        _backInPlay = false;
        _dragInPlay = false;
        if (!kept && !swipe && _backAt != null) {
            _leaveOnRelease = true;
            return true;
        }
        return kept;
    }

    // Whether BACK's release just now leaves the app: a short BACK on the title or game-over screen
    // of a two-button watch, kept at its onBack (back). Asked once, after released.
    function leaves() as Boolean {
        var leaving = _leaving;
        _leaving = false;
        return leaving;
    }

    // Whether BACK's release just now opens the menu: held MENU_HOLD where the game times the hold.
    // Asked once, after released.
    function opensMenu() as Boolean {
        var opens = _menuOnRelease;
        _menuOnRelease = false;
        return opens;
    }

    // Whether BACK has just been held long enough for the menu, on a two-button watch whose firmware
    // sends no onMenu for it, asked every frame with the time: true once a hold, on every screen, when
    // the game buzzes so that the player knows to let go; the menu opens at the release (opensMenu,
    // 6.7). Not at the hold itself: a firmware that sends onBack at the release would send it into the
    // menu just opened, which would close it at once. Where the firmware sends onMenu, the game leaves
    // the hold to it: timed here as well, a release between the two would be a short press to the
    // firmware, whose onBack would likewise close the menu.
    function held(now as Number) as Boolean {
        var at = _backAt;
        if (!_timesHold || _holdReady || at == null || now - at < MENU_HOLD) {
            return false;
        }
        _holdReady = true;
        return true;
    }

    // UP held for about 0.6 s, or BACK on a two-button watch: the menu opens, on every screen (6.1). In
    // play it takes back the kick or turn its press made; on the title and game-over screens the press
    // did nothing, and the menu starts no game.
    function menu() as Boolean {
        if (!_g.playing()) {
            release();
            return true;
        }
        if (_kicked) {
            _g.undoKick();
        }
        // A turn on UP: the press that opens the menu has turned the ship a step, and pausing must
        // not. A shot it fired stays fired.
        if (_upTurned != 0) {
            _g.rotate(-_upTurned);
        }
        release();
        return true;
    }

    // A tap on the screen: a game starts on the title and game-over screens; in play it fires in
    // tilt and tap mode and in Touch mode. Tilt's tap is a single shot whatever Fire says (6.4);
    // Touch's is the fire button's press: with Fire at Continuous it switches continuous fire on,
    // with a shot, and the next tap off (6.6). onTap, not onSelect: each tap gives both.
    function tap() as Boolean {
        if (!_g.playing()) {
            start();
            return true;
        }
        var cfg = _g.cfg;
        if (cfg.touch && cfg.continuousFire) {
            if (_g.state == Game.PLAY && _g.fireOn) {
                _g.fireOn = false;
            } else if (_g.state == Game.PLAY) {
                startFiring();
            }
            return true;
        }
        if (cfg.tilt || cfg.touch) {
            _g.fire(Game.MIN_SHOT);
            return true;
        }
        return false;
    }

    // Whether touch steers: Touch mode, in play.
    private function touching() as Boolean {
        return _g.cfg.touch && _g.playing();
    }

    // A drag's start, move or stop, with where the finger is, in pixels (6.6). Whatever the mode,
    // so that a swipe to the right ending a drag begun in play is known as one; it steers in Touch
    // mode alone. Allocates nothing.
    function drag(type as Number, x as Number, y as Number) as Boolean {
        if (type == WatchUi.DRAG_TYPE_START) {
            _dragInPlay = _g.playing();
            _drag = DRAG_OPEN;
            _fromX = x;
            _fromY = y;
            _lastX = x;
            _turnAcc = 0.0;
            return touching();
        }
        if (_drag == DRAG_OPEN) {
            var dx = x - _fromX;
            var dy = y - _fromY;
            dx = dx < 0 ? -dx : dx;
            dy = dy < 0 ? -dy : dy;
            var lock = AXIS_LOCK * width;
            if (dx >= lock || dy >= lock) {
                _drag = dx >= dy ? DRAG_TURN : DRAG_SLIDE;
            }
        }
        if (_drag == DRAG_TURN) {
            // From where it landed at the lock, so that no travel is lost to it.
            turnBy(x - _lastX);
            _lastX = x;
        }
        if (type == WatchUi.DRAG_TYPE_STOP) {
            _g.touchTurning = false;
        }
        return touching();
    }

    // The finger's sideways travel, dx pixels, as heading steps: TOUCH_TURN of a turn a screen's
    // width, kept in fractions and turned in whole steps, either way (6.6).
    private function turnBy(dx as Number) as Void {
        if (!_g.cfg.touch || _g.state != Game.PLAY) {
            return;
        }
        _g.touchTurning = true;
        _turnAcc += dx * _g.headings.count * TOUCH_TURN / width;
        while (_turnAcc >= 1.0) {
            _g.rotate(1);
            _turnAcc -= 1.0;
        }
        while (_turnAcc <= -1.0) {
            _g.rotate(-1);
            _turnAcc += 1.0;
        }
    }

    // A swipe, as the firmware reports it at the lift, a few milliseconds after the drag's stop: in
    // Touch mode up kicks and down brakes, unless the drag turned the ship. Left does nothing, the
    // drag having turned; a swipe to the right never comes here, being onBack (6.1).
    function swipe(direction as Number) as Boolean {
        var drag = _drag;
        _drag = DRAG_NONE;
        if (!touching()) {
            return false;
        }
        if (drag == DRAG_TURN || _g.state != Game.PLAY) {
            return true;
        }
        if (direction == WatchUi.SWIPE_UP && _g.cfg.thrust) {
            _g.kick();
        } else if (direction == WatchUi.SWIPE_DOWN) {
            _g.brake();
        }
        return true;
    }

    // Every button let go, as far as the game knows: the menu or another screen took over.
    function release() as Void {
        _upAt = null;
        _upFireAt = null;
        _kicked = false;
        _upTurned = 0;
        _drag = DRAG_NONE;
        // A press of BACK whose onBack never came here must not make the next swipe's the key's.
        _backKey = false;
        _backAt = null;
        _leaveOnRelease = false;
        _leaving = false;
        _holdReady = false;
        _menuOnRelease = false;
        for (var b = 0; b < _down.size(); b++) {
            _down[b] = false;
        }
        _g.clearHeld();
    }

    // A game starts, from the title or game-over screen, outside any frame in play: the watch's touch
    // read again first, so that a player who turned it on or off just before START or the tap plays
    // by it (Touch.refresh, #152); but not within Touch.settle of the game's own switch at game over,
    // a change made then being taken at the next read after it. The pause menu's Restart reads it as
    // the game's view shows again.
    private function start() as Void {
        release();
        Touch.refresh();
        _g.newGame();
    }

}

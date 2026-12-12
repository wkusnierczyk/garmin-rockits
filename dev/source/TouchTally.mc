import Toybox.Lang;


// The touch probe's figures since they were last cleared, from the events of a game in play
// (design/DESIGN.md, 6.6, 18.3): how many of each, and how long after the finger landed each kind of
// answer came. No Toybox state and no clock: the events come with their times, so a test can make
// them up.
class TouchTally {

    // Swipes by direction, the index the probe gives them.
    static const UP = 0;
    static const RIGHT = 1;
    static const DOWN = 2;
    static const LEFT = 3;

    // What else is counted, each once per event.
    static const TAP = 0;
    static const HOLD = 1;
    static const RELEASE = 2;
    static const FLICK = 3;
    // The meanings the firmware makes of a gesture, or of a key: onBack, onMenu, onSelect and so on.
    static const BACK = 4;
    static const MENU = 5;
    static const SELECT = 6;
    static const NEXT_PAGE = 7;
    static const PREVIOUS_PAGE = 8;
    static const NEXT_MODE = 9;
    static const PREVIOUS_MODE = 10;
    // Meanings a key made, counted here rather than under their own.
    static const KEYED = 11;
    static const KINDS = 12;

    // The times from the finger landing, by what came: onSwipe, onFlick, onBack, onSelect, and
    // onNextPage or onPreviousPage.
    static const TO_SWIPE = 0;
    static const TO_FLICK = 1;
    static const TO_BACK = 2;
    static const TO_SELECT = 3;
    static const TO_PAGE = 4;
    static const LAGS = 5;
    private static const LAG_NAMES = ["swipe", "flick", "back", "select", "page"] as Array<String>;

    // An answer is the touch's own only while the finger is down, or within LIFTED of its lifting,
    // and within PAIR of its landing, in milliseconds. Later ones are another touch's, one that gave
    // no drag of its own, such as a tap.
    static const LIFTED = 100;
    static const PAIR = 2000;

    var swipes as Array<Number> = [0, 0, 0, 0] as Array<Number>;
    var counts as Array<Number>;
    // Drags begun, and the moves between their start and stop.
    var drags as Number = 0;
    var moves as Number = 0;
    // By TO_SWIPE and the rest: the first of each kind that a touch gave, timed from its landing.
    var lags as Array<Latency> = [] as Array<Latency>;
    // The time from the landing to the last swipe, flick or meaning counted, or -1 if it was not
    // paired with one.
    var lag as Number = -1;

    // When the finger last landed and lifted, and which kinds that touch has yet to give.
    private var _downAt as Number? = null;
    private var _upAt as Number? = null;
    private var _due as Array<Boolean> = new Array<Boolean>[LAGS];
    // The drag's last event, and the gaps between its events, which tell how continuous it is.
    private var _dragAt as Number? = null;
    private var _gapSum as Number = 0;
    private var _gaps as Number = 0;

    // The meanings a key pressed since may yet make, by kind: one that comes is the key's.
    private var _keyed as Array<Boolean> = new Array<Boolean>[KINDS];

    function initialize() {
        counts = World.numbers(KINDS);
        for (var i = 0; i < LAGS; i++) {
            lags.add(new Latency());
            _due[i] = false;
        }
        touched();
    }

    // A tap, a hold or its release.
    function count(kind as Number) as Void {
        touched();
        counts[kind]++;
    }

    // A key was pressed that may make this meaning: the next of it is the key's, unless a touch
    // comes first.
    function key(kind as Number) as Void {
        _keyed[kind] = true;
    }

    // A meaning: whether a key made it.
    function meaning(kind as Number, now as Number) as Boolean {
        lag = -1;
        if (_keyed[kind]) {
            _keyed[kind] = false;
            counts[KEYED]++;
            return true;
        }
        counts[kind]++;
        if (kind == BACK) {
            pair(TO_BACK, now);
        } else if (kind == SELECT) {
            pair(TO_SELECT, now);
        } else if (kind == NEXT_PAGE || kind == PREVIOUS_PAGE) {
            pair(TO_PAGE, now);
        }
        return false;
    }

    // A touch began: what keys were pressed before it no longer explains a meaning.
    private function touched() as Void {
        for (var i = 0; i < KINDS; i++) {
            _keyed[i] = false;
        }
    }

    // A drag's start: the finger landed.
    function down(now as Number) as Void {
        touched();
        drags++;
        _downAt = now;
        _upAt = null;
        for (var i = 0; i < LAGS; i++) {
            _due[i] = true;
        }
        _dragAt = now;
    }

    function move(now as Number) as Void {
        moves++;
        gap(now);
    }

    // A drag's stop: the finger lifted. A swipe may still come just after it.
    function up(now as Number) as Void {
        gap(now);
        _dragAt = null;
        _upAt = now;
    }

    private function gap(now as Number) as Void {
        if (_dragAt != null) {
            _gapSum += now - (_dragAt as Number);
            _gaps++;
            _dragAt = now;
        }
    }

    function swipe(direction as Number, now as Number) as Void {
        swipes[direction]++;
        lag = -1;
        pair(TO_SWIPE, now);
    }

    function flick(now as Number) as Void {
        counts[FLICK]++;
        lag = -1;
        pair(TO_FLICK, now);
    }

    // Times the answer from the finger landing, if it is the first of its kind from the touch under
    // way, or from one lifted at most LIFTED before.
    private function pair(kind as Number, now as Number) as Void {
        if (!_due[kind] || _downAt == null) {
            return;
        }
        if (_upAt != null && now - (_upAt as Number) > LIFTED) {
            return;
        }
        var ms = now - (_downAt as Number);
        if (ms > PAIR) {
            return;
        }
        _due[kind] = false;
        lags[kind].add(ms);
        lag = ms;
    }

    // The mean time between a drag's events, in whole milliseconds, or -1 with none.
    function gapMs() as Number {
        return _gaps == 0 ? -1 : _gapSum / _gaps;
    }

    // The page's lines, short enough for a round screen, the widest nearest the middle.
    function lines() as Array<String> {
        return [
            "swipe L" + swipes[LEFT] + " R" + swipes[RIGHT] + " U" + swipes[UP] + " D" + swipes[DOWN],
            "to swipe " + lags[TO_SWIPE].text(),
            "tap " + counts[TAP] + " hold " + counts[HOLD] + "/" + counts[RELEASE] + " flick " + counts[FLICK],
            "drag " + drags + " moves " + moves + " gap " + (_gaps == 0 ? "-" : gapMs().toString()),
            "back " + counts[BACK] + " select " + counts[SELECT] + " menu " + counts[MENU],
            "to back " + lags[TO_BACK].text(),
            "page " + counts[NEXT_PAGE] + "/" + counts[PREVIOUS_PAGE] + " mode " + counts[NEXT_MODE] + "/"
                + counts[PREVIOUS_MODE],
            "keys " + counts[KEYED]
        ] as Array<String>;
    }

    // For the log: the page's counts, and the times to every kind.
    function log() as String {
        var text = "";
        var page = lines();
        for (var i = 0; i < page.size(); i++) {
            if (page[i].find("to ") != 0) {
                text += page[i] + "; ";
            }
        }
        for (var i = 0; i < LAGS; i++) {
            text += "to " + LAG_NAMES[i] + " " + lags[i].text() + (i < LAGS - 1 ? "; " : "");
        }
        return text;
    }

}


// Times in milliseconds: how many, their median and the worst. The first SIZE are kept, in order,
// for the median; the worst and the count go on past them.
class Latency {

    static const SIZE = 64;

    var n as Number = 0;
    var worst as Number = 0;
    private var _sorted as Array<Number> = [] as Array<Number>;

    function add(ms as Number) as Void {
        n++;
        if (ms > worst || n == 1) {
            worst = ms;
        }
        if (_sorted.size() >= SIZE) {
            return;
        }
        var i = _sorted.size();
        while (i > 0 && _sorted[i - 1] > ms) {
            i--;
        }
        _sorted = _sorted.slice(0, i).addAll([ms] as Array<Number>).addAll(_sorted.slice(i, null)) as Array<Number>;
    }

    // The lower median of those kept, or -1 with none.
    function median() as Number {
        var size = _sorted.size();
        return size == 0 ? -1 : _sorted[(size - 1) / 2];
    }

    // Median / worst in milliseconds, and how many.
    function text() as String {
        return n == 0 ? "-" : median() + "/" + worst + " n" + n;
    }

}

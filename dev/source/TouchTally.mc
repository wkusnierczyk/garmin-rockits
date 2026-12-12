import Toybox.Lang;


// The touch probe's figures since they were last cleared, from the events of a game in play
// (design/DESIGN.md, 6.6, 18.3): how many of each, and how long after the finger landed a swipe or a
// flick came. No Toybox state and no clock: the events come with their times, so a test can make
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

    // The longest a touch is taken to last, in milliseconds, from landing to its swipe.
    static const PAIR = 2000;

    var swipes as Array<Number> = [0, 0, 0, 0] as Array<Number>;
    var counts as Array<Number>;
    // Drags begun, and the moves between their start and stop.
    var drags as Number = 0;
    var moves as Number = 0;
    // From a drag's start to the first swipe, the first flick and the first meaning (onBack,
    // onNextPage...) of the same touch.
    var toSwipe as Latency = new Latency();
    var toFlick as Latency = new Latency();
    var toMeaning as Latency = new Latency();

    // When the finger last landed, and whether its swipe, flick and meaning have yet to come.
    private var _downAt as Number? = null;
    private var _swipeDue as Boolean = false;
    private var _flickDue as Boolean = false;
    private var _meaningDue as Boolean = false;
    // The drag's last event, and the gaps between its events, which tell how continuous it is.
    private var _dragAt as Number? = null;
    private var _gapSum as Number = 0;
    private var _gaps as Number = 0;

    // The meanings a key pressed since may yet make, by kind: one that comes is the key's.
    private var _keyed as Array<Boolean> = new Array<Boolean>[KINDS];

    function initialize() {
        counts = World.numbers(KINDS);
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
        if (_keyed[kind]) {
            _keyed[kind] = false;
            counts[KEYED]++;
            return true;
        }
        counts[kind]++;
        if (_meaningDue) {
            _meaningDue = false;
            pair(toMeaning, now);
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
        _swipeDue = true;
        _flickDue = true;
        _meaningDue = true;
        _dragAt = now;
    }

    function move(now as Number) as Void {
        moves++;
        gap(now);
    }

    // A drag's stop: the finger lifted. A swipe may still come after it, and pairs with its start.
    function up(now as Number) as Void {
        gap(now);
        _dragAt = null;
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
        if (_swipeDue) {
            _swipeDue = false;
            pair(toSwipe, now);
        }
    }

    function flick(now as Number) as Void {
        counts[FLICK]++;
        if (_flickDue) {
            _flickDue = false;
            pair(toFlick, now);
        }
    }

    // Only within PAIR of the finger landing: what comes later is not that touch's, but one that
    // gave no drag of its own, such as a tap.
    private function pair(latency as Latency, now as Number) as Void {
        var ms = now - (_downAt as Number);
        if (ms <= PAIR) {
            latency.add(ms);
        }
    }

    // The mean time between a drag's events, in whole milliseconds, or -1 with none.
    function gapMs() as Number {
        return _gaps == 0 ? -1 : _gapSum / _gaps;
    }

    // The page's lines, which also go to the log.
    function lines() as Array<String> {
        return [
            "swipe L " + swipes[LEFT] + " R " + swipes[RIGHT] + " U " + swipes[UP] + " D " + swipes[DOWN],
            "flick " + counts[FLICK] + "  tap " + counts[TAP] + "  hold " + counts[HOLD] + "/" + counts[RELEASE],
            "drag " + drags + ", " + moves + " moves, " + (_gaps == 0 ? "-" : gapMs().toString()) + " ms apart",
            "back " + counts[BACK] + "  menu " + counts[MENU] + "  select " + counts[SELECT],
            "page " + counts[NEXT_PAGE] + "/" + counts[PREVIOUS_PAGE] + "  mode " + counts[NEXT_MODE]
                + "/" + counts[PREVIOUS_MODE] + "  keys " + counts[KEYED],
            "down to swipe " + toSwipe.text(),
            "down to flick " + toFlick.text(),
            "down to meaning " + toMeaning.text()
        ] as Array<String>;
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

    function text() as String {
        return n == 0 ? "-" : median() + " / " + worst + " ms, " + n;
    }

}

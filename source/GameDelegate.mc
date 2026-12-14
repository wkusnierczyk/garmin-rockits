import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;


// The firmware's events, passed on to Input. Raw keys, not the behaviours built on them: on a
// touch watch a swipe is also onBack and a tap onSelect, so a stray swipe would fire or turn
// (design/DESIGN.md, 6.1). In Touch mode the raw touch events steer: the drag, the swipe and the
// tap (6.6). Each also goes to the development build's instruments, by its callback's name.
class GameDelegate extends WatchUi.BehaviorDelegate {

    private var _app as App;

    function initialize(app as App) {
        BehaviorDelegate.initialize();
        _app = app;
    }

    function onKeyPressed(event as WatchUi.KeyEvent) as Boolean {
        _app.probe.onInput(:onKeyPressed, event.getKey());
        return _app.input.pressed(event.getKey(), System.getTimer());
    }

    function onKeyReleased(event as WatchUi.KeyEvent) as Boolean {
        _app.probe.onInput(:onKeyReleased, event.getKey());
        var used = _app.input.released(event.getKey(), System.getTimer());
        // BACK held MENU_HOLD on a two-button watch whose firmware sends no menu: the menu, now that it
        // is let go (6.7).
        if (_app.input.opensMenu()) {
            _app.openMenu();
            return true;
        }
        // A short BACK on the title or game-over screen of a two-button watch, kept while it was down
        // so that a hold could open the menu: the game's own view, the root, goes, and so the app.
        if (_app.input.leaves()) {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            return true;
        }
        return used;
    }

    function onKey(event as WatchUi.KeyEvent) as Boolean {
        _app.probe.onInput(:onKey, event.getKey());
        return _app.input.key(event.getKey());
    }

    function onTap(event as WatchUi.ClickEvent) as Boolean {
        _app.probe.onTouch(:onTap, event);
        return _app.input.tap();
    }

    function onMenu() as Boolean {
        _app.probe.onTouch(:onMenu, null);
        _app.openMenu();
        return true;
    }

    function onBack() as Boolean {
        _app.probe.onTouch(:onBack, null);
        return _app.input.back();
    }

    // Touch mode's swipe up or down, at the lift (6.6).
    function onSwipe(event as WatchUi.SwipeEvent) as Boolean {
        _app.probe.onTouch(:onSwipe, event);
        return _app.input.swipe(event.getDirection()) || BehaviorDelegate.onSwipe(event);
    }

    // Touch mode's drag turns the ship as it moves (6.6). It answers as BehaviorDelegate's own does
    // whatever Input made of it: the swipes and backs the probe measured came after a drag answered
    // so (18.3).
    function onDrag(event as WatchUi.DragEvent) as Boolean {
        _app.probe.onTouch(:onDrag, event);
        var at = event.getCoordinates();
        _app.input.drag(event.getType(), at[0], at[1]);
        return BehaviorDelegate.onDrag(event);
    }

    // The game uses none of what follows. Each is here for the development build's touch probe
    // alone, and answers as BehaviorDelegate's own does, so that nothing else changes
    // (design/DESIGN.md, 6.6, 18.3). A meaning a swipe makes, next or previous page, answers no, so
    // that the swipe itself comes to onSwipe.

    function onFlick(event as WatchUi.FlickEvent) as Boolean {
        _app.probe.onTouch(:onFlick, event);
        return BehaviorDelegate.onFlick(event);
    }

    function onHold(event as WatchUi.ClickEvent) as Boolean {
        _app.probe.onTouch(:onHold, event);
        return BehaviorDelegate.onHold(event);
    }

    function onRelease(event as WatchUi.ClickEvent) as Boolean {
        _app.probe.onTouch(:onRelease, event);
        return BehaviorDelegate.onRelease(event);
    }

    function onSelect() as Boolean {
        _app.probe.onTouch(:onSelect, null);
        return BehaviorDelegate.onSelect();
    }

    function onNextPage() as Boolean {
        _app.probe.onTouch(:onNextPage, null);
        return BehaviorDelegate.onNextPage();
    }

    function onPreviousPage() as Boolean {
        _app.probe.onTouch(:onPreviousPage, null);
        return BehaviorDelegate.onPreviousPage();
    }

    function onNextMode() as Boolean {
        _app.probe.onTouch(:onNextMode, null);
        return BehaviorDelegate.onNextMode();
    }

    function onPreviousMode() as Boolean {
        _app.probe.onTouch(:onPreviousMode, null);
        return BehaviorDelegate.onPreviousMode();
    }

}

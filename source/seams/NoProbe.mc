import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;


// No instruments. Both store editions', and what the development build's Probe extends
// (design/DESIGN.md, 17.1).
class NoProbe {

    function initialize() {
    }

    // The game's view shows again, after a menu or anything else that hid it.
    function onShow() as Void {
    }

    // A frame came: the time since the last, and what its update took, in milliseconds.
    function onFrame(interval as Number, update as Number) as Void {
    }

    // The frame was drawn, in so many milliseconds. Anything to show goes over it.
    function onDrawn(dc as Graphics.Dc, g as Game, draw as Number) as Void {
    }

    // A key event, by its callback's symbol, with its key.
    function onInput(event as Symbol, key as Number) as Void {
    }

    // A touch event, or a meaning the firmware made of a gesture or a key (onBack, onMenu,
    // onSelect...), by its callback's symbol, with its event, or null for a meaning.
    function onTouch(event as Symbol, e as Object?) as Void {
    }

    // Whether touch stays on in play, whatever the control mode: the development build's touch
    // probe (design/DESIGN.md, 6.6, 18.3).
    function touch() as Boolean {
        return false;
    }

    // Adds the instruments' rows to the pause menu.
    function addRows(menu as WatchUi.Menu2) as Void {
    }

    // The app is closing.
    function onStop() as Void {
    }

    // Select on a row: whether it was one of the instruments'.
    function onRow(item as WatchUi.MenuItem, g as Game) as Boolean {
        return false;
    }

}

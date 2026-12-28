import Toybox.Application;
import Toybox.Application.Properties;
import Toybox.Lang;


// The button layouts (design/DESIGN.md, 6.2): four presets, A, B, C and D, each giving UP, START,
// DOWN and BACK one of four choices. Lite plays A's default, fixed; in Premium the player can
// change any button of any preset, stored as <a|b|c|d><Up|Start|Down|Back>, and reset a preset.
// A layout always gives each choice to exactly one button (#65): on the watch a button's new choice
// swaps with the button that had it (SettingsMenu.swap), and a layout the phone set otherwise is
// made whole as the settings are read (PremiumConfig.whole).
// Tilt and tap mode uses no layout: it has a level button and a fire button of its own (6.2, 11.1).
// The round touch watches with two buttons, START and BACK, use no layout either: START fires and BACK
// kicks, and the touch screen steers (6.2, #44).
module Layouts {

    // The keys' prefixes, by layout, and the buttons' names, in a layout's order.
    const PREFIXES = ["a", "b", "c", "d"] as Array<String>;
    const BUTTONS = ["Up", "Start", "Down", "Back"] as Array<String>;

    // A button's choices, the values of its setting in their order (turn left, turn right, thrust,
    // fire), as Input's actions: LEFT 1, RIGHT 2, KICK 4, FIRE 3.
    const CHOICES = [1, 2, 4, 3] as Array<Number>;

    // Each preset's default, the choices of UP, START, DOWN and BACK.
    const DEFAULTS = [
        [0, 1, 3, 2],
        [2, 1, 0, 3],
        [2, 3, 0, 1],
        [1, 3, 0, 2]
    ] as Array<Array<Number>>;

    // A two-button watch's buttons, in a layout's order: UP and DOWN are not there, START fires and
    // BACK kicks, as Input's actions (6.2, #44).
    const TWO = [0, 3, 0, 4] as Array<Number>;
    // Its two buttons, START and BACK, as 1 and 3 in a layout's order.
    const START = 1;
    const BACK = 3;

    // Whether the watch has only START and BACK, and whether its firmware sends onMenu for a held
    // BACK; a test sets them, null reads them again.
    var two as Boolean? = null;
    var heldMenu as Boolean? = null;
    // Whether the watch has a touch screen; a test sets it, null reads it again.
    var touch as Boolean? = null;

    // The watch's buttons, a build-time fact: five, or on the products monkey.jungle's two-button
    // mapping names, two (#44). From the device definitions (make device-table), never from what a
    // firmware reports, so that no five-button watch depends on an unproved report.
    function read() as Void {
        var buttons = Application.loadResource(Rez.Strings.WatchButtons) as String;
        two = !buttons.equals("five");
        heldMenu = buttons.equals("two-menu");
    }

    // Whether the watch is a round touch watch with two buttons, START and BACK, and no UP or DOWN
    // (3.1, 6.7).
    function twoButtons() as Boolean {
        if (two == null) {
            read();
        }
        return two as Boolean;
    }

    // Whether the watch has a touch screen, whether its player turned touch off or not: a build-time
    // fact, from the device definitions as the buttons are (3.1, #148). Six listed products have none,
    // on which monkey.jungle's no-touch mapping (make device-table) gives WatchTouch its none. Never
    // isTouchScreen, which is false on a touch screen turned off (Touch.disabled).
    function touchScreen() as Boolean {
        if (touch == null) {
            touch = !(Application.loadResource(Rez.Strings.WatchTouch) as String).equals("none");
        }
        return touch as Boolean;
    }

    // Whether a two-button watch sends onMenu for a held BACK: `venu3`, `venu3s` and `vivoactive5`,
    // whose definitions hold BACK for the menu; the other five's have no menu at all, and there the
    // game times the hold itself (Input.held, 6.7).
    function firmwareMenu() as Boolean {
        if (heldMenu == null) {
            read();
        }
        return heldMenu as Boolean;
    }

    // A two-button watch's buttons, a new array each time.
    function twoActions() as Array<Number> {
        return TWO.slice(0, null);
    }

    // The action of a button's choice.
    function actionOf(choice as Number) as Number {
        return CHOICES[choice];
    }

    // A preset's default, as the actions of UP, START, DOWN and BACK.
    function defaults(layout as Number) as Array<Number> {
        var choices = DEFAULTS[layout];
        var actions = new [choices.size()] as Array<Number>;
        for (var i = 0; i < choices.size(); i++) {
            actions[i] = actionOf(choices[i]);
        }
        return actions;
    }

    // Puts a preset's buttons back to its default, and its reset back to keep. Premium's
    // properties only: in Lite they are not declared, and this is never called.
    function reset(layout as Number) as Void {
        var prefix = PREFIXES[layout];
        var choices = DEFAULTS[layout];
        try {
            for (var i = 0; i < BUTTONS.size(); i++) {
                Properties.setValue(prefix + BUTTONS[i], choices[i]);
            }
            Properties.setValue(prefix + "Reset", 0);
        } catch (e) {
        }
    }

}

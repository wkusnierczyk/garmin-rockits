import Toybox.Application.Properties;
import Toybox.Lang;
import Toybox.System;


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

    // Whether the watch has only START and BACK, as the watch says; a test sets it, null asks again.
    var two as Boolean? = null;
    // Whether such a watch's held BACK is the firmware's menu, onMenu; likewise.
    var heldMenu as Boolean? = null;

    // Whether the watch is a round touch watch with two buttons, START and BACK, and no UP or DOWN
    // (3.1, #44): the buttons it reports lack UP and DOWN, on a touch screen. Read once. The
    // simulator reports a product's definition, SELECT and ESC on the five that send no menu, MENU
    // too on the three whose held BACK is one (SDK 9.3.0, 2026-12-14); what the watches report is
    // unproved.
    function twoButtons() as Boolean {
        if (two == null) {
            var settings = System.getDeviceSettings();
            var buttons = settings.inputButtons;
            two = settings.isTouchScreen && buttons != 0
                && (buttons & (System.BUTTON_INPUT_UP | System.BUTTON_INPUT_DOWN)) == 0;
        }
        return two as Boolean;
    }

    // Whether a two-button watch sends onMenu for a held BACK, by the MENU it reports among its
    // buttons: the definitions of `venu3`, `venu3s` and `vivoactive5` have it, a hold of BACK; the
    // other five's have no menu at all, and there the game times the hold itself (Input.held, #44).
    function firmwareMenu() as Boolean {
        if (heldMenu == null) {
            heldMenu = twoButtons() && (System.getDeviceSettings().inputButtons & System.BUTTON_INPUT_MENU) != 0;
        }
        return heldMenu as Boolean;
    }

    // A two-button watch's buttons, a new array each time.
    function twoActions() as Array<Number> {
        return TWO.slice(0, null);
    }

    // Tilt and tap mode's level and fire buttons on a two-button watch (#44), as level then fire: the
    // fire button keeps START or BACK, else it is START, the defaults' DOWN among them, and the level
    // button is the other one. Never stored: the settings stay as the phone and a five-button watch
    // read them.
    function twoTilt(fire as Number) as Array<Number> {
        var f = fire == BACK ? BACK : START;
        return [f == START ? BACK : START, f] as Array<Number>;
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

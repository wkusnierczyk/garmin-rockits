import Toybox.Application;
import Toybox.Application.Properties;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;


// The settings on the watch (design/DESIGN.md, 16.3): one row per setting with its value under
// its name, the controls in submenus, then Reset best score. Select steps a live row to its
// next value, except a row whose choice takes from a sibling, a layout's button or the level or fire
// button: select opens its picker, which lists every choice and where each is now (#76). In Lite
// every setting's row is locked: it shows Premium's default, marked, and select does nothing, but
// Control mode, which steps in every edition; Reset best score is live in every edition. Every row
// is a plain MenuItem, the one kind the watches draw as it should be (the playbook's settings
// reference).
//
//   Control mode: Buttons, Tilt and tap or Touch
//   Buttons ▸ (in buttons and Touch mode, whose buttons keep their layout) or Tilt and tap ▸ (in tilt
//     and tap mode), in the same place
//     Buttons: Button layout, Customise layout <current> ▸ (UP, START, DOWN, BACK, Reset to defaults);
//       a button's choice, picked, swaps with the button that had it, so each action is on one button
//     Tilt and tap: Nose up, Level button, Fire button; each button's choice, picked, swaps with the
//       other's when it is that one's, so the two are never the same button
//   the other settings, Reset best score
//
// On a round touch watch with two buttons (#44), Control mode offers Touch and Tilt and tap, no
// Buttons; Touch has no submenu, its two buttons being fixed, and tilt and tap's has Nose up alone, its
// buttons fixed too, START firing and BACK levelling (owner, 2026-12-14).
//
// With the watch's touch turned off, both modes stay offered wherever the watch has a touch screen,
// and read Tilt and press and Touch (disabled) in Premium (owner, 2026-12-28, #148). The watch's touch
// is read again as the menu shows, at each step of Control mode and about once a second while it shows,
// so that a player who turns it on or off while the app runs sees the names follow (#152, #154).
//
// Control mode steps through every mode the watch can play, the ones the edition or the watch's
// touch keeps it from playing marked: in Lite every mode but its own, Tilt and tap · Premium and
// Touch · Premium; in Premium with touch off, Touch (disabled). A step onto one shows it for
// SHOW_MS, then the row reads the mode it has again; it is never stored, and leaving the menu
// reverts at once (owner, 2026-12-28, #150).
//
// A row that cannot act is hidden, and comes back in its place when it can (#56): the four assists,
// Auto-shield among them (#70), with Auto mode off, Shield recharge and Shield bounce with no shield,
// Shield recharge with a permanent one too, Thrust and Kick fires in tilt and tap mode. Each follows
// the row that governs it, so nothing above that row moves.
module SettingsMenu {

    // A menu's items, each a setting's row or one of these, which are no setting.
    // The control mode's submenu: Buttons, or Tilt and tap.
    const MODE = -1;
    // Customise layout <current>.
    const CUSTOMISE = -2;
    // Reset best score: an action, live in every edition (14).
    const RESET_BEST = -4;
    // Reset to defaults, of layout RESET - item: A's is RESET, B's RESET - 1, C's RESET - 2, D's RESET - 3.
    const RESET = -10;

    // The ids of the submenus' rows and of Reset best score.
    const MODE_ID = "controls";
    const CUSTOMISE_ID = "customise";
    const RESET_BEST_ID = "resetBest";

    // The open menu, so that a change made elsewhere shows at once.
    var open as SettingsMenuView? = null;
    // The open picker, over its submenu, so that a change from the phone shows in it at once too.
    var picker as ChoicePickerView? = null;

    // The setting step() last set out to write. A test reads it: in Lite the properties are not
    // declared, so a write of one would fail by itself and hide a broken lock.
    var tried as String? = null;

    // How long Control mode's row shows a mode it cannot take, in milliseconds (#150).
    const SHOW_MS = 3000;
    // The mode the row shows instead of its own, stepped onto and not taken, or null.
    var showing as Number? = null;
    // The one timer that puts the row back, stopped and started again, stopped as the menu goes.
    var showTimer as ModeShowTimer? = null;

    // How often the shown menu reads the watch's touch, in milliseconds (#154).
    const POLL_MS = 1000;
    // The one timer that reads it while a menu shows, started as one shows and stopped as it hides.
    // With the game's frame timer stopped while any menu covers it, the app holds at most two
    // started, this and showTimer, within the watch's default of three (Toybox.Timer).
    var pollTimer as MenuPollTimer? = null;
    // The menu that started it, which alone stops it: a submenu shown before its parent hides, or
    // the other way round, leaves it running for the one that shows.
    var pollFor as SettingsMenuView? = null;

    // The main list, which follows the settings: its rows come and go as they change. The watch's
    // touch read again first, so that its rows are named for it as it is now (#152).
    function build() as SettingsMenuView {
        Touch.refresh();
        return new SettingsMenuView(Rez.Strings.MenuSettings, null);
    }

    function refresh() as Void {
        var menu = open;
        if (menu != null) {
            menu.refresh();
        }
        var choices = picker;
        if (choices != null) {
            choices.refresh();
        }
    }

    // A setting's value now: the stored one, or in Lite the one it shows. A control mode the watch
    // cannot play reads the one the game plays (16.3); on a two-button watch, the level and fire
    // buttons read the two the game plays, BACK and START (#44).
    function valueOf(row as Number, premium as Boolean) as Number {
        if (!premium) {
            return liteValueOf(row);
        }
        var key = SettingRows.KEYS[row];
        var value = PropertyUtils.getChoice(key, SettingRows.DEFAULTS[row], SettingRows.valuesOf(row).size());
        if (key.equals("steer")) {
            return playedMode(value, Edition.hasAccelerometer(), Edition.hasTouchScreen(), Layouts.twoButtons());
        }
        if (Layouts.twoButtons() && (key.equals("tiltLevel") || key.equals("tiltFire"))) {
            return key.equals("tiltFire") ? Layouts.START : Layouts.BACK;
        }
        return value;
    }

    // The control mode the game plays for a stored one: tilt and tap needs the accelerometer and
    // Touch a touch screen, the watch's, whether its touch is turned off or not (#148); without, the
    // game plays buttons, 0 (3.1, 6.6). A two-button watch has no buttons mode: it plays Touch, 2,
    // instead (#44).
    function playedMode(value as Number, accelerometer as Boolean, touchScreen as Boolean, two as Boolean) as Number {
        var played = (value == 1 && !accelerometer) || (value == 2 && !touchScreen) ? 0 : value;
        return two && played == 0 && touchScreen ? 2 : played;
    }

    // What Lite shows, Premium's default but in one row (16.3, #56, #70): Auto mode on, Premium's
    // default, so that the four assists show below it as a teaser, each off; Auto-shield is the one
    // whose default is not, off as Lite plays, so that its recharge and bounce are hidden.
    function liteValueOf(row as Number) as Number {
        var key = SettingRows.KEYS[row];
        if (key.equals("shield")) {
            return 0;
        }
        // On a two-button watch Lite plays Touch, Premium's default there (#44).
        if (key.equals("steer") && Layouts.twoButtons()) {
            return 2;
        }
        return SettingRows.DEFAULTS[row];
    }

    function valueOfKey(key as String, premium as Boolean) as Number {
        return valueOf(SettingRows.indexOf(key), premium);
    }

    // Whether the control mode is tilt and tap; never on a watch without the accelerometer.
    function tiltMode(premium as Boolean) as Boolean {
        return Edition.hasAccelerometer() && valueOfKey("steer", premium) == 1;
    }

    // The text under a row's name, for a value of the setting. Control mode's is marked only on a mode
    // the edition cannot play, in Lite's locked words (#150).
    function subLabel(row as Number, value as Number, premium as Boolean) as String {
        var text = Application.loadResource(valueName(row, value, premium)) as String;
        var plain = premium || (SettingRows.KEYS[row].equals("steer") && available(value, false));
        return plain
            ? text
            : Lang.format(Application.loadResource(Rez.Strings.LockedValue) as String, [text]);
    }

    // A value's name on the watch: the phone's, but in Premium the two control modes that use the
    // screen while the watch's touch is turned off, Tilt and press and Touch (disabled) (owner,
    // 2026-12-28, #148). Lite never says disabled (#150).
    function valueName(row as Number, value as Number, premium as Boolean) as ResourceId {
        if (premium && SettingRows.KEYS[row].equals("steer") && (value == 1 || value == 2) && Touch.disabled()) {
            return value == 1 ? Rez.Strings.SteerTiltAndPress : Rez.Strings.SteerTouchDisabled;
        }
        return SettingRows.valuesOf(row)[value];
    }

    // A row's name on the watch: in a submenu, short, since the submenu says whose it is; elsewhere
    // the phone's.
    function nameOf(row as Number) as String or ResourceId {
        var key = SettingRows.KEYS[row];
        if (key.equals("noseUp")) {
            return Rez.Strings.MenuNoseUp;
        }
        if (key.equals("tiltLevel")) {
            return Rez.Strings.MenuLevelButton;
        }
        if (key.equals("tiltFire")) {
            return Rez.Strings.MenuFireButton;
        }
        var button = inLayout(key) ? Layouts.BUTTONS.indexOf(key.substring(1, null) as String) : -1;
        if (button >= 0) {
            return SettingRows.valuesOf(SettingRows.indexOf("tiltLevel"))[button];
        }
        return SettingRows.nameOf(row);
    }

    function rowFor(row as Number, value as Number, premium as Boolean) as WatchUi.MenuItem {
        return new WatchUi.MenuItem(nameOf(row), subLabel(row, value, premium), SettingRows.KEYS[row], null);
    }

    // The name of an item that is no setting.
    function labelOf(item as Number, premium as Boolean) as String or ResourceId {
        if (item == MODE) {
            return tiltMode(premium) ? valueName(SettingRows.indexOf("steer"), 1, premium) : Rez.Strings.SteerButtons;
        }
        if (item == CUSTOMISE) {
            return Lang.format(Application.loadResource(Rez.Strings.MenuCustomise) as String,
                [Layouts.PREFIXES[valueOfKey("layout", premium)].toUpper()]);
        }
        if (item == RESET_BEST) {
            return Rez.Strings.MenuResetBest;
        }
        return Rez.Strings.MenuResetDefaults;
    }

    // The item of a setting's row or of one that is no setting.
    function itemFor(item as Number, premium as Boolean) as WatchUi.MenuItem {
        if (item >= 0) {
            return rowFor(item, shownValueOf(item, premium), premium);
        }
        if (item == MODE) {
            return new WatchUi.MenuItem(labelOf(item, premium), null, MODE_ID, null);
        }
        if (item == CUSTOMISE) {
            return new WatchUi.MenuItem(labelOf(item, premium), null, CUSTOMISE_ID, null);
        }
        if (item == RESET_BEST) {
            return new WatchUi.MenuItem(labelOf(item, premium), bestLabel(), RESET_BEST_ID, null);
        }
        // Reset to defaults: an action, which Lite shows locked.
        return new WatchUi.MenuItem(labelOf(item, premium), premium ? null : Rez.Strings.LockedAction,
            Layouts.PREFIXES[RESET - item] + "Reset", null);
    }

    // The app's game, which holds the best score.
    function game() as Game {
        return (Application.getApp() as App).game;
    }

    // Reset best score's sub-label: the best score it would reset, the game in progress's score once
    // it beats the stored one (the stored one with no game in progress), in the game-over screen's
    // words.
    function bestLabel() as String {
        return Lang.format(Application.loadResource(Rez.Strings.BestScore) as String, [game().record()]);
    }

    // The best score over all games from the game in progress, or from 0 with none, stored and in the
    // game, and the open menu shows it.
    function resetBest() as Void {
        game().resetBest();
        refresh();
    }

    // Whether a key is one of a layout's buttons or its reset (6.2).
    function inLayout(key as String) as Boolean {
        if (key.length() < 3 || Layouts.PREFIXES.indexOf(key.substring(0, 1) as String) < 0) {
            return false;
        }
        var rest = key.substring(1, null) as String;
        return Layouts.BUTTONS.indexOf(rest) >= 0 || rest.equals("Reset");
    }

    // Whether a setting's row is in one of the controls' submenus rather than the main list. The
    // layouts' resets are in none: the watch has Reset to defaults instead, the phone the rows.
    function inSubmenu(key as String) as Boolean {
        return key.equals("layout") || key.equals("noseUp") || key.equals("tiltLevel") || key.equals("tiltFire")
            || inLayout(key);
    }

    // The main list: Control mode, the mode's submenu, the other settings that show, Reset best
    // score. About is not here but in the long UP's menu (PauseMenu, #67).
    function mainItems(premium as Boolean) as Array<Number> {
        var items = [] as Array<Number>;
        for (var row = 0; row < SettingRows.KEYS.size(); row++) {
            var key = SettingRows.KEYS[row];
            if (!inSubmenu(key) && shown(key, premium)) {
                items.add(row);
            }
            if (key.equals("steer") && hasModeItems(premium)) {
                items.add(MODE);
            }
        }
        items.add(RESET_BEST);
        return items;
    }

    // Whether the control mode has a submenu: every mode has but Touch on a two-button watch, whose
    // two buttons are fixed (#44).
    function hasModeItems(premium as Boolean) as Boolean {
        return !Layouts.twoButtons() || tiltMode(premium);
    }

    // The control mode's submenu: in buttons mode the layout and its customising, and in Touch mode
    // too, whose buttons keep the layout (6.2); in tilt and tap mode what nose up does and the level
    // and fire buttons.
    function modeItems(premium as Boolean) as Array<Number> {
        if (tiltMode(premium) && Layouts.twoButtons()) {
            // Its buttons fixed, START firing and BACK levelling (owner, 2026-12-14, #44).
            return [SettingRows.indexOf("noseUp")] as Array<Number>;
        }
        if (tiltMode(premium)) {
            return [SettingRows.indexOf("noseUp"), SettingRows.indexOf("tiltLevel"), SettingRows.indexOf("tiltFire")]
                as Array<Number>;
        }
        return [SettingRows.indexOf("layout"), CUSTOMISE] as Array<Number>;
    }

    // A layout's submenu: its four buttons, then Reset to defaults.
    function layoutItems(layout as Number) as Array<Number> {
        var prefix = Layouts.PREFIXES[layout];
        var items = [] as Array<Number>;
        for (var b = 0; b < Layouts.BUTTONS.size(); b++) {
            items.add(SettingRows.indexOf(prefix + Layouts.BUTTONS[b]));
        }
        items.add(RESET - layout);
        return items;
    }

    // Whether the watch has what a setting needs: the control mode a second mode, by the
    // accelerometer or the touch screen, turned off or not (#148), and the shake the accelerometer.
    function offered(key as String) as Boolean {
        if (key.equals("steer")) {
            return Edition.hasAccelerometer() || Edition.hasTouchScreen();
        }
        return !key.equals("shake") || Edition.hasAccelerometer();
    }

    // Whether a setting's row shows: the watch has what it needs, and it can act as the settings
    // stand (#56). The assists, Auto-shield among them (#70), act only with Auto mode on, bounce only
    // with a shield, which needs both, recharge only with a timed one, 1 s or 2 s, and in tilt and tap
    // mode the ship thrusts by pitch, so Thrust and Kick fires do nothing.
    function shown(key as String, premium as Boolean) as Boolean {
        if (!offered(key)) {
            return false;
        }
        var auto = valueOfKey("autoMode", premium) == 1;
        if (key.equals("autoShoot") || key.equals("autoRotate") || key.equals("autoThrust") || key.equals("shield")) {
            return auto;
        }
        if (key.equals("recharge")) {
            var shield = valueOfKey("shield", premium);
            return auto && (shield == 1 || shield == 2);
        }
        if (key.equals("bounce")) {
            return auto && valueOfKey("shield", premium) != 0;
        }
        if (key.equals("thrust") || key.equals("kickTiming")) {
            return !tiltMode(premium);
        }
        return true;
    }

    // The values select steps through, or a picker lists: all of a setting's, but the control modes
    // the watch cannot play, tilt and tap without the accelerometer, Touch without a touch screen (one
    // whose touch is turned off has one, #148) and Buttons on a two-button watch. The level and fire
    // buttons offer every button too, and a choice the other has swaps the two (#69).
    function choicesOf(row as Number, premium as Boolean) as Array<Number> {
        var steer = SettingRows.KEYS[row].equals("steer");
        var two = Layouts.twoButtons();
        var choices = [] as Array<Number>;
        for (var v = 0; v < SettingRows.valuesOf(row).size(); v++) {
            if (!steer || playedMode(v, Edition.hasAccelerometer(), Edition.hasTouchScreen(), two) == v) {
                choices.add(v);
            }
        }
        return choices;
    }

    // The value after a setting's current one, among its choices.
    function nextOf(row as Number, premium as Boolean) as Number {
        return nextAfter(row, valueOf(row, premium), premium);
    }

    // The value after one given, among a setting's choices.
    function nextAfter(row as Number, now as Number, premium as Boolean) as Number {
        var choices = choicesOf(row, premium);
        for (var i = 0; i < choices.size(); i++) {
            if (choices[i] > now) {
                return choices[i];
            }
        }
        return choices[0];
    }

    // The settings that never share a value with a setting: a layout's other buttons, each action
    // on one of them (6.2, #65), and tilt and tap mode's other button, the level and fire buttons
    // never the same one (#69). None for any other setting.
    function peersOf(key as String) as Array<String> {
        if (key.equals("tiltLevel")) {
            return ["tiltFire"] as Array<String>;
        }
        if (key.equals("tiltFire")) {
            return ["tiltLevel"] as Array<String>;
        }
        var peers = [] as Array<String>;
        if (inLayout(key) && Layouts.BUTTONS.indexOf(key.substring(1, null) as String) >= 0) {
            var prefix = key.substring(0, 1) as String;
            for (var b = 0; b < Layouts.BUTTONS.size(); b++) {
                var other = prefix + Layouts.BUTTONS[b];
                if (!other.equals(key)) {
                    peers.add(other);
                }
            }
        }
        return peers;
    }

    // A setting takes a value, and the peer that had it takes this one's old one, so that a layout
    // keeps each action on one button and the level and fire buttons stay apart (6.2, #65, #69). The
    // setting is written first, so that a write that fails leaves nothing changed; should the peer's
    // fail after it, the setting is put back, so the two never share a value.
    function swap(key as String, next as Number, premium as Boolean) as Void {
        var old = valueOfKey(key, premium);
        var holder = null as String?;
        var peers = peersOf(key);
        for (var p = 0; p < peers.size() && holder == null; p++) {
            if (valueOfKey(peers[p], premium) == next) {
                holder = peers[p];
            }
        }
        Properties.setValue(key, next);
        if (holder != null) {
            try {
                Properties.setValue(holder, old);
            } catch (e) {
                Properties.setValue(key, old);
                throw e;
            }
        }
    }

    // Whether select on a setting's row opens its picker rather than stepping it (16.3, #76): a
    // layout's button or the level or fire button, whose choice takes from a sibling, so that a step
    // through the choices would swap at each one passed. Never in Lite, whose rows are locked.
    function picks(key as String, premium as Boolean) as Boolean {
        return premium && peersOf(key).size() > 0 && !fixedOnTwo(key);
    }

    // Whether a setting is fixed on a two-button watch: the level and fire buttons, START firing and
    // BACK levelling there (owner, 2026-12-14, #44). Their rows are not shown there.
    function fixedOnTwo(key as String) as Boolean {
        return Layouts.twoButtons() && (key.equals("tiltLevel") || key.equals("tiltFire"));
    }

    // A label or a resource, as text.
    function textOf(label as String or ResourceId) as String {
        return label instanceof String ? label as String : Application.loadResource(label as ResourceId) as String;
    }

    // Where a choice of a row that picks is now, under the choice in its picker (16.3, #76): for a
    // layout's button, the button of the layout that has that action now, Now on DOWN; for the level
    // or fire button, what that button does now, Fire button, Level button or Nothing. The row's own
    // choice reads This button, or This one.
    function whereIs(key as String, value as Number, premium as Boolean) as String or ResourceId {
        var layout = inLayout(key);
        if (value == valueOfKey(key, premium)) {
            return layout ? Rez.Strings.PickerThisButton : Rez.Strings.PickerThisOne;
        }
        var peers = peersOf(key);
        for (var p = 0; p < peers.size(); p++) {
            if (valueOfKey(peers[p], premium) == value) {
                var name = nameOf(SettingRows.indexOf(peers[p]));
                return layout
                    ? Lang.format(Application.loadResource(Rez.Strings.PickerNowOn) as String, [textOf(name)])
                    : name;
            }
        }
        return Rez.Strings.PickerNothing;
    }

    // A choice picked for a row that picks (#76): stored and applied, the peer that had it taking the
    // row's old one, a single swap however far apart the two are. The row's own choice, or a locked
    // row, writes nothing.
    function choose(key as String, value as Number) as Boolean {
        var premium = Edition.isPremium();
        var row = SettingRows.indexOf(key);
        if (row < 0 || !picks(key, premium) || value == valueOf(row, premium)) {
            return false;
        }
        tried = key;
        try {
            swap(key, value, premium);
        } catch (e) {
            return false;
        }
        changed(key);
        return true;
    }

    // Select on a setting's row: its next value, stored and applied; on a layout's button or the
    // level or fire button, the peer that had the value takes its old one, though on the watch those
    // rows pick (choose) rather than step; on a layout's reset, its default buttons. A locked row
    // writes nothing.
    function step(key as String) as Boolean {
        var premium = Edition.isPremium();
        var row = SettingRows.indexOf(key);
        if (key.equals("steer")) {
            return stepMode(premium);
        }
        if (!premium || row < 0 || fixedOnTwo(key)) {
            return false;
        }
        tried = key;
        if (inLayout(key) && (key.substring(1, null) as String).equals("Reset")) {
            // Reset acts at once: the layout's buttons back to their defaults, and itself to keep.
            Layouts.reset(Layouts.PREFIXES.indexOf(key.substring(0, 1) as String));
        } else {
            try {
                swap(key, nextOf(row, premium), premium);
            } catch (e) {
                return false;
            }
        }
        changed(key);
        return true;
    }

    // Whether the edition plays a control mode as it is (#150): Lite only its own, Buttons, or Touch on
    // a two-button watch; Premium every mode but Touch while the watch's touch is turned off. Tilt and
    // press, tilt and tap with touch off, is Premium's to take.
    function available(value as Number, premium as Boolean) as Boolean {
        if (!premium) {
            return value == liteValueOf(SettingRows.indexOf("steer"));
        }
        return value != 2 || !Touch.disabled();
    }

    // The value a row shows: its own, but Control mode's while it shows a mode it cannot take.
    function shownValueOf(row as Number, premium as Boolean) as Number {
        var shown = showing;
        return shown != null && SettingRows.KEYS[row].equals("steer") ? shown : valueOf(row, premium);
    }

    // Select on Control mode (owner, 2026-12-28, #150): the next mode the watch can play, from the one
    // shown. One the edition plays is taken, stored if it is not the mode the row has; one it cannot is
    // shown for SHOW_MS and stored never, a select meanwhile stepping on from it. Lite, whose one
    // mode it plays is its own, never writes. Whether the row changed. The watch's touch is read again
    // first (#152), so that the step goes by it as it is now, turned on or off since the menu opened;
    // every way out refreshes the open menu, so that its names follow it too.
    function stepMode(premium as Boolean) as Boolean {
        var row = SettingRows.indexOf("steer");
        if (row < 0 || !offered("steer")) {
            return false;
        }
        Touch.refresh();
        var now = valueOf(row, premium);
        var shown = showing;
        var next = nextAfter(row, shown != null ? shown : now, premium);
        if (!available(next, premium)) {
            showing = next;
            restartShowing();
            refresh();
            return true;
        }
        stopShowing();
        if (next == now || !premium) {
            refresh();
            return shown != null;
        }
        tried = "steer";
        try {
            Properties.setValue("steer", next);
        } catch (e) {
            refresh();
            return false;
        }
        changed("steer");
        return true;
    }

    // The timer for SHOW_MS from now, the one there is, started again.
    function restartShowing() as Void {
        var timer = showTimer;
        if (timer == null) {
            timer = new ModeShowTimer();
            showTimer = timer;
        }
        timer.stop();
        timer.start(ModeShowEnd.callback(), SHOW_MS, false);
    }

    // The row shows its own mode from here on, and the timer stops.
    function stopShowing() as Void {
        showing = null;
        var timer = showTimer;
        if (timer != null) {
            timer.stop();
        }
    }

    // The time is up: the row reads its own mode again. Only the open menu is touched, so a callback
    // after the menu went touches nothing.
    function revert() as Void {
        var shown = showing;
        stopShowing();
        if (shown != null) {
            refresh();
            redraw();
        }
    }

    // How many times the menu asked to be drawn again after the time was up; a test reads it.
    var redraws as Number = 0;

    // The watch's touch read about once a second while a menu shows (#154): a product without a touch
    // screen has nothing to read, and Lite's names never depend on touch (#150), so no timer there.
    // The one timer there is, started again.
    function startPolling(menu as SettingsMenuView) as Void {
        if (!Layouts.touchScreen() || !Edition.isPremium()) {
            return;
        }
        pollFor = menu;
        var timer = pollTimer;
        if (timer == null) {
            timer = new MenuPollTimer();
            pollTimer = timer;
        }
        timer.stop();
        timer.start(MenuPollTick.callback(), POLL_MS, true);
    }

    function stopPolling(menu as SettingsMenuView) as Void {
        var timer = pollTimer;
        if (timer != null && pollFor == menu) {
            pollFor = null;
            timer.stop();
        }
    }

    // A poll (#154): the watch's touch read again (Touch.refresh, which declines while the game has
    // touch otherwise than the player left it, for the settle after its own switch, and after a
    // throw), and if touch turned on or off, the open menu's names and the tilt and tap submenu's
    // title follow and the menu is drawn again, a timer's callback being no input. A mode shown for
    // SHOW_MS is left alone: its own revert refreshes the row, by the new reading. Only the open menu
    // is touched, so a callback after the menu went touches nothing. Whether the menu changed.
    function poll() as Boolean {
        if (open == null) {
            return false;
        }
        var was = Touch.disabled();
        if (!Touch.refresh() || Touch.disabled() == was || showing != null) {
            return false;
        }
        refresh();
        redraw();
        return true;
    }

    // The open menu drawn again: a timer's callback is no input, after which the watch would draw it
    // by itself, so the row would keep the shown mode until the next press.
    function redraw() as Void {
        redraws++;
        WatchUi.requestUpdate();
    }

    // A setting changed here: the game plays by it, and the open menu shows it.
    function changed(key as String) as Void {
        // The system calls this for a change from the phone, not for one made here.
        (Application.getApp() as App).onSettingsChanged();
        // Rows below this one may have come or gone: the focus stays on it.
        var menu = open;
        if (menu != null) {
            menu.keepFocus(key);
        }
    }

}


class SettingsMenuView extends WatchUi.Menu2 {

    // What each item is, in order: a setting's row, or SettingsMenu's code of an item that is none.
    private var _items as Array<Number> = [] as Array<Number>;
    // The main list, whose rows follow the settings, rather than a submenu's fixed ones.
    private var _main as Boolean = false;
    // Rows came or went since select last kept the focus.
    private var _moved as Boolean = false;
    // The row this view last put the focus on, or -1. Menu2 has no getFocus: a test reads this.
    private var _focus as Number = -1;
    // Tilt and tap's submenu, whose title is the mode's name, which follows the watch's touch: Tilt and
    // tap, or Tilt and press with touch off (#152). Every other title stays as it was given.
    private var _tilt as Boolean = false;
    // The title as last given, which a test reads: Menu2 has no getTitle.
    private var _title as String or ResourceId;

    // A submenu with the items given, or with none given the main list.
    function initialize(title as String or ResourceId, items as Array<Number>?) {
        Menu2.initialize({ :title => title });
        _title = title;
        var premium = Edition.isPremium();
        _main = items == null;
        show(items == null ? SettingsMenu.mainItems(premium) : items as Array<Number>, premium);
        _moved = false;
    }

    // This submenu is tilt and tap's, titled with the mode's name as it reads now (#152).
    function tiltTitled() as Void {
        _tilt = true;
    }

    // The title as last given.
    function title() as String or ResourceId {
        return _title;
    }

    // The row this view last put the focus on, or -1 if none.
    function focused() as Number {
        return _focus;
    }

    // The focus on a row, which the view remembers.
    function focusOn(at as Number) as Void {
        _focus = at;
        setFocus(at);
    }

    // What each item is, in order.
    function items() as Array<Number> {
        return _items;
    }

    // The rows made the items given. Menu2 has no insert: from the first item that differs, each row
    // is made again in its place, and the list grows or shrinks at its end. A row that comes or goes
    // follows the one that governs it, so the rows above that one stay as they are. The first index
    // that differs, or -1 if none does.
    private function show(items as Array<Number>, premium as Boolean) as Number {
        var from = 0;
        while (from < _items.size() && from < items.size() && _items[from] == items[from]) {
            from++;
        }
        if (from == _items.size() && from == items.size()) {
            return -1;
        }
        for (var i = from; i < items.size(); i++) {
            var item = SettingsMenu.itemFor(items[i], premium);
            if (i < _items.size()) {
                updateItem(item, i);
            } else {
                addItem(item);
            }
        }
        for (var i = _items.size() - 1; i >= items.size(); i--) {
            deleteItem(i);
        }
        _items = items;
        _moved = true;
        return from;
    }

    // The focus on the row select stepped, once rows have come or gone: refresh() put it on the row
    // before the first that changed, which in buttons and tilt and tap mode is the mode's submenu,
    // not Control mode.
    function keepFocus(key as String) as Void {
        if (_moved) {
            _moved = false;
            var at = findItemById(key);
            if (at >= 0) {
                focusOn(at);
            }
        }
    }

    // The rows that show, the values under them, and the names that follow a setting: the mode's
    // submenu follows Control mode, Customise layout follows Button layout; and the best score under
    // its reset.
    function refresh() as Void {
        var premium = Edition.isPremium();
        if (_main) {
            // Menu2 keeps its focus's index, which after rows came or went may be another row or
            // past the end (a change from the phone). The focus goes to the row before the first
            // that changed: the one that governs it.
            var from = show(SettingsMenu.mainItems(premium), premium);
            if (from >= 0) {
                var at = from - 1;
                if (at > _items.size() - 1) {
                    at = _items.size() - 1;
                }
                focusOn(at < 0 ? 0 : at);
            }
        }
        for (var i = 0; i < _items.size(); i++) {
            var item = getItem(i);
            var code = _items[i];
            if (item != null && code >= 0) {
                item.setSubLabel(SettingsMenu.subLabel(code, SettingsMenu.shownValueOf(code, premium), premium));
            } else if (item != null && (code == SettingsMenu.MODE || code == SettingsMenu.CUSTOMISE)) {
                item.setLabel(SettingsMenu.labelOf(code, premium));
            } else if (item != null && code == SettingsMenu.RESET_BEST) {
                item.setSubLabel(SettingsMenu.bestLabel());
            }
        }
        if (_tilt && SettingsMenu.tiltMode(premium)) {
            // The same submenu, its rows tilt and tap's, under the name the mode reads now; a mode
            // changed on the phone while it is open leaves its title, as its rows, as they were.
            _title = SettingsMenu.valueName(SettingRows.indexOf("steer"), 1, premium);
            setTitle(_title);
        }
    }

    // Shown, opened or back from a submenu, a picker or another app: named for the watch's touch as it
    // is now (#152), and read again about once a second while it shows (#154).
    function onShow() as Void {
        Menu2.onShow();
        SettingsMenu.open = self;
        Touch.refresh();
        refresh();
        SettingsMenu.startPolling(self);
    }

    // Leaving the menu, or covering it with a submenu, puts Control mode's row back at once (#150),
    // and stops reading the watch's touch (#154). The open menu is forgotten only if it is this one:
    // a submenu shown before its parent hides stays the open one (#155's review).
    function onHide() as Void {
        Menu2.onHide();
        if (SettingsMenu.open == self) {
            SettingsMenu.open = null;
        }
        SettingsMenu.stopShowing();
        SettingsMenu.stopPolling(self);
    }

}


// Control mode's one timer (#150): the watch's Timer.Timer, made at the first start. A test sets
// calls, and each start and stop is recorded there instead, the callback kept for the test to call,
// the watch's timer left alone; null, as in every build that is not a test's, it is the watch's.
class ModeShowTimer {

    static var calls as Array<String>? = null;
    static var callback as (Method() as Void)? = null;

    private var _timer as Timer.Timer? = null;

    function initialize() {
    }

    function start(done as Method() as Void, ms as Number, repeat as Boolean) as Void {
        var record = calls;
        if (record != null) {
            record.add("start " + ms + (repeat ? " repeat" : " once"));
            callback = done;
            return;
        }
        var timer = _timer;
        if (timer == null) {
            timer = new Timer.Timer();
            _timer = timer;
        }
        timer.start(done, ms, repeat);
    }

    function stop() as Void {
        var record = calls;
        if (record != null) {
            record.add("stop");
            return;
        }
        var timer = _timer;
        if (timer != null) {
            timer.stop();
        }
    }

}


// The menu's reading of the watch's touch, its one repeating timer (#154): the watch's Timer.Timer,
// made at the first start; a test sets calls, as ModeShowTimer's, its own so that the two are told
// apart.
class MenuPollTimer {

    static var calls as Array<String>? = null;
    static var callback as (Method() as Void)? = null;

    private var _timer as Timer.Timer? = null;

    function initialize() {
    }

    function start(done as Method() as Void, ms as Number, repeat as Boolean) as Void {
        var record = calls;
        if (record != null) {
            record.add("start " + ms + (repeat ? " repeat" : " once"));
            callback = done;
            return;
        }
        var timer = _timer;
        if (timer == null) {
            timer = new Timer.Timer();
            _timer = timer;
        }
        timer.start(done, ms, repeat);
    }

    function stop() as Void {
        var record = calls;
        if (record != null) {
            record.add("stop");
            return;
        }
        var timer = _timer;
        if (timer != null) {
            timer.stop();
        }
    }

}


// The menu's poll as a callback (#154).
class MenuPollTick {

    private static var _one as MenuPollTick? = null;

    function initialize() {
    }

    static function callback() as Method() as Void {
        var one = _one;
        if (one == null) {
            one = new MenuPollTick();
            _one = one;
        }
        return one.method(:fire);
    }

    function fire() as Void {
        SettingsMenu.poll();
    }

}


// The timer's callback that ends Control mode's showing (#150): a Method needs an object, and a
// module's function has none.
class ModeShowEnd {

    private static var _one as ModeShowEnd? = null;

    function initialize() {
    }

    static function callback() as Method() as Void {
        var one = _one;
        if (one == null) {
            one = new ModeShowEnd();
            _one = one;
        }
        return one.method(:fire);
    }

    function fire() as Void {
        SettingsMenu.revert();
    }

}


class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {

    // The menu this delegate is the input of, a picker's parent.
    private var _view as SettingsMenuView;

    function initialize(view as SettingsMenuView) {
        Menu2InputDelegate.initialize();
        _view = view;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId() as String;
        var premium = Edition.isPremium();
        if (!id.equals("steer") && SettingsMenu.showing != null) {
            // Control mode's row back at once, before anything covers the list or another row
            // changes (#150); the list's onHide does it too, as the menu goes.
            SettingsMenu.stopShowing();
            SettingsMenu.refresh();
        }
        if (id.equals(SettingsMenu.MODE_ID)) {
            push(item, SettingsMenu.modeItems(premium), SettingsMenu.tiltMode(premium));
        } else if (id.equals(SettingsMenu.CUSTOMISE_ID)) {
            push(item, SettingsMenu.layoutItems(SettingsMenu.valueOfKey("layout", premium)), false);
        } else if (id.equals(SettingsMenu.RESET_BEST_ID)) {
            WatchUi.pushView(new WatchUi.Confirmation(Application.loadResource(Rez.Strings.ResetBestConfirm) as String),
                new ResetBestDelegate(), WatchUi.SLIDE_IMMEDIATE);
        } else if (SettingsMenu.picks(id, premium)) {
            // Over this submenu, which hides: the choice reaches it as the picker's parent.
            var picker = new ChoicePickerView(id, _view);
            over(picker, new ChoicePickerDelegate(picker));
        } else {
            SettingsMenu.step(id);
        }
    }

    // A submenu titled as its row; tilt and tap's title follows the watch's touch (#152).
    private function push(item as WatchUi.MenuItem, items as Array<Number>, tilt as Boolean) as Void {
        var view = new SettingsMenuView(item.getLabel(), items);
        if (tilt) {
            view.tiltTitled();
        }
        over(view, new SettingsMenuDelegate(view));
    }

    // A submenu or a picker over this menu. A test stands in for it, having no view stack to push onto.
    function over(view as WatchUi.Menu2, delegate as WatchUi.Menu2InputDelegate) as Void {
        WatchUi.pushView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

}


// A row's picker (16.3, #76): a Menu2 over the submenu, titled with the row's name, an item for each
// choice, each with where that choice is now under it, the focus on the row's own. Scrolling changes
// nothing; START on a choice applies it, a single swap, and goes back to the submenu with the focus on
// the row; BACK goes back with nothing changed.
class ChoicePickerView extends WatchUi.Menu2 {

    // The row's setting.
    private var _key as String;
    // The submenu the row is in, which the choice refreshes and puts the focus on the row of.
    private var _parent as SettingsMenuView?;

    function initialize(key as String, parent as SettingsMenuView?) {
        var premium = Edition.isPremium();
        var row = SettingRows.indexOf(key);
        var now = SettingsMenu.valueOf(row, premium);
        Menu2.initialize({ :title => SettingsMenu.nameOf(row) });
        _key = key;
        _parent = parent;
        var choices = SettingsMenu.choicesOf(row, premium);
        for (var i = 0; i < choices.size(); i++) {
            var choice = choices[i];
            addItem(new WatchUi.MenuItem(SettingRows.valuesOf(row)[choice],
                SettingsMenu.whereIs(key, choice, premium), choice, null));
        }
        var at = choices.indexOf(now);
        setFocus(at < 0 ? 0 : at);
    }

    // Where each choice is now, again: a change from the phone while the picker is open (#76).
    function refresh() as Void {
        var premium = Edition.isPremium();
        for (var i = 0; getItem(i) != null; i++) {
            var item = getItem(i) as WatchUi.MenuItem;
            item.setSubLabel(SettingsMenu.whereIs(_key, item.getId() as Number, premium));
        }
    }

    function onShow() as Void {
        Menu2.onShow();
        SettingsMenu.picker = self;
        refresh();
    }

    function onHide() as Void {
        Menu2.onHide();
        SettingsMenu.picker = null;
    }

    // The choice applied, as START on it does before the picker goes: the submenu's rows show it, both
    // of a swap, and its focus is on the row. Whether anything changed.
    function choose(value as Number) as Boolean {
        var changed = SettingsMenu.choose(_key, value);
        var parent = _parent;
        if (parent != null) {
            parent.refresh();
            var at = parent.findItemById(_key);
            if (at >= 0) {
                parent.focusOn(at);
            }
        }
        return changed;
    }

}


// START on a choice applies it and goes back; BACK goes back and changes nothing.
class ChoicePickerDelegate extends WatchUi.Menu2InputDelegate {

    private var _picker as ChoicePickerView;

    function initialize(picker as ChoicePickerView) {
        Menu2InputDelegate.initialize();
        _picker = picker;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        _picker.choose(item.getId() as Number);
        leave();
    }

    // Menu2InputDelegate's own BACK goes back too; this one is the same, said here so that a test
    // can hold it to writing nothing.
    function onBack() as Void {
        leave();
    }

    // Back to the submenu: the picker popped. A test stands in for it, having no view to pop.
    function leave() as Void {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }

}


// Reset best score's question: yes resets it, no leaves it. The confirmation goes by itself.
class ResetBestDelegate extends WatchUi.ConfirmationDelegate {

    function initialize() {
        ConfirmationDelegate.initialize();
    }

    function onResponse(response as WatchUi.Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            SettingsMenu.resetBest();
        }
        return true;
    }

}

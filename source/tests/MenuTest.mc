import Toybox.Application;
import Toybox.Application.Properties;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Test;
import Toybox.WatchUi;


(:test)
class MenuTest {

    // Rows are made from (row, value, premium), so any build can check both editions' (16.3). Lite
    // shows Premium's defaults, but Auto-shield off (#56, #70), and Control mode, which steps in Lite
    // too, its own mode unmarked (#150).
    (:test)
    static function litesRowsShowPremiumsDefaultsLocked(logger as Test.Logger) as Boolean {
        Check.five();
        for (var row = 0; row < SettingRows.KEYS.size(); row++) {
            var key = SettingRows.KEYS[row];
            var value = key.equals("shield") ? 0 : SettingRows.DEFAULTS[row];
            Check.equal(SettingsMenu.valueOf(row, false), value, key);
            var plain = SettingsMenu.subLabel(row, value, true);
            Test.assertEqual(SettingsMenu.subLabel(row, value, false), key.equals("steer") ? plain : plain + " · Premium");
        }
        // Premium out of the box (#70): Auto mode on, Auto-shield 2 s, the other three assists off.
        Check.equal(SettingRows.defaultOf("autoMode"), 1, "Premium's Auto mode on by default");
        Check.equal(SettingRows.defaultOf("shield"), 2, "Premium's Auto-shield 2 s by default");
        Check.equal(SettingRows.defaultOf("autoShoot"), 0, "Auto-shoot off by default");
        Check.equal(SettingRows.defaultOf("autoRotate"), 0, "Auto-rotate off by default");
        Check.equal(SettingRows.defaultOf("autoThrust"), 0, "Auto-thrust off by default");
        return true;
    }

    // A change from the phone that takes rows away from under the focus: the focus goes to the row
    // that governs them, never past the end (#56).
    (:test)
    static function theFocusFollowsAChangeFromThePhone(logger as Test.Logger) as Boolean {
        Check.five();
        if (!Edition.isPremium()) {
            return true;
        }
        var was = SettingsMenu.valueOfKey("autoMode", true);
        var shieldWas = SettingsMenu.valueOfKey("shield", true);
        try {
            Properties.setValue("autoMode", 1);
            Properties.setValue("shield", 2);
            var view = new SettingsMenuView("Settings", null);
            SettingsMenu.open = view;
            var size = view.items().size();
            view.focusOn(size - 1);
            Test.assertEqual(itemOf(view, size - 1).getId() as String, SettingsMenu.RESET_BEST_ID);
            // As the system calls it for a change made on the phone.
            Properties.setValue("autoMode", 0);
            (Application.getApp() as App).onSettingsChanged();
            Check.equal(view.items().size(), size - 6, "the four assists, recharge and bounce gone");
            Check.equal(view.focused(), view.findItemById("autoMode"), "the focus on Auto mode");
            Test.assert(view.focused() < view.items().size());
            // Nothing changed, nothing moves.
            view.focusOn(2);
            (Application.getApp() as App).onSettingsChanged();
            Check.equal(view.focused(), 2, "the focus where it was");
        } finally {
            SettingsMenu.open = null;
            Properties.setValue("autoMode", was);
            Properties.setValue("shield", shieldWas);
        }
        return true;
    }

    // The ids of a menu's rows, as it shows them.
    private static function idsOf(view as SettingsMenuView) as String {
        var ids = [] as Array<String>;
        for (var i = 0; view.getItem(i) != null; i++) {
            ids.add(itemOf(view, i).getId() as String);
        }
        return ids.toString();
    }

    // The ids the rows of a list of items have.
    private static function idsFor(items as Array<Number>) as String {
        var ids = [] as Array<String>;
        for (var i = 0; i < items.size(); i++) {
            ids.add(SettingsMenu.itemFor(items[i], false).getId() as String);
        }
        return ids.toString();
    }

    // Lite's teaser (16.3, #56, #70): Auto mode on and locked, the four assists below it each off and
    // locked, Auto-shield the fourth, and so no recharge or bounce; Thrust and Kick fires, as in
    // buttons mode.
    (:test)
    static function litesTeaser(logger as Test.Logger) as Boolean {
        Check.five();
        var main = SettingsMenu.mainItems(false);
        var auto = main.indexOf(SettingRows.indexOf("autoMode"));
        Test.assert(auto > 0);
        var assists = ["autoShoot", "autoRotate", "autoThrust", "shield"] as Array<String>;
        for (var i = 0; i < assists.size(); i++) {
            var row = SettingRows.indexOf(assists[i]);
            Check.equal(main[auto + 1 + i], row, assists[i] + " below Auto mode");
            Test.assertEqual(text(SettingsMenu.itemFor(row, false).getSubLabel()), "Off · Premium");
        }
        Test.assertEqual(text(SettingsMenu.itemFor(SettingRows.indexOf("autoMode"), false).getSubLabel()), "On · Premium");
        Test.assertEqual(text(SettingsMenu.itemFor(SettingRows.indexOf("shield"), false).getLabel()), "Auto-shield");
        Check.equal(main[auto + 5], SettingRows.indexOf("rocks"), "no recharge or bounce: Rocks next");
        Test.assert(main.indexOf(SettingRows.indexOf("recharge")) < 0 && main.indexOf(SettingRows.indexOf("bounce")) < 0);
        Test.assert(main.indexOf(SettingRows.indexOf("thrust")) > 0 && main.indexOf(SettingRows.indexOf("kickTiming")) > 0);
        // Fire, with the weapons' rows before Shot range, never hidden: Single, as Lite plays (6.4, #60).
        var fire = SettingRows.indexOf("fireMode");
        Check.equal(main[main.indexOf(fire) + 1], SettingRows.indexOf("range"), "Fire before Shot range");
        Test.assertEqual(text(SettingsMenu.itemFor(fire, false).getSubLabel()), "Single · Premium");
        if (!Edition.isPremium()) {
            Test.assertEqual(idsOf(new SettingsMenuView("Settings", null)), idsFor(main));
        }
        return true;
    }

    // Premium's rows that cannot act are hidden, and come back in their place (16.3, #56, #70): the
    // four assists with Auto mode off, recharge and bounce with Auto-shield off or Auto mode off,
    // recharge with a permanent shield too, Thrust and Kick fires in tilt and tap mode. The open menu follows select at once, and a change
    // from the phone too.
    (:test)
    static function rowsThatCannotActAreHidden(logger as Test.Logger) as Boolean {
        Check.five();
        Check.touchOn();
        if (!Edition.isPremium()) {
            return true;
        }
        var keys = ["autoMode", "shield", "steer"] as Array<String>;
        var was = [] as Array<Number>;
        for (var k = 0; k < keys.size(); k++) {
            was.add(SettingsMenu.valueOfKey(keys[k], true));
        }
        try {
            Properties.setValue("autoMode", 0);
            Properties.setValue("shield", 0);
            Properties.setValue("steer", 0);
            var view = new SettingsMenuView("Settings", null);
            SettingsMenu.open = view;
            var main = SettingsMenu.mainItems(true);
            Test.assertEqual(idsOf(view), idsFor(main));
            Test.assertEqual(view.items().toString(), main.toString());
            var gone = ["autoShoot", "autoRotate", "autoThrust", "shield", "recharge", "bounce"] as Array<String>;
            for (var i = 0; i < gone.size(); i++) {
                Test.assertMessage(view.findItemById(gone[i]) < 0, gone[i] + " hidden");
            }
            var auto = view.findItemById("autoMode");
            var size = view.items().size();

            // Auto mode on: the four assists below it, Auto-shield off and so no recharge or bounce,
            // the rows above it where they were.
            SettingsMenu.step("autoMode");
            Check.equal(view.findItemById("autoMode"), auto, "Auto mode in its place");
            Check.equal(view.findItemById("autoShoot"), auto + 1, "Auto-shoot");
            Check.equal(view.findItemById("autoRotate"), auto + 2, "Auto-rotate");
            Check.equal(view.findItemById("autoThrust"), auto + 3, "Auto-thrust");
            Check.equal(view.findItemById("shield"), auto + 4, "Auto-shield");
            Test.assert(view.findItemById("recharge") < 0 && view.findItemById("bounce") < 0);
            Check.equal(view.items().size(), size + 4, "four rows more");
            Check.equal(view.focused(), auto, "the focus on Auto mode");
            Test.assertEqual(idsOf(view), idsFor(SettingsMenu.mainItems(true)));
            Test.assertEqual(text(itemOf(view, auto).getSubLabel()), "On");

            // Auto-shield on: its recharge and bounce below it.
            SettingsMenu.step("shield");
            var shield = view.findItemById("shield");
            Check.equal(shield, auto + 4, "Auto-shield after the other assists");
            Check.equal(view.findItemById("recharge"), shield + 1, "recharge");
            Check.equal(view.findItemById("bounce"), shield + 2, "bounce");
            Check.equal(view.focused(), shield, "the focus on Auto-shield");
            Test.assertEqual(idsOf(view), idsFor(SettingsMenu.mainItems(true)));

            // 2 s, then permanent: a permanent shield never recharges, so recharge goes, bounce stays.
            SettingsMenu.step("shield");
            Check.equal(view.findItemById("recharge"), shield + 1, "recharge with 2 s");
            SettingsMenu.step("shield");
            Test.assertMessage(view.findItemById("recharge") < 0, "recharge hidden with a permanent shield");
            Check.equal(view.findItemById("bounce"), shield + 1, "bounce with a permanent shield");
            Check.equal(view.focused(), shield, "the focus on Auto-shield");
            Test.assertEqual(idsOf(view), idsFor(SettingsMenu.mainItems(true)));
            // Off, then 1 s again: both go, and both come back.
            SettingsMenu.step("shield");
            Test.assert(view.findItemById("recharge") < 0 && view.findItemById("bounce") < 0);
            SettingsMenu.step("shield");
            Check.equal(view.findItemById("recharge"), shield + 1, "recharge back");
            Check.equal(view.findItemById("bounce"), shield + 2, "bounce back");
            Test.assertEqual(idsOf(view), idsFor(SettingsMenu.mainItems(true)));

            // Auto mode off with Auto-shield on: the four assists, recharge and bounce all go.
            SettingsMenu.step("autoMode");
            for (var i = 0; i < gone.size(); i++) {
                Test.assertMessage(view.findItemById(gone[i]) < 0, gone[i] + " hidden with Auto mode off");
            }
            Check.equal(view.items().size(), size, "as many rows as with everything off");
            Check.equal(view.focused(), auto, "the focus on Auto mode");
            Test.assertEqual(idsOf(view), idsFor(SettingsMenu.mainItems(true)));
            // And on again: Auto-shield comes back with its recharge and bounce.
            SettingsMenu.step("autoMode");
            Check.equal(view.findItemById("shield"), auto + 4, "Auto-shield back");
            Check.equal(view.findItemById("bounce"), auto + 6, "bounce back");
            Check.equal(view.items().size(), size + 6, "six rows more");

            // Tilt and tap: Thrust and Kick fires go, the mode's submenu stays in its place.
            if (Edition.hasAccelerometer()) {
                Test.assert(view.findItemById("thrust") == 2 && view.findItemById("kickTiming") == 3);
                SettingsMenu.step("steer");
                Test.assert(view.findItemById("thrust") < 0 && view.findItemById("kickTiming") < 0);
                Check.equal(view.focused(), 0, "the focus on Control mode");
                Check.equal(view.findItemById(SettingsMenu.MODE_ID), 1, "the mode's submenu in its place");
                Test.assertEqual(text(itemOf(view, 1).getLabel()), "Tilt and tap");
                Test.assertEqual(idsOf(view), idsFor(SettingsMenu.mainItems(true)));
                SettingsMenu.step("steer");
                Check.equal(view.findItemById("thrust"), 2, "Thrust back in its place");
                Check.equal(view.findItemById("kickTiming"), 3, "Kick fires back in its place");
                // Touch, next on a touch screen, keeps both: its buttons keep their layout (6.6).
                if (Edition.hasTouchScreen()) {
                    Test.assertEqual(text(itemOf(view, 0).getSubLabel()), "Touch");
                    Test.assertEqual(text(itemOf(view, 1).getLabel()), "Buttons");
                    SettingsMenu.step("steer");
                    Check.equal(view.findItemById("thrust"), 2, "Thrust in its place with buttons");
                }
                Test.assertEqual(text(itemOf(view, 0).getSubLabel()), "Buttons");
            }

            // A change from the phone: Auto mode and the shield off again.
            Properties.setValue("autoMode", 0);
            Properties.setValue("shield", 0);
            SettingsMenu.refresh();
            Test.assertEqual(idsOf(view), idsFor(main));
            Test.assertEqual(view.items().toString(), main.toString());
            Check.equal(view.items().size(), size, "as many rows as at first");
        } finally {
            SettingsMenu.open = null;
            for (var k = 0; k < keys.size(); k++) {
                Properties.setValue(keys[k], was[k]);
            }
        }
        return true;
    }

    // Select on a locked row sets out to write nothing. In Lite a write would fail by itself,
    // the property being undeclared, so it is the attempt that is watched.
    (:test)
    static function selectWritesOnlyLiveRows(logger as Test.Logger) as Boolean {
        Check.five();
        Check.touchOn();
        // A layout's button swaps with another, and the level and fire buttons with each other, so
        // all the way round one button leaves the others moved (#65, #69): they are put back at the
        // end.
        var layouts = layoutChoices();
        var tilts = [SettingsMenu.valueOfKey("tiltLevel", Edition.isPremium()),
            SettingsMenu.valueOfKey("tiltFire", Edition.isPremium())] as Array<Number>;
        for (var row = 0; row < SettingRows.KEYS.size(); row++) {
            SettingsMenu.tried = null;
            var was = SettingsMenu.valueOf(row, Edition.isPremium());
            SettingsMenu.step(SettingRows.KEYS[row]);
            // Lite's Control mode steps, onto modes it shows and never stores (#150).
            Test.assertEqual(SettingsMenu.tried != null, Edition.isPremium());
            SettingsMenu.stopShowing();
            // All the way round, so that the test leaves the settings as they were.
            if (Edition.isPremium()) {
                for (var i = 0; i < 9 && SettingsMenu.valueOf(row, true) != was; i++) {
                    SettingsMenu.step(SettingRows.KEYS[row]);
                }
                Check.equal(SettingsMenu.valueOf(row, true), was, SettingRows.KEYS[row] + " back as it was");
            }
        }
        if (Edition.isPremium()) {
            setLayoutChoices(layouts);
            Properties.setValue("tiltLevel", tilts[0]);
            Properties.setValue("tiltFire", tilts[1]);
            (Application.getApp() as App).onSettingsChanged();
        }
        return true;
    }

    // The four layouts' buttons as the menu shows them, A's four choices then B's, C's and D's.
    private static function layoutChoices() as Array<Number> {
        var all = [] as Array<Number>;
        for (var l = 0; l < Layouts.PREFIXES.size(); l++) {
            for (var b = 0; b < Layouts.BUTTONS.size(); b++) {
                all.add(SettingsMenu.valueOfKey(Layouts.PREFIXES[l] + Layouts.BUTTONS[b], Edition.isPremium()));
            }
        }
        return all;
    }

    private static function setLayoutChoices(all as Array<Number>) as Void {
        for (var i = 0; i < all.size(); i++) {
            Properties.setValue(Layouts.PREFIXES[i / 4] + Layouts.BUTTONS[i % 4], all[i]);
        }
    }

    // On the watch a button's action is picked, and the choice swaps with the button that had it, so a
    // layout gives each action to exactly one button, and one choice is a single swap whatever was
    // between the two: no other button moves (6.2, 16.3, #65, #76). The submenu's rows show both at
    // once, and its focus is on the row. In Lite nothing moves: layout A is fixed.
    (:test)
    static function aChoiceSwapsOnceWithTheButtonThatHadIt(logger as Test.Logger) as Boolean {
        Check.five();
        if (!Edition.isPremium()) {
            SettingsMenu.tried = null;
            Check.equal(SettingsMenu.choose("aUp", 3) ? 1 : 0, 0, "Lite's choice");
            Test.assert(SettingsMenu.tried == null);
            Test.assertEqual(layoutChoices().slice(0, 4).toString(), Layouts.DEFAULTS[0].toString());
            return true;
        }
        var layout = SettingsMenu.valueOfKey("layout", true);
        var was = layoutChoices();
        var view = new SettingsMenuView("Customise layout A", SettingsMenu.layoutItems(Config.LAYOUT_A));
        try {
            Layouts.reset(Config.LAYOUT_A);
            Properties.setValue("layout", Config.LAYOUT_A);
            view.refresh();
            Check.equal(view.focused(), -1, "no focus put yet");
            // From the default, UP to Fire, which DOWN has: DOWN takes UP's Turn left, and START and
            // BACK, the actions a step would have passed through, stay.
            var up = new ChoicePickerView("aUp", view);
            Test.assert(up.choose(3));
            Test.assertEqual(layoutChoices().slice(0, 4).toString(), [3, 1, 0, 2].toString());
            Check.equal(view.focused(), 0, "the focus on UP");
            var names = ["Turn left", "Turn right", "Thrust", "Fire"] as Array<String>;
            var shown = ["Fire", "Turn right", "Turn left", "Thrust"] as Array<String>;
            for (var c = 0; c < 4; c++) {
                Test.assertEqual(text(itemOf(view, c).getSubLabel()), shown[c]);
            }
            // The game plays by it at once.
            Test.assertEqual(SettingsMenu.game().cfg.buttons.toString(),
                [Input.FIRE, Input.RIGHT, Input.LEFT, Input.KICK].toString());
            // Each button to each action, from a picker of its own: a choice another has swaps the two
            // and no other, the button's own changes nothing, and the focus is on the button.
            for (var b = 0; b < 4; b++) {
                for (var n = 0; n < 4; n++) {
                    var before = layoutChoices().slice(0, 4);
                    var holder = before.indexOf(n);
                    var picker = new ChoicePickerView("a" + Layouts.BUTTONS[b], view);
                    var changed = picker.choose(n);
                    var after = layoutChoices().slice(0, 4);
                    var want = before.slice(0, null);
                    want[b] = n;
                    want[holder] = before[b];
                    Test.assertMessage(changed == (n != before[b]), "button " + b + ", choice " + n + " changed");
                    Test.assertMessage(after.toString().equals(want.toString()),
                        "button " + b + ", choice " + n + ": " + after.toString());
                    Check.equal(view.focused(), b, "the focus on the button");
                    for (var c = 0; c < 4; c++) {
                        Test.assertMessage(after.indexOf(c) >= 0, "choice " + c + " on a button");
                        Test.assertEqual(text(itemOf(view, c).getSubLabel()), names[after[c]]);
                    }
                }
            }
        } finally {
            SettingsMenu.open = null;
            setLayoutChoices(was);
            Properties.setValue("layout", layout);
            (Application.getApp() as App).onSettingsChanged();
        }
        return true;
    }

    // A picker's items (16.3, #76): every choice, in order, each with where it is now under it. For a
    // layout's button, the button that has the action, the row's own This button; for the level or
    // fire button, what the button does now, the row's own This one. Lite's values are Premium's
    // defaults, so either edition reads the same.
    (:test)
    static function aPickerShowsWhereEachChoiceIs(logger as Test.Logger) as Boolean {
        Check.five();
        var premium = Edition.isPremium();
        var was = layoutChoices();
        var tilts = [SettingsMenu.valueOfKey("tiltLevel", premium), SettingsMenu.valueOfKey("tiltFire", premium)]
            as Array<Number>;
        try {
            if (premium) {
                Layouts.reset(Config.LAYOUT_A);
                Properties.setValue("tiltLevel", 1);
                Properties.setValue("tiltFire", 2);
            }
            // Layout A as it comes: UP turns left, START right, DOWN fires, BACK kicks.
            var actions = ["Turn left", "Turn right", "Thrust", "Fire"] as Array<String>;
            pickerReads(new ChoicePickerView("aUp", null), actions,
                ["This button", "Now on START", "Now on BACK", "Now on DOWN"] as Array<String>);
            pickerReads(new ChoicePickerView("aStart", null), actions,
                ["Now on UP", "This button", "Now on BACK", "Now on DOWN"] as Array<String>);
            // Tilt and tap: START levels, DOWN fires.
            var buttons = ["UP", "START", "DOWN", "BACK"] as Array<String>;
            pickerReads(new ChoicePickerView("tiltLevel", null), buttons,
                ["Nothing", "This one", "Fire button", "Nothing"] as Array<String>);
            pickerReads(new ChoicePickerView("tiltFire", null), buttons,
                ["Nothing", "Level button", "This one", "Nothing"] as Array<String>);
        } finally {
            if (premium) {
                setLayoutChoices(was);
                Properties.setValue("tiltLevel", tilts[0]);
                Properties.setValue("tiltFire", tilts[1]);
                (Application.getApp() as App).onSettingsChanged();
            }
        }
        return true;
    }

    // A picker's items read the labels and sub-labels given, their ids the choices, and no more.
    private static function pickerReads(picker as ChoicePickerView, labels as Array<String>,
            subLabels as Array<String>) as Void {
        for (var i = 0; i < labels.size(); i++) {
            var item = picker.getItem(i) as WatchUi.MenuItem;
            Check.equal(item.getId() as Number, i, "item " + i + "'s id");
            Test.assertEqual(text(item.getLabel()), labels[i]);
            Test.assertEqual(text(item.getSubLabel()), subLabels[i]);
        }
        Test.assert(picker.getItem(labels.size()) == null);
    }

    // A picker opened and scrolled writes nothing, and a choice of the row's own writes nothing
    // either (#76).
    (:test)
    static function aPickerScrolledOrOnItsOwnChoiceChangesNothing(logger as Test.Logger) as Boolean {
        Check.five();
        if (!Edition.isPremium()) {
            return true;
        }
        var was = layoutChoices();
        var tilts = [SettingsMenu.valueOfKey("tiltLevel", true), SettingsMenu.valueOfKey("tiltFire", true)]
            as Array<Number>;
        try {
            Layouts.reset(Config.LAYOUT_A);
            Properties.setValue("tiltLevel", 1);
            Properties.setValue("tiltFire", 2);
            SettingsMenu.tried = null;
            var picker = new ChoicePickerView("aUp", null);
            for (var i = 0; i < 4; i++) {
                picker.setFocus(i);
            }
            Test.assert(SettingsMenu.tried == null);
            Test.assertEqual(layoutChoices().slice(0, 4).toString(), Layouts.DEFAULTS[0].toString());
            var down = new ChoicePickerView("aDown", null);
            Test.assert(!down.choose(3));
            var tiltFire = new ChoicePickerView("tiltFire", null);
            Test.assert(!tiltFire.choose(2));
            Test.assert(SettingsMenu.tried == null);
            Test.assertEqual(layoutChoices().slice(0, 4).toString(), Layouts.DEFAULTS[0].toString());
            Check.equal(SettingsMenu.valueOfKey("tiltLevel", true), 1, "level on START");
            Check.equal(SettingsMenu.valueOfKey("tiltFire", true), 2, "fire on DOWN");
        } finally {
            setLayoutChoices(was);
            Properties.setValue("tiltLevel", tilts[0]);
            Properties.setValue("tiltFire", tilts[1]);
            (Application.getApp() as App).onSettingsChanged();
        }
        return true;
    }

    // The picker's delegate (#76): BACK goes back and writes nothing; START on a choice applies it,
    // with the submenu's focus on the row, and goes back. Going back is stood in for, there being no
    // view to pop.
    (:test)
    static function thePickersDelegateAppliesOrGoesBack(logger as Test.Logger) as Boolean {
        Check.five();
        if (!Edition.isPremium()) {
            return true;
        }
        var was = layoutChoices();
        var view = new SettingsMenuView("Customise layout A", SettingsMenu.layoutItems(Config.LAYOUT_A));
        try {
            Layouts.reset(Config.LAYOUT_A);
            view.refresh();
            var picker = new ChoicePickerView("aUp", view);
            var delegate = new PickerDelegateStub(picker);
            SettingsMenu.tried = null;
            delegate.onBack();
            Check.equal(delegate.left, 1, "BACK goes back");
            Test.assert(SettingsMenu.tried == null);
            Test.assertEqual(layoutChoices().slice(0, 4).toString(), Layouts.DEFAULTS[0].toString());
            delegate.onSelect(picker.getItem(3) as WatchUi.MenuItem);
            Check.equal(delegate.left, 2, "START goes back");
            Test.assertEqual(layoutChoices().slice(0, 4).toString(), [3, 1, 0, 2].toString());
            Check.equal(view.focused(), 0, "the focus on UP");
            Test.assertEqual(text(itemOf(view, 0).getSubLabel()), "Fire");
            Test.assertEqual(text(itemOf(view, 2).getSubLabel()), "Turn left");
        } finally {
            setLayoutChoices(was);
            (Application.getApp() as App).onSettingsChanged();
        }
        return true;
    }

    // A change from the phone while a picker is open shows in it at once (#76): the system calls
    // onSettingsChanged, which re-labels the open picker as it does the open menu.
    (:test)
    static function anOpenPickerFollowsAChangeFromThePhone(logger as Test.Logger) as Boolean {
        Check.five();
        if (!Edition.isPremium()) {
            return true;
        }
        var was = layoutChoices();
        try {
            Layouts.reset(Config.LAYOUT_A);
            var picker = new ChoicePickerView("aUp", null);
            SettingsMenu.picker = picker;
            // On the phone: DOWN thrusts and BACK fires.
            Properties.setValue("aDown", 2);
            Properties.setValue("aBack", 3);
            (Application.getApp() as App).onSettingsChanged();
            pickerReads(picker, ["Turn left", "Turn right", "Thrust", "Fire"] as Array<String>,
                ["This button", "Now on START", "Now on DOWN", "Now on BACK"] as Array<String>);
        } finally {
            SettingsMenu.picker = null;
            setLayoutChoices(was);
            (Application.getApp() as App).onSettingsChanged();
        }
        return true;
    }

    // Only the rows whose choice takes from a sibling pick, a layout's four buttons and the level and
    // fire buttons, and only in Premium: Lite's are locked and open nothing. Every other row steps
    // on select, as before (16.3, #76).
    (:test)
    static function onlyTheButtonsRowsPick(logger as Test.Logger) as Boolean {
        Check.five();
        var picking = 0;
        for (var row = 0; row < SettingRows.KEYS.size(); row++) {
            var key = SettingRows.KEYS[row];
            var button = SettingsMenu.inLayout(key) && Layouts.BUTTONS.indexOf(key.substring(1, null) as String) >= 0;
            var want = button || key.equals("tiltLevel") || key.equals("tiltFire");
            Test.assertMessage(!SettingsMenu.picks(key, false), key + " picks in Lite");
            Test.assertMessage(SettingsMenu.picks(key, true) == want, key);
            if (want) {
                picking++;
            }
        }
        Check.equal(picking, 18, "four layouts' four buttons, the level and fire buttons");
        Test.assert(!SettingsMenu.picks(SettingsMenu.MODE_ID, true) && !SettingsMenu.picks(SettingsMenu.CUSTOMISE_ID, true));
        if (!Edition.isPremium()) {
            return true;
        }
        // Another setting still steps, and cannot be chosen.
        var headings = SettingsMenu.valueOfKey("headings", true);
        try {
            Test.assert(!SettingsMenu.choose("headings", (headings + 1) % 3));
            Check.equal(SettingsMenu.valueOfKey("headings", true), headings, "headings not chosen");
            Test.assert(SettingsMenu.step("headings"));
            Check.equal(SettingsMenu.valueOfKey("headings", true), (headings + 1) % 3, "headings stepped");
        } finally {
            Properties.setValue("headings", headings);
            (Application.getApp() as App).onSettingsChanged();
        }
        return true;
    }

    (:test)
    static function everySettingHasItsDefaultAmongItsValues(logger as Test.Logger) as Boolean {
        Check.five();
        Check.equal(SettingRows.DEFAULTS.size(), SettingRows.KEYS.size(), "defaults");
        for (var row = 0; row < SettingRows.KEYS.size(); row++) {
            Test.assert(SettingRows.DEFAULTS[row] < SettingRows.valuesOf(row).size());
        }
        return true;
    }

    // A label or a resource, as the watch shows it.
    private static function text(label as Object?) as String {
        if (label instanceof String) {
            return label as String;
        }
        return Application.loadResource(label as ResourceId) as String;
    }

    private static function itemOf(view as SettingsMenuView, i as Number) as WatchUi.MenuItem {
        return view.getItem(i) as WatchUi.MenuItem;
    }

    // The watch's menu (16.3): Control mode first, then the mode's submenu, the other settings,
    // Reset best score last, and no About (#67); Buttons holds the layout and Customise layout <current>, which holds the four buttons and
    // Reset to defaults; the layouts' resets are the phone's alone. Lite shows the same, locked, its
    // own way in buttons mode.
    (:test)
    static function theMenusTree(logger as Test.Logger) as Boolean {
        Check.five();
        var premium = Edition.isPremium();
        var main = SettingsMenu.mainItems(false);
        var at = Edition.hasAccelerometer() ? 1 : 0;
        if (at == 1) {
            Check.equal(main[0], SettingRows.indexOf("steer"), "Control mode first");
        }
        Check.equal(main[at], SettingsMenu.MODE, "the mode's submenu next");
        Check.equal(main[at + 1], SettingRows.indexOf("thrust"), "then the rest");
        Check.equal(main[main.size() - 1], SettingsMenu.RESET_BEST, "Reset best score last");
        for (var i = 0; i < main.size(); i++) {
            if (main[i] >= 0) {
                Test.assertMessage(!SettingsMenu.inSubmenu(SettingRows.KEYS[main[i]]), SettingRows.KEYS[main[i]]);
            }
        }
        // Each layout's buttons and reset, the layout, nose up and the tilt buttons are in submenus or
        // the phone's; Lite hides the shield's recharge and bounce.
        Check.equal(main.size(), SettingRows.KEYS.size() - 24 + 2 - (1 - at) * 2 - 2, "every other row");
        // In either edition, a row shows in the main list when it is in no submenu and can act.
        var mains = [false, premium] as Array<Boolean>;
        for (var e = 0; e < mains.size(); e++) {
            var list = SettingsMenu.mainItems(mains[e]);
            for (var row = 0; row < SettingRows.KEYS.size(); row++) {
                var key = SettingRows.KEYS[row];
                Test.assertMessage((list.indexOf(row) >= 0) == (!SettingsMenu.inSubmenu(key) && SettingsMenu.shown(key, mains[e])), key);
            }
        }
        Test.assertEqual(SettingsMenu.modeItems(false).toString(),
            [SettingRows.indexOf("layout"), SettingsMenu.CUSTOMISE].toString());
        var b = SettingsMenu.layoutItems(Config.LAYOUT_B);
        Test.assertEqual(b.toString(), [SettingRows.indexOf("bUp"), SettingRows.indexOf("bStart"),
            SettingRows.indexOf("bDown"), SettingRows.indexOf("bBack"), SettingsMenu.RESET - 1].toString());
        Test.assertEqual(SettingsMenu.itemFor(SettingsMenu.RESET - 1, premium).getId() as String, "bReset");
        Test.assertEqual(text(SettingsMenu.labelOf(SettingsMenu.RESET - 1, premium)), "Reset to defaults");
        var d = SettingsMenu.layoutItems(Config.LAYOUT_D);
        Test.assertEqual(d.toString(), [SettingRows.indexOf("dUp"), SettingRows.indexOf("dStart"),
            SettingRows.indexOf("dDown"), SettingRows.indexOf("dBack"), SettingsMenu.RESET - 3].toString());
        Test.assertEqual(SettingsMenu.itemFor(SettingsMenu.RESET - 3, premium).getId() as String, "dReset");
        Test.assertEqual(text(SettingsMenu.nameOf(SettingRows.indexOf("dUp"))), "UP");
        Test.assertEqual(SettingRows.valuesOf(SettingRows.indexOf("layout")).size(), 4);
        Test.assertEqual(text(SettingsMenu.itemFor(SettingsMenu.RESET, false).getSubLabel()), "Premium");
        Test.assertEqual(text(SettingsMenu.nameOf(SettingRows.indexOf("bStart"))), "START");
        Test.assertEqual(text(SettingsMenu.nameOf(SettingRows.indexOf("noseUp"))), "Nose up");
        Test.assertEqual(text(SettingsMenu.nameOf(SettingRows.indexOf("tiltLevel"))), "Level button");
        Test.assertEqual(text(SettingsMenu.nameOf(SettingRows.indexOf("tiltFire"))), "Fire button");
        Test.assertEqual(text(SettingsMenu.nameOf(SettingRows.indexOf("layout"))), "Button layout");
        // Lite: buttons mode and layout A, fixed.
        Test.assertEqual(text(SettingsMenu.labelOf(SettingsMenu.MODE, false)), "Buttons");
        Test.assertEqual(text(SettingsMenu.labelOf(SettingsMenu.CUSTOMISE, false)), "Customise layout A");
        return true;
    }

    // Control mode offers Touch only on a touch screen and tilt and tap only with the accelerometer
    // (6.6, 3.1); in Touch mode no row hides that buttons mode shows, the buttons keeping their layout,
    // and the tilt rows are in no submenu. Lite shows the row locked at Buttons, and three values.
    (:test)
    static function theTouchModesRows(logger as Test.Logger) as Boolean {
        Check.five();
        Check.touchOn();
        var row = SettingRows.indexOf("steer");
        Check.equal(SettingRows.valuesOf(row).size(), 3, "three control modes");
        Test.assertEqual(SettingsMenu.subLabel(row, SettingsMenu.valueOf(row, false), false), "Buttons");
        var choices = SettingsMenu.choicesOf(row, true);
        Test.assertEqual(choices.indexOf(1) >= 0, Edition.hasAccelerometer());
        Test.assertEqual(choices.indexOf(2) >= 0, Edition.hasTouchScreen());
        // On a watch without what a mode needs, the row reads the mode the game plays, Buttons.
        Check.equal(SettingsMenu.playedMode(2, true, false, false), 0, "Touch without a touch screen");
        Check.equal(SettingsMenu.playedMode(1, false, true, false), 0, "tilt without the accelerometer");
        Check.equal(SettingsMenu.playedMode(2, false, true, false), 2, "Touch with a touch screen");
        Check.equal(SettingsMenu.playedMode(1, true, false, false), 1, "tilt with the accelerometer");
        Check.equal(SettingsMenu.playedMode(0, false, false, false), 0, "buttons");
        // A two-button watch has no buttons mode: it plays Touch for it, and for tilt and tap without
        // the accelerometer (#44).
        Check.equal(SettingsMenu.playedMode(0, true, true, true), 2, "buttons on two buttons");
        Check.equal(SettingsMenu.playedMode(1, false, true, true), 2, "tilt without the accelerometer, two buttons");
        Check.equal(SettingsMenu.playedMode(1, true, true, true), 1, "tilt on two buttons");
        Check.equal(SettingsMenu.playedMode(2, true, true, true), 2, "Touch on two buttons");
        if (!Edition.isPremium() || !Edition.hasTouchScreen()) {
            return true;
        }
        var steer = SettingsMenu.valueOfKey("steer", true);
        try {
            Properties.setValue("steer", 0);
            var buttons = SettingsMenu.mainItems(true).toString();
            Properties.setValue("steer", 2);
            Check.equal(SettingsMenu.valueOfKey("steer", true), 2, "Touch");
            Test.assert(!SettingsMenu.tiltMode(true));
            Test.assertEqual(SettingsMenu.mainItems(true).toString(), buttons);
            Test.assertEqual(SettingsMenu.modeItems(true).toString(),
                [SettingRows.indexOf("layout"), SettingsMenu.CUSTOMISE].toString());
            Test.assertEqual(text(SettingsMenu.labelOf(SettingsMenu.MODE, true)), "Buttons");
            // Select steps from Touch back to Buttons.
            SettingsMenu.step("steer");
            Check.equal(SettingsMenu.valueOfKey("steer", true), 0, "after Touch");
        } finally {
            Properties.setValue("steer", steer);
        }
        return true;
    }

    // With the watch's touch turned off (#148), Control mode offers Tilt and tap and Touch still,
    // wherever the watch has a touch screen, as Tilt and press and Touch (disabled), and so does tilt
    // and tap's submenu's name; Buttons keeps its name. On a watch without a touch screen nothing is
    // marked, and Touch is not offered, whatever the touch events say.
    (:test)
    static function touchTurnedOffKeepsBothModesMarked(logger as Test.Logger) as Boolean {
        Check.five();
        var row = SettingRows.indexOf("steer");
        var steer = PropertyUtils.getChoice("steer", SettingRows.defaultOf("steer"), 3);
        try {
            Check.touch(true, true);
            Test.assert(Touch.disabled());
            Test.assertEqual(SettingsMenu.subLabel(row, 0, true), "Buttons");
            Test.assertEqual(SettingsMenu.subLabel(row, 1, true), "Tilt and press");
            Test.assertEqual(SettingsMenu.subLabel(row, 2, true), "Touch (disabled)");
            // Lite's row is Buttons, its own, unmarked; its others are Premium's, never disabled (#150).
            Test.assertEqual(SettingsMenu.subLabel(row, SettingsMenu.valueOf(row, false), false), "Buttons");
            Test.assertEqual(SettingsMenu.subLabel(row, 1, false), "Tilt and tap · Premium");
            Test.assertEqual(SettingsMenu.subLabel(row, 2, false), "Touch · Premium");
            if (Edition.isPremium()) {
                var choices = SettingsMenu.choicesOf(row, true);
                Test.assert(choices.indexOf(2) >= 0);
                Test.assertEqual(choices.indexOf(1) >= 0, Edition.hasAccelerometer());
                Properties.setValue("steer", 2);
                Check.equal(SettingsMenu.valueOfKey("steer", true), 2, "Touch reads Touch with touch off");
                if (Edition.hasAccelerometer()) {
                    Properties.setValue("steer", 1);
                    Test.assertEqual(text(SettingsMenu.labelOf(SettingsMenu.MODE, true)), "Tilt and press");
                    var view = new SettingsMenuView("Settings", null);
                    Test.assertEqual(text(itemOf(view, 0).getSubLabel()), "Tilt and press");
                    Test.assertEqual(text(itemOf(view, 1).getLabel()), "Tilt and press");
                    // Select steps on to Touch, shown marked and not taken (#150).
                    SettingsMenu.step("steer");
                    Check.equal(SettingsMenu.valueOfKey("steer", true), 1, "Touch not taken");
                    Test.assertEqual(SettingsMenu.subLabel(row, SettingsMenu.shownValueOf(row, true), true),
                        "Touch (disabled)");
                    SettingsMenu.stopShowing();
                }
            }
            // Touch on again: the names the phone has.
            Check.touch(true, false);
            Test.assert(!Touch.disabled());
            Test.assertEqual(SettingsMenu.subLabel(row, 1, true), "Tilt and tap");
            Test.assertEqual(SettingsMenu.subLabel(row, 2, true), "Touch");
            // The six products without a touch screen: nothing marked, whatever the touch events say,
            // and no Touch in Premium; tilt and tap as before.
            Check.touch(false, true);
            Test.assert(!Touch.disabled());
            Test.assertEqual(SettingsMenu.subLabel(row, 1, true), "Tilt and tap");
            if (Edition.isPremium()) {
                Test.assert(!Edition.hasTouchScreen());
                var choices = SettingsMenu.choicesOf(row, true);
                Test.assert(choices.indexOf(2) < 0);
                Test.assertEqual(choices.indexOf(1) >= 0, Edition.hasAccelerometer());
                Properties.setValue("steer", 2);
                Check.equal(SettingsMenu.valueOfKey("steer", true), 0, "Touch reads Buttons without a touch screen");
            }
        } finally {
            Check.touchOn();
            if (Edition.isPremium()) {
                Properties.setValue("steer", steer);
            }
        }
        return true;
    }

    // Select on Control mode as the watch's delegate takes it, on the main list as it shows (#150).
    private static function selectMode(view as SettingsMenuView) as Void {
        var at = view.findItemById("steer");
        Test.assertMessage(at >= 0, "Control mode in the list");
        new SettingsMenuDelegate(view).onSelect(view.getItem(at) as WatchUi.MenuItem);
    }

    // Control mode's row's text.
    private static function modeRow(view as SettingsMenuView) as String {
        return text(itemOf(view, view.findItemById("steer")).getSubLabel());
    }

    // The steps' texts in turn, each after a select, the row shown and nothing stored.
    private static function stepsRead(view as SettingsMenuView, rows as Array<String>) as Void {
        for (var i = 0; i < rows.size(); i++) {
            selectMode(view);
            Test.assertEqual(modeRow(view), rows[i]);
        }
    }

    // The development build at Lite, for a test of Lite's: whether it switched, to be put back.
    private static function devAtLite() as Boolean {
        if (!Edition.isPremium() || Edition.label().find("DEV") != 0) {
            return false;
        }
        Properties.setValue("devPremium", 0);
        return true;
    }

    // Lite's Control mode steps (#150): through every mode the watch can play, the ones only Premium
    // plays shown marked Premium, in Lite's locked words, for SHOW_MS, its own unmarked; it stores
    // nothing, the development build at Lite keeping a Premium setting stored before as it was. A
    // select while one shows steps on from it; the time up, or the menu left, the row reads Lite's
    // own again. Never disabled, touch off or not.
    (:test)
    static function liteStepsControlModeAndStoresNothing(logger as Test.Logger) as Boolean {
        Check.five();
        var dev = devAtLite();
        if (Edition.isPremium()) {
            return true;
        }
        var stored = dev ? PropertyUtils.getChoice("steer", SettingRows.defaultOf("steer"), 3) : 0;
        var view = new SettingsMenuView("Settings", null);
        try {
            if (dev) {
                Properties.setValue("steer", 1);
            }
            Check.touch(true, false);
            SettingsMenu.open = view;
            view.refresh();
            SettingsMenu.tried = null;
            Test.assertEqual(modeRow(view), "Buttons");
            stepsRead(view, ["Tilt and tap · Premium", "Touch · Premium", "Buttons", "Tilt and tap · Premium"]
                as Array<String>);
            Check.equal(SettingsMenu.showing as Number, 1, "Tilt and tap shown");
            // The three seconds up: the timer's callback.
            SettingsMenu.revert();
            Test.assertEqual(modeRow(view), "Buttons");
            Test.assert(SettingsMenu.showing == null);
            // The menu left while one shows: back at once.
            selectMode(view);
            view.onHide();
            Test.assert(SettingsMenu.showing == null);
            SettingsMenu.open = view;
            view.refresh();
            Test.assertEqual(modeRow(view), "Buttons");
            // A callback after the menu went touches nothing.
            SettingsMenu.open = null;
            SettingsMenu.revert();
            Test.assert(SettingsMenu.tried == null);
            if (dev) {
                Check.equal(PropertyUtils.getChoice("steer", 0, 3), 1, "the Premium setting as it was");
            }
            // Two buttons, touch off: Touch is Lite's own, unmarked, never disabled.
            TwoButtonTest.two(false);
            Check.touch(true, true);
            SettingsMenu.open = view;
            view.refresh();
            Test.assertEqual(modeRow(view), "Touch");
            stepsRead(view, ["Tilt and tap · Premium", "Touch"] as Array<String>);
            // No touch screen: no Touch.
            Check.five();
            Check.touch(false, false);
            view.refresh();
            Test.assertEqual(modeRow(view), "Buttons");
            stepsRead(view, ["Tilt and tap · Premium", "Buttons"] as Array<String>);
            Test.assert(SettingsMenu.tried == null);
        } finally {
            SettingsMenu.stopShowing();
            SettingsMenu.open = null;
            TwoButtonTest.own();
            Check.touchOn();
            if (dev) {
                Properties.setValue("steer", stored);
                Properties.setValue("devPremium", 1);
            }
        }
        return true;
    }

    // Premium's Control mode steps (#150): every mode the watch can play taken and stored, but Touch
    // with the watch's touch off, which shows as Touch (disabled) for SHOW_MS, stored never, a select
    // meanwhile stepping on from it; Tilt and press, tilt and tap with touch off, is taken. A Touch
    // stored on the phone with touch off reads Touch (disabled), and steps on. A mode stored adds or
    // removes the rows it governs; one shown does not.
    (:test)
    static function premiumStepsControlModeTakingWhatItPlays(logger as Test.Logger) as Boolean {
        Check.five();
        if (!Edition.isPremium() || !Edition.hasAccelerometer()) {
            return true;
        }
        var steer = PropertyUtils.getChoice("steer", SettingRows.defaultOf("steer"), 3);
        var view = new SettingsMenuView("Settings", null);
        try {
            Properties.setValue("steer", 0);
            Check.touch(true, false);
            SettingsMenu.open = view;
            view.refresh();
            Test.assert(view.findItemById("thrust") >= 0);
            selectMode(view);
            Check.equal(SettingsMenu.valueOfKey("steer", true), 1, "Tilt and tap stored");
            Test.assertEqual(modeRow(view), "Tilt and tap");
            Test.assert(view.findItemById("thrust") < 0 && view.findItemById("kickTiming") < 0);
            selectMode(view);
            Check.equal(SettingsMenu.valueOfKey("steer", true), 2, "Touch stored");
            Test.assertEqual(modeRow(view), "Touch");
            Test.assert(view.findItemById("thrust") >= 0);
            selectMode(view);
            Check.equal(SettingsMenu.valueOfKey("steer", true), 0, "Buttons stored");
            // Touch off.
            Check.touch(true, true);
            view.refresh();
            selectMode(view);
            Check.equal(SettingsMenu.valueOfKey("steer", true), 1, "Tilt and press stored");
            Test.assertEqual(modeRow(view), "Tilt and press");
            selectMode(view);
            Test.assertEqual(modeRow(view), "Touch (disabled)");
            Check.equal(SettingsMenu.valueOfKey("steer", true), 1, "Touch not stored");
            Test.assert(view.findItemById("thrust") < 0);
            SettingsMenu.revert();
            Test.assertEqual(modeRow(view), "Tilt and press");
            selectMode(view);
            selectMode(view);
            Check.equal(SettingsMenu.valueOfKey("steer", true), 0, "on from the shown Touch: Buttons stored");
            Test.assertEqual(modeRow(view), "Buttons");
            Test.assert(SettingsMenu.showing == null);
            selectMode(view);
            selectMode(view);
            view.onHide();
            Test.assert(SettingsMenu.showing == null);
            Check.equal(SettingsMenu.valueOfKey("steer", true), 1, "leaving stores nothing");
            // Touch set on the phone with touch off: kept, read Touch (disabled), and steps on.
            Properties.setValue("steer", 2);
            SettingsMenu.open = view;
            view.refresh();
            Test.assertEqual(modeRow(view), "Touch (disabled)");
            selectMode(view);
            Check.equal(SettingsMenu.valueOfKey("steer", true), 0, "Buttons after it");
            // Two buttons, touch off: Tilt and press and a shown Touch, no Buttons.
            TwoButtonTest.two(false);
            Properties.setValue("steer", 1);
            view.refresh();
            Test.assertEqual(modeRow(view), "Tilt and press");
            selectMode(view);
            Test.assertEqual(modeRow(view), "Touch (disabled)");
            selectMode(view);
            Test.assertEqual(modeRow(view), "Tilt and press");
            Check.equal(SettingsMenu.valueOfKey("steer", true), 1, "Tilt and press kept");
            // No touch screen: Buttons and Tilt and tap, nothing marked.
            Check.five();
            Check.touch(false, true);
            Properties.setValue("steer", 0);
            view.refresh();
            stepsRead(view, ["Tilt and tap", "Buttons"] as Array<String>);
            Check.equal(SettingsMenu.valueOfKey("steer", true), 0, "Buttons stored");
        } finally {
            SettingsMenu.stopShowing();
            SettingsMenu.open = null;
            TwoButtonTest.own();
            Check.touchOn();
            Properties.setValue("steer", steer);
            (Application.getApp() as App).onSettingsChanged();
        }
        return true;
    }

    // The watch's touch turned on or off while the app runs (#152): Control mode's step goes by it as
    // it is at the step, and the names follow, a Touch taken once touch is on and only shown while it
    // is off; the menu opened again reads it too. In Lite, whose names never say disabled, nothing
    // changes.
    (:test)
    static function controlModeFollowsTheWatchsTouchWhileTheAppRuns(logger as Test.Logger) as Boolean {
        Check.five();
        if (!Edition.isPremium() || !Edition.hasAccelerometer()) {
            return true;
        }
        var steer = PropertyUtils.getChoice("steer", SettingRows.defaultOf("steer"), 3);
        var view = new SettingsMenuView("Settings", null);
        try {
            Properties.setValue("steer", 1);
            Check.touch(true, true);
            SettingsMenu.open = view;
            view.refresh();
            Test.assertEqual(modeRow(view), "Tilt and press");
            // Turned on by the hot key: the step takes Touch.
            Touch.screenReading = true;
            selectMode(view);
            Check.equal(SettingsMenu.valueOfKey("steer", true), 2, "Touch taken once touch is on");
            Test.assertEqual(modeRow(view), "Touch");
            // Off again: the step goes on to Buttons, then Tilt and press, and Touch only shows.
            Touch.screenReading = false;
            selectMode(view);
            Check.equal(SettingsMenu.valueOfKey("steer", true), 0, "Buttons");
            selectMode(view);
            Test.assertEqual(modeRow(view), "Tilt and press");
            Test.assertEqual(text(itemOf(view, view.findItemById(SettingsMenu.MODE_ID)).getLabel()),
                "Tilt and press");
            selectMode(view);
            Test.assertEqual(modeRow(view), "Touch (disabled)");
            Check.equal(SettingsMenu.valueOfKey("steer", true), 1, "Touch not stored while off");
            SettingsMenu.stopShowing();
            // On again, and the menu opened again: named for it.
            Touch.screenReading = true;
            var again = SettingsMenu.build();
            Test.assertEqual(modeRow(again), "Tilt and tap");
            Test.assertEqual(text(itemOf(again, again.findItemById(SettingsMenu.MODE_ID)).getLabel()),
                "Tilt and tap");
        } finally {
            SettingsMenu.stopShowing();
            SettingsMenu.open = null;
            Check.touchOn();
            Properties.setValue("steer", steer);
            (Application.getApp() as App).onSettingsChanged();
        }
        return true;
    }

    // Tilt and tap's submenu, open over the list, is titled with the mode's name as the watch's touch
    // reads when it shows again (Codex on #153): Tilt and press with touch off, Tilt and tap with it
    // on, the same submenu either way, and only while the mode is tilt and tap (#153's review). The
    // buttons' submenu keeps its title.
    (:test)
    static function theTiltSubmenusTitleFollowsTheWatchsTouch(logger as Test.Logger) as Boolean {
        Check.five();
        if (!Edition.isPremium() || !Edition.hasAccelerometer()) {
            return true;
        }
        var steer = PropertyUtils.getChoice("steer", SettingRows.defaultOf("steer"), 3);
        var view = new SettingsMenuView("Settings", null);
        try {
            // The shows start the menu's poll: its timer stood in for, so that none runs on.
            polled();
            Properties.setValue("steer", 1);
            Check.touch(true, true);
            SettingsMenu.open = view;
            view.refresh();
            var delegate = new MenuDelegateStub(view);
            delegate.onSelect(itemOf(view, view.findItemById(SettingsMenu.MODE_ID)));
            var tilt = delegate.pushed as SettingsMenuView;
            Test.assertEqual(text(tilt.title()), "Tilt and press");
            var rows = idsOf(tilt);
            // Turned on with the submenu open: named for it as it shows again.
            Touch.screenReading = true;
            tilt.onShow();
            Test.assertEqual(text(tilt.title()), "Tilt and tap");
            Test.assertEqual(idsOf(tilt), rows);
            // And off again.
            Touch.screenReading = false;
            tilt.onShow();
            Test.assertEqual(text(tilt.title()), "Tilt and press");
            Test.assertEqual(idsOf(tilt), rows);
            // Buttons set on the phone while it is open: its title, as its rows, stays tilt's.
            Properties.setValue("steer", 0);
            Touch.screenReading = true;
            tilt.onShow();
            Test.assertEqual(text(tilt.title()), "Tilt and press");
            // The buttons' submenu is no mode's name.
            Properties.setValue("steer", 0);
            SettingsMenu.open = view;
            view.refresh();
            delegate.onSelect(itemOf(view, view.findItemById(SettingsMenu.MODE_ID)));
            var buttons = delegate.pushed as SettingsMenuView;
            Touch.screenReading = true;
            buttons.onShow();
            Test.assertEqual(text(buttons.title()), "Buttons");
        } finally {
            unpolled();
            SettingsMenu.stopShowing();
            SettingsMenu.open = null;
            Check.touchOn();
            Properties.setValue("steer", steer);
            (Application.getApp() as App).onSettingsChanged();
        }
        return true;
    }

    // The menu's poll timer stood in for (#154): its starts and stops recorded, its callback kept, no
    // timer of the watch's started; and nothing left of it after.
    private static function polled() as Void {
        MenuPollTimer.calls = [] as Array<String>;
        MenuPollTimer.callback = null;
        SettingsMenu.pollTimer = null;
        SettingsMenu.pollFor = null;
        Touch.switchedAt = null;
    }

    private static function unpolled() as Void {
        MenuPollTimer.calls = null;
        MenuPollTimer.callback = null;
        SettingsMenu.pollTimer = null;
        SettingsMenu.pollFor = null;
    }

    // The watch's touch switched with the menu open (#154): the next poll names the modes for it, both
    // ways, and draws the menu again; a poll that finds nothing changed draws nothing. A mode shown for
    // three seconds is left alone, and its revert names the row by the new reading.
    (:test)
    static function aSwitchWithTheMenuOpenShowsAtTheNextPoll(logger as Test.Logger) as Boolean {
        Check.five();
        if (!Edition.isPremium() || !Edition.hasAccelerometer()) {
            return true;
        }
        var steer = PropertyUtils.getChoice("steer", SettingRows.defaultOf("steer"), 3);
        var view = new SettingsMenuView("Settings", null);
        try {
            polled();
            ModeShowTimer.calls = [] as Array<String>;
            SettingsMenu.showTimer = null;
            Properties.setValue("steer", 2);
            Check.touch(true, false);
            SettingsMenu.open = view;
            view.refresh();
            Test.assertEqual(modeRow(view), "Touch");
            var redraws = SettingsMenu.redraws;
            Test.assert(!SettingsMenu.poll());
            Check.equal(SettingsMenu.redraws, redraws, "nothing changed, nothing drawn");
            // A poll whose reading declines leaves the menu as it is: in the settle after the game's
            // own switch, and while the game has touch otherwise than the player left it.
            Touch.screenReading = false;
            Touch.switchedAt = System.getTimer();
            Test.assert(!SettingsMenu.poll());
            Test.assertEqual(modeRow(view), "Touch");
            Touch.switchedAt = null;
            Touch.on = false;
            Test.assert(!SettingsMenu.poll());
            Test.assertEqual(modeRow(view), "Touch");
            Touch.on = true;
            Check.equal(SettingsMenu.redraws, redraws, "declined, nothing drawn");
            Touch.screenReading = true;
            // Off by LIGHT + BACK, the menu open.
            Touch.screenReading = false;
            Test.assert(SettingsMenu.poll());
            Test.assertEqual(modeRow(view), "Touch (disabled)");
            Check.equal(SettingsMenu.redraws, redraws + 1, "drawn again");
            // On again.
            Touch.screenReading = true;
            Test.assert(SettingsMenu.poll());
            Test.assertEqual(modeRow(view), "Touch");
            // Tilt and tap's name too, in the mode's submenu row.
            Properties.setValue("steer", 1);
            view.refresh();
            Touch.screenReading = false;
            SettingsMenu.poll();
            Test.assertEqual(modeRow(view), "Tilt and press");
            Test.assertEqual(text(itemOf(view, view.findItemById(SettingsMenu.MODE_ID)).getLabel()),
                "Tilt and press");
            // A mode shown: left alone, and its revert names the row by the new reading.
            selectMode(view);
            Test.assertEqual(modeRow(view), "Touch (disabled)");
            Touch.screenReading = true;
            Test.assert(!SettingsMenu.poll());
            Test.assertEqual(modeRow(view), "Touch (disabled)");
            Test.assert(SettingsMenu.showing != null);
            SettingsMenu.revert();
            Test.assertEqual(modeRow(view), "Tilt and tap");
            // The menu gone: a late callback touches nothing.
            SettingsMenu.open = null;
            Touch.screenReading = false;
            Test.assert(!SettingsMenu.poll());
        } finally {
            unpolled();
            SettingsMenu.stopShowing();
            ModeShowTimer.calls = null;
            ModeShowTimer.callback = null;
            SettingsMenu.showTimer = null;
            SettingsMenu.open = null;
            Check.touchOn();
            Properties.setValue("steer", steer);
            (Application.getApp() as App).onSettingsChanged();
        }
        return true;
    }

    // The menu's poll runs while a menu shows (#154): started as one shows, a second a repeating
    // timer, the one timer there is, stopped as it hides; its callback polls. A submenu taking over,
    // in either order of the list's hiding and its showing, is the open menu and keeps the poll, which
    // then retitles it (#155's review). None on a product without a touch screen, and none in Lite,
    // whose names never depend on touch.
    (:test)
    static function theMenusPollRunsWhileItShows(logger as Test.Logger) as Boolean {
        Check.five();
        var premium = Edition.isPremium();
        var steer = premium ? PropertyUtils.getChoice("steer", SettingRows.defaultOf("steer"), 3) : 0;
        var view = new SettingsMenuView("Settings", null);
        try {
            polled();
            Check.touch(true, false);
            if (!premium) {
                view.onShow();
                Check.equal((MenuPollTimer.calls as Array<String>).size(), 0, "no poll in Lite");
                view.onHide();
                return true;
            }
            if (!Edition.hasAccelerometer()) {
                return true;
            }
            Properties.setValue("steer", 1);
            view.onShow();
            var calls = MenuPollTimer.calls as Array<String>;
            Test.assertEqual(calls.toString(), ["stop", "start 1000 repeat"].toString());
            var timer = SettingsMenu.pollTimer;
            Test.assert(timer != null);
            Test.assert(MenuPollTimer.callback != null);
            // The callback polls, nothing changed.
            (MenuPollTimer.callback as Method() as Void).invoke();
            view.onHide();
            Test.assertEqual(calls.toString(), ["stop", "start 1000 repeat", "stop"].toString());
            // Shown again: the same timer.
            view.onShow();
            Test.assert(SettingsMenu.pollTimer == timer);
            // Tilt and tap's submenu over it, the list hiding first, as the watch does: the submenu
            // is the open menu, polled, and retitled as touch goes off.
            var sub = new SettingsMenuView("Tilt and tap", SettingsMenu.modeItems(true));
            sub.tiltTitled();
            view.onHide();
            sub.onShow();
            Test.assert(SettingsMenu.open == sub);
            Test.assertEqual(text(sub.title()), "Tilt and tap");
            Touch.screenReading = false;
            Test.assert(SettingsMenu.poll());
            Test.assertEqual(text(sub.title()), "Tilt and press");
            sub.onHide();
            Test.assertEqual(calls[calls.size() - 1], "stop");
            // The other order, the submenu shown before the list hides: the list's hiding leaves the
            // submenu open and polled.
            view.onShow();
            var other = new SettingsMenuView("Tilt and tap", SettingsMenu.modeItems(true));
            other.tiltTitled();
            other.onShow();
            Test.assertEqual(text(other.title()), "Tilt and press");
            var at = calls.size();
            view.onHide();
            Check.equal(calls.size(), at, "nothing stopped for the list");
            Test.assert(SettingsMenu.open == other);
            Touch.screenReading = true;
            Test.assert(SettingsMenu.poll());
            Test.assertEqual(text(other.title()), "Tilt and tap");
            other.onHide();
            Test.assert(SettingsMenu.open == null);
            Test.assertEqual(calls[calls.size() - 1], "stop");
            Test.assert(SettingsMenu.pollTimer == timer);
            // No touch screen: no poll.
            Check.touch(false, false);
            at = calls.size();
            view.onShow();
            Check.equal(calls.size(), at, "no timer without a touch screen");
            view.onHide();
            Check.equal(calls.size(), at, "nothing to stop");
        } finally {
            unpolled();
            SettingsMenu.stopShowing();
            SettingsMenu.open = null;
            Check.touchOn();
            if (premium) {
                Properties.setValue("steer", steer);
                (Application.getApp() as App).onSettingsChanged();
            }
        }
        return true;
    }

    // The last calls the timer stand-in recorded, as text.
    private static function lastCalls(n as Number) as String {
        var calls = ModeShowTimer.calls as Array<String>;
        return calls.slice(calls.size() - n, null).toString();
    }

    // Control mode's one timer (#150), its watch's calls recorded: a shown step starts it once for
    // 3000 ms, stopping it first; a later shown step stops and starts the same one again; its
    // callback, through ModeShowEnd.fire, puts the row back; it stops as the list hides and as a
    // submenu covers it; and a callback after the menu went touches nothing.
    (:test)
    static function controlModesTimerIsOneAndStopsAsTheMenuGoes(logger as Test.Logger) as Boolean {
        Check.five();
        var premium = Edition.isPremium();
        if (premium && !Edition.hasAccelerometer()) {
            return true;
        }
        var steer = premium ? PropertyUtils.getChoice("steer", SettingRows.defaultOf("steer"), 3) : 0;
        var view = new SettingsMenuView("Settings", null);
        try {
            Check.touch(true, true);
            if (premium) {
                // Tilt and press stored, so that the next step shows Touch (disabled).
                Properties.setValue("steer", 1);
            }
            var own = premium ? "Tilt and press" : "Buttons";
            ModeShowTimer.calls = [] as Array<String>;
            ModeShowTimer.callback = null;
            SettingsMenu.showTimer = null;
            SettingsMenu.open = view;
            view.refresh();
            Test.assertEqual(modeRow(view), own);
            selectMode(view);
            Test.assert(SettingsMenu.showing != null);
            Test.assertEqual((ModeShowTimer.calls as Array<String>).toString(), ["stop", "start 3000 once"].toString());
            var timer = SettingsMenu.showTimer;
            Test.assert(timer != null);
            // On to the next shown step: the same timer, stopped and started again.
            selectMode(view);
            for (var i = 0; i < 3 && SettingsMenu.showing == null; i++) {
                selectMode(view);
            }
            Test.assert(SettingsMenu.showing != null);
            Test.assert(SettingsMenu.showTimer == timer);
            Test.assertEqual(lastCalls(2), ["stop", "start 3000 once"].toString());
            // The time up: the callback the timer was given puts the row back.
            var redraws = SettingsMenu.redraws;
            (ModeShowTimer.callback as Method() as Void).invoke();
            Test.assert(SettingsMenu.showing == null);
            Check.equal(SettingsMenu.redraws, redraws + 1, "the menu drawn again");
            Test.assertEqual(modeRow(view), SettingsMenu.subLabel(SettingRows.indexOf("steer"),
                SettingsMenu.valueOf(SettingRows.indexOf("steer"), premium), premium));
            Test.assertEqual(lastCalls(1), ["stop"].toString());
            // The list hidden while a mode shows: the timer stops.
            while (SettingsMenu.showing == null) {
                selectMode(view);
            }
            var calls = (ModeShowTimer.calls as Array<String>).size();
            view.onHide();
            Test.assert(SettingsMenu.showing == null);
            Check.equal((ModeShowTimer.calls as Array<String>).size(), calls + 1, "one call on hiding");
            Test.assertEqual(lastCalls(1), ["stop"].toString());
            // A submenu over the list while a mode shows: the timer stops before it is pushed.
            SettingsMenu.open = view;
            view.refresh();
            while (SettingsMenu.showing == null) {
                selectMode(view);
            }
            var delegate = new MenuDelegateStub(view);
            delegate.onSelect(view.getItem(view.findItemById(SettingsMenu.MODE_ID)) as WatchUi.MenuItem);
            Check.equal(delegate.covered, 1, "the submenu pushed");
            Test.assert(SettingsMenu.showing == null);
            Test.assertEqual(lastCalls(1), ["stop"].toString());
            // The menu gone: a late callback touches nothing.
            view.onHide();
            var stored = SettingsMenu.valueOf(SettingRows.indexOf("steer"), premium);
            SettingsMenu.tried = null;
            redraws = SettingsMenu.redraws;
            (ModeShowTimer.callback as Method() as Void).invoke();
            Test.assert(SettingsMenu.showing == null && SettingsMenu.open == null);
            Check.equal(SettingsMenu.redraws, redraws, "nothing drawn");
            Check.equal(SettingsMenu.valueOf(SettingRows.indexOf("steer"), premium), stored, "nothing stored");
            Test.assert(SettingsMenu.tried == null);
        } finally {
            SettingsMenu.stopShowing();
            ModeShowTimer.calls = null;
            ModeShowTimer.callback = null;
            SettingsMenu.showTimer = null;
            SettingsMenu.open = null;
            Check.touchOn();
            if (premium) {
                Properties.setValue("steer", steer);
                (Application.getApp() as App).onSettingsChanged();
            }
        }
        return true;
    }

    // On a round touch watch with two buttons (#44): Lite shows Control mode at Touch, locked, with no
    // submenu; Premium offers Touch and Tilt and tap, no Buttons, Touch with no submenu and tilt and
    // tap's with Nose up alone, its level and fire buttons fixed (owner, 2026-12-14).
    (:test)
    static function theTwoButtonWatchesRows(logger as Test.Logger) as Boolean {
        Check.five();
        Check.touchOn();
        var row = SettingRows.indexOf("steer");
        try {
            TwoButtonTest.two(false);
            Test.assertEqual(SettingsMenu.subLabel(row, SettingsMenu.valueOf(row, false), false), "Touch");
            Test.assert(SettingsMenu.mainItems(false).indexOf(SettingsMenu.MODE) < 0);
            if (!Edition.isPremium() || !Edition.hasTouchScreen()) {
                return true;
            }
            // As stored, not as played: on two buttons a stored Buttons reads Touch.
            var steer = PropertyUtils.getChoice("steer", SettingRows.defaultOf("steer"), 3);
            var storedLevel = PropertyUtils.getChoice("tiltLevel", SettingRows.defaultOf("tiltLevel"), 4);
            var storedFire = PropertyUtils.getChoice("tiltFire", SettingRows.defaultOf("tiltFire"), 4);
            try {
                Test.assert(SettingsMenu.choicesOf(row, true).indexOf(0) < 0);
                Test.assert(SettingsMenu.choicesOf(row, true).indexOf(2) >= 0);
                Properties.setValue("steer", 0);
                Check.equal(SettingsMenu.valueOfKey("steer", true), 2, "Buttons reads Touch");
                Test.assert(SettingsMenu.mainItems(true).indexOf(SettingsMenu.MODE) < 0);
                if (Edition.hasAccelerometer()) {
                    Properties.setValue("steer", 1);
                    Test.assert(SettingsMenu.mainItems(true).indexOf(SettingsMenu.MODE) >= 0);
                    // Tilt and tap's submenu has Nose up alone: its buttons are fixed, START firing and
                    // BACK levelling, whatever is stored, and neither picks nor steps (owner, 2026-12-14).
                    Test.assertEqual(SettingsMenu.modeItems(true).toString(), [SettingRows.indexOf("noseUp")].toString());
                    Properties.setValue("tiltLevel", 1);
                    Properties.setValue("tiltFire", 2);
                    Check.equal(SettingsMenu.valueOfKey("tiltFire", true), Layouts.START, "fire reads START");
                    Check.equal(SettingsMenu.valueOfKey("tiltLevel", true), Layouts.BACK, "level reads BACK");
                    Test.assert(!SettingsMenu.picks("tiltFire", true));
                    Test.assert(!SettingsMenu.picks("tiltLevel", true));
                    Test.assert(!SettingsMenu.choose("tiltFire", Layouts.BACK));
                    Test.assert(!SettingsMenu.step("tiltLevel"));
                    Check.equal(PropertyUtils.getChoice("tiltFire", 0, 4), 2, "fire stored as it was");
                    Check.equal(PropertyUtils.getChoice("tiltLevel", 0, 4), 1, "level stored as it was");
                }
            } finally {
                Properties.setValue("steer", steer);
                Properties.setValue("tiltLevel", storedLevel);
                Properties.setValue("tiltFire", storedFire);
            }
        } finally {
            TwoButtonTest.own();
        }
        return true;
    }

    // Control mode puts the submenu of the mode it is set to in the same place, and Button layout
    // names the layout Customise opens (16.3). Premium's settings only.
    (:test)
    static function theSubmenusFollowTheirSettings(logger as Test.Logger) as Boolean {
        Check.five();
        Check.touchOn();
        if (!Edition.isPremium() || !Edition.hasAccelerometer()) {
            return true;
        }
        var steer = SettingsMenu.valueOfKey("steer", true);
        var layout = SettingsMenu.valueOfKey("layout", true);
        var view = new SettingsMenuView("Settings", null);
        try {
            Properties.setValue("steer", 0);
            Properties.setValue("layout", Config.LAYOUT_A);
            SettingsMenu.open = view;
            view.refresh();
            Test.assertEqual(text(itemOf(view, 1).getLabel()), "Buttons");
            Test.assertEqual(itemOf(view, 1).getId() as String, SettingsMenu.MODE_ID);
            SettingsMenu.step("steer");
            Test.assertEqual(text(itemOf(view, 1).getLabel()), "Tilt and tap");
            Test.assertEqual(text(itemOf(view, 0).getSubLabel()), "Tilt and tap");
            Test.assertEqual(SettingsMenu.modeItems(true).toString(),
                [SettingRows.indexOf("noseUp"), SettingRows.indexOf("tiltLevel"),
                    SettingRows.indexOf("tiltFire")].toString());
            var tilt = new SettingsMenuView("Tilt and tap", SettingsMenu.modeItems(true));
            Test.assertEqual(text(itemOf(tilt, 0).getLabel()), "Nose up");
            Test.assertEqual(text(itemOf(tilt, 0).getSubLabel()),
                SettingsMenu.valueOfKey("noseUp", true) == 1 ? "Fire" : "Brake");
            SettingsMenu.step("steer");
            Test.assertEqual(text(itemOf(view, 1).getLabel()), "Buttons");
            if (Edition.hasTouchScreen()) {
                // Touch: the buttons' submenu, the layout and its customising.
                Test.assertEqual(text(itemOf(view, 0).getSubLabel()), "Touch");
                Test.assertEqual(SettingsMenu.modeItems(true).toString(),
                    [SettingRows.indexOf("layout"), SettingsMenu.CUSTOMISE].toString());
                SettingsMenu.step("steer");
                Test.assertEqual(text(itemOf(view, 0).getSubLabel()), "Buttons");
            }
            var buttons = new SettingsMenuView("Buttons", SettingsMenu.modeItems(true));
            SettingsMenu.open = buttons;
            SettingsMenu.step("layout");
            Test.assertEqual(text(itemOf(buttons, 1).getLabel()), "Customise layout B");
        } finally {
            SettingsMenu.open = null;
            Properties.setValue("steer", steer);
            Properties.setValue("layout", layout);
        }
        return true;
    }

    // Reset to defaults puts the layout's buttons back at once, and its rows show it.
    (:test)
    static function resetToDefaults(logger as Test.Logger) as Boolean {
        Check.five();
        if (!Edition.isPremium()) {
            return true;
        }
        var view = new SettingsMenuView("Customise layout A", SettingsMenu.layoutItems(Config.LAYOUT_A));
        try {
            Properties.setValue("aUp", 3);
            Properties.setValue("aDown", 0);
            SettingsMenu.open = view;
            view.refresh();
            Test.assertEqual(text(itemOf(view, 0).getSubLabel()), "Fire");
            SettingsMenu.step(itemOf(view, 4).getId() as String);
            Check.equal(Properties.getValue("aUp") as Number, 0, "UP back");
            Check.equal(Properties.getValue("aDown") as Number, 3, "DOWN back");
            Test.assertEqual(text(itemOf(view, 0).getSubLabel()), "Turn left");
            Test.assertEqual(text(itemOf(view, 2).getSubLabel()), "Fire");
        } finally {
            SettingsMenu.open = null;
            Layouts.reset(Config.LAYOUT_A);
        }
        return true;
    }

    // Layout D's Reset to defaults, the same: UP turns right, START fires, DOWN turns left, BACK
    // kicks (#55).
    (:test)
    static function resetLayoutDToDefaults(logger as Test.Logger) as Boolean {
        Check.five();
        if (!Edition.isPremium()) {
            return true;
        }
        var view = new SettingsMenuView("Customise layout D", SettingsMenu.layoutItems(Config.LAYOUT_D));
        try {
            Properties.setValue("dUp", 2);
            Properties.setValue("dBack", 1);
            SettingsMenu.open = view;
            view.refresh();
            Test.assertEqual(text(itemOf(view, 0).getSubLabel()), "Thrust");
            Test.assertEqual(itemOf(view, 4).getId() as String, "dReset");
            SettingsMenu.step(itemOf(view, 4).getId() as String);
            Check.equal(Properties.getValue("dUp") as Number, 1, "UP back");
            Check.equal(Properties.getValue("dBack") as Number, 2, "BACK back");
            Test.assertEqual(text(itemOf(view, 0).getSubLabel()), "Turn right");
            Test.assertEqual(text(itemOf(view, 1).getSubLabel()), "Fire");
            Test.assertEqual(text(itemOf(view, 2).getSubLabel()), "Turn left");
            Test.assertEqual(text(itemOf(view, 3).getSubLabel()), "Thrust");
        } finally {
            SettingsMenu.open = null;
            Layouts.reset(Config.LAYOUT_D);
        }
        return true;
    }

    // Reset best score is live in every edition, Lite too: its name, and the best score under it
    // (14, 16.3).
    (:test)
    static function resetBestIsLiveInEveryEdition(logger as Test.Logger) as Boolean {
        Check.five();
        var game = SettingsMenu.game();
        var was = game.best;
        try {
            game.best = 12340;
            var premiums = [false, true] as Array<Boolean>;
            for (var i = 0; i < premiums.size(); i++) {
                var item = SettingsMenu.itemFor(SettingsMenu.RESET_BEST, premiums[i]);
                Test.assertEqual(item.getId() as String, SettingsMenu.RESET_BEST_ID);
                Test.assertEqual(text(item.getLabel()), "Reset best score");
                Test.assertEqual(text(item.getSubLabel()), "Best 12340");
            }
        } finally {
            game.best = was;
        }
        return true;
    }

    // Its question: no leaves the best score, yes makes the game in progress's score the best, stored
    // and in the game, and the open menu's row shows it at once, then follows the game's score.
    (:test)
    static function resetBestAsksFirst(logger as Test.Logger) as Boolean {
        Check.five();
        var game = SettingsMenu.game();
        var was = [game.best, HighScore.load(), game.score, game.state] as Array<Number>;
        var view = new SettingsMenuView("Settings", null);
        var row = view.items().indexOf(SettingsMenu.RESET_BEST);
        try {
            game.state = Game.PLAY;
            game.best = 340;
            game.score = 25;
            HighScore.save(340);
            SettingsMenu.open = view;
            view.refresh();
            Test.assertEqual(text(itemOf(view, row).getSubLabel()), "Best 340");
            var delegate = new ResetBestDelegate();
            Test.assert(delegate.onResponse(WatchUi.CONFIRM_NO));
            Check.equal(game.best, 340, "no: the game's");
            Check.equal(HighScore.load(), 340, "no: stored");
            Test.assert(delegate.onResponse(WatchUi.CONFIRM_YES));
            Check.equal(game.best, 25, "yes: the game in progress is the best");
            Check.equal(HighScore.load(), 25, "yes: stored");
            Test.assertEqual(text(itemOf(view, row).getSubLabel()), "Best 25");
            game.score = 60;
            view.refresh();
            Test.assertEqual(text(itemOf(view, row).getSubLabel()), "Best 60");
            // From the game-over screen's menu: the best goes to 0, and the game over's score does not
            // come back as the record (#46).
            game.state = Game.OVER;
            game.best = 340;
            view.refresh();
            Test.assertEqual(text(itemOf(view, row).getSubLabel()), "Best 340");
            Test.assert(delegate.onResponse(WatchUi.CONFIRM_YES));
            Check.equal(game.best, 0, "yes with no game: 0");
            Check.equal(HighScore.load(), 0, "yes with no game: stored");
            Test.assertEqual(text(itemOf(view, row).getSubLabel()), "Best 0");
        } finally {
            SettingsMenu.open = null;
            game.best = was[0];
            game.score = was[2];
            game.state = was[3];
            HighScore.save(was[1]);
        }
        return true;
    }

    // A long UP's menu (14, 16.3, #46, #67): over a game Resume, Restart, Settings, About and Quit, the
    // development build's rows before Quit; on the title and game-over screens Settings, About and Quit.
    // About is in this menu on every screen, and in no Settings list.
    (:test)
    static function theMenuOfEachScreen(logger as Test.Logger) as Boolean {
        Check.five();
        Test.assertEqual(PauseMenu.rows(true).toString(), [:resume, :restart, :settings, :about, :quit].toString());
        Test.assertEqual(PauseMenu.rows(false).toString(), [:settings, :about, :quit].toString());
        var screen = new PauseMenu(false);
        var labels = ["Settings", "About", "Quit"] as Array<String>;
        for (var i = 0; i < labels.size(); i++) {
            var item = screen.getItem(i) as WatchUi.MenuItem;
            Test.assertEqual(text(item.getLabel()), labels[i]);
            Test.assertEqual(item.getId() as Symbol, PauseMenu.rows(false)[i]);
        }
        Test.assert(screen.getItem(3) == null);
        Test.assertEqual(text((screen.getItem(1) as WatchUi.MenuItem).getSubLabel()), "Build information");
        var paused = new PauseMenu(true);
        Test.assertEqual((paused.getItem(0) as WatchUi.MenuItem).getId() as Symbol, :resume);
        Test.assertEqual(text((paused.getItem(2) as WatchUi.MenuItem).getLabel()), "Settings");
        var about = paused.getItem(3) as WatchUi.MenuItem;
        Test.assertEqual(about.getId() as Symbol, :about);
        Test.assertEqual(text(about.getLabel()), "About");
        Test.assertEqual(text(about.getSubLabel()), "Build information");
        var last = 4;
        while (paused.getItem(last + 1) != null) {
            last++;
        }
        Test.assertEqual((paused.getItem(last) as WatchUi.MenuItem).getId() as Symbol, :quit);
        // Settings has no About (#67): its main list, in either edition, is settings, the mode's
        // submenu and Reset best score, and the list the watch shows has no row called About.
        var editions = [false, Edition.isPremium()] as Array<Boolean>;
        for (var e = 0; e < editions.size(); e++) {
            var main = SettingsMenu.mainItems(editions[e]);
            for (var i = 0; i < main.size(); i++) {
                Test.assertMessage(main[i] >= 0 || main[i] == SettingsMenu.MODE || main[i] == SettingsMenu.RESET_BEST,
                    "a row that is no setting: " + main[i]);
            }
        }
        var settings = new SettingsMenuView("Settings", null);
        for (var i = 0; settings.getItem(i) != null; i++) {
            Test.assertMessage(!text(itemOf(settings, i).getLabel()).equals("About"), "About in Settings");
        }
        return true;
    }

    // The level and fire buttons each offer every button, and a choice the other has swaps the two,
    // so a pick never makes them the same and both rows show it, the focus on the row (6.2, 16.3,
    // #69, #76). In Lite nothing moves: the rows are locked.
    (:test)
    static function theTiltButtonsSwap(logger as Test.Logger) as Boolean {
        Check.five();
        var level = SettingRows.indexOf("tiltLevel");
        var fire = SettingRows.indexOf("tiltFire");
        Test.assertEqual(SettingsMenu.choicesOf(level, false).toString(), [0, 1, 2, 3].toString());
        Test.assertEqual(SettingsMenu.choicesOf(fire, false).toString(), [0, 1, 2, 3].toString());
        Test.assertEqual(SettingsMenu.peersOf("tiltLevel").toString(), ["tiltFire"].toString());
        Test.assertEqual(SettingsMenu.peersOf("tiltFire").toString(), ["tiltLevel"].toString());
        Test.assertEqual(SettingsMenu.peersOf("noseUp").size(), 0);
        if (!Edition.isPremium()) {
            Check.equal(SettingsMenu.choose("tiltLevel", 0) ? 1 : 0, 0, "Lite's choice");
            Check.equal(SettingsMenu.step("tiltLevel") ? 1 : 0, 0, "Lite's step");
            return true;
        }
        var was = [SettingsMenu.valueOf(level, true), SettingsMenu.valueOf(fire, true)];
        var view = new SettingsMenuView("Tilt and tap", [SettingRows.indexOf("noseUp"), level, fire] as Array<Number>);
        try {
            Properties.setValue("tiltLevel", 1);
            Properties.setValue("tiltFire", 0);
            view.refresh();
            var keys = ["tiltLevel", "tiltFire"] as Array<String>;
            var rows = [level, fire] as Array<Number>;
            // Each button to each button, from a picker of its own: the other's swaps the two.
            for (var k = 0; k < 2; k++) {
                var swapped = 0;
                for (var n = 0; n < 4; n++) {
                    var own = SettingsMenu.valueOf(rows[k], true);
                    var other = SettingsMenu.valueOf(rows[1 - k], true);
                    var picker = new ChoicePickerView(keys[k], view);
                    var changed = picker.choose(n);
                    Test.assertMessage(changed == (n != own), keys[k] + " to " + n + " changed");
                    Check.equal(SettingsMenu.valueOf(rows[k], true), n, keys[k] + " chosen");
                    Check.equal(SettingsMenu.valueOf(rows[1 - k], true), n == other ? own : other,
                        keys[1 - k] + (n == other ? " takes the old one" : " stays"));
                    if (n == other) {
                        swapped++;
                    }
                    Check.equal(view.focused(), k + 1, "the focus on " + keys[k]);
                    // Both rows show it at once.
                    for (var r = 0; r < 2; r++) {
                        Test.assertEqual(text(itemOf(view, r + 1).getSubLabel()),
                            text(SettingsMenu.subLabel(rows[r], SettingsMenu.valueOf(rows[r], true), true)));
                    }
                }
                Test.assertMessage(swapped > 0, keys[k] + " never swapped in a round");
            }
        } finally {
            SettingsMenu.open = null;
            Properties.setValue("tiltLevel", was[0]);
            Properties.setValue("tiltFire", was[1]);
            (Application.getApp() as App).onSettingsChanged();
        }
        return true;
    }

    // A build that make did not stamp shows Unknown, and fails here.
    (:test)
    static function aboutShowsTheStampedBuild(logger as Test.Logger) as Boolean {
        Check.five();
        var lines = About.page();
        Check.equal(lines.size(), 6, "lines");
        for (var i = 0; i < lines.size(); i++) {
            Test.assert(!lines[i].equals("Unknown") && lines[i].length() > 0);
        }
        Test.assert(lines[3].length() >= 7);
        return true;
    }

    // With no property declared at all, reading one takes the app down past any catch.
    (:test)
    static function anUnknownPropertyIsItsDefault(logger as Test.Logger) as Boolean {
        Check.five();
        Test.assertEqual(PropertyUtils.getPropertyElseDefault("settingsSchema", 0), 1);
        Test.assertEqual(PropertyUtils.getPropertyElseDefault("noSuchProperty", 42), 42);
        Check.equal(PropertyUtils.getChoice("settingsSchema", 0, 1), 0, "out of range");
        return true;
    }

    // Every screen drawn, so that an index off the end of a table fails here and not on a wrist.
    (:test)
    static function everyStateDraws(logger as Test.Logger) as Boolean {
        Check.five();
        var size = Toybox.System.getDeviceSettings().screenWidth;
        var bitmap = Graphics.createBufferedBitmap({ :width => size, :height => size }).get() as Graphics.BufferedBitmap;
        var dc = bitmap.getDc();
        var render = new Render();
        render.layout(dc);
        var g = new Game(5);
        render.draw(dc, g);
        g.newGame();
        for (var i = 0; i < 40; i++) {
            g.h = i % g.headings.count;
            if (i % 6 == 0) {
                g.kick();
                g.fire(0.0);
            }
            g.update(0.05);
            render.draw(dc, g);
        }
        g.killShip();
        g.update(0.05);
        render.draw(dc, g);
        g.state = Game.OVER;
        render.draw(dc, g);
        return true;
    }

}


// The picker's delegate with going back counted rather than done: a test has no view to pop.
(:test)
class PickerDelegateStub extends ChoicePickerDelegate {

    var left as Number = 0;

    function initialize(picker as ChoicePickerView) {
        ChoicePickerDelegate.initialize(picker);
    }

    function leave() as Void {
        left++;
    }

}


// The settings menu's delegate with a view pushed over it counted rather than pushed: a test has
// no view stack (#150).
(:test)
class MenuDelegateStub extends SettingsMenuDelegate {

    var covered as Number = 0;
    // The last view pushed over it.
    var pushed as WatchUi.Menu2? = null;

    function initialize(view as SettingsMenuView) {
        SettingsMenuDelegate.initialize(view);
    }

    function over(view as WatchUi.Menu2, delegate as WatchUi.Menu2InputDelegate) as Void {
        covered++;
        pushed = view;
    }

}

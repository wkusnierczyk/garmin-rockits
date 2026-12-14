import Toybox.Application;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;


// The menu a long UP opens, on every screen (design/DESIGN.md, 14). Over a game it is the pause menu,
// whose clock stops while it is covered. On the title and game-over screens, where START starts a game,
// it has no game to resume or restart: it is there for Settings and About. About is in this menu
// alone, not in Settings, being no setting (#67).
class PauseMenu extends WatchUi.Menu2 {

    // Its rows, in order. The development build's own rows go before Quit, in play.
    static function rows(playing as Boolean) as Array<Symbol> {
        return playing
            ? [:resume, :restart, :settings, :about, :quit] as Array<Symbol>
            : [:settings, :about, :quit] as Array<Symbol>;
    }

    static function itemOf(id as Symbol) as WatchUi.MenuItem {
        if (id == :about) {
            return new WatchUi.MenuItem(Rez.Strings.AboutTitle, Rez.Strings.AboutSubLabel, id, null);
        }
        var label = id == :resume ? Rez.Strings.MenuResume
            : id == :restart ? Rez.Strings.MenuRestart
            : id == :settings ? Rez.Strings.MenuSettings : Rez.Strings.MenuQuit;
        return new WatchUi.MenuItem(label, null, id, null);
    }

    function initialize(playing as Boolean) {
        Menu2.initialize({ :title => playing ? Rez.Strings.Paused : Rez.Strings.AppName });
        var ids = PauseMenu.rows(playing);
        for (var i = 0; i < ids.size(); i++) {
            if (playing && ids[i] == :quit) {
                (Application.getApp() as App).probe.addRows(self);
            }
            addItem(PauseMenu.itemOf(ids[i]));
        }
    }

}


class PauseMenuDelegate extends WatchUi.Menu2InputDelegate {

    // Milliseconds after the menu opens of a held BACK in which one onBack is the hold's, not the
    // player's (6.7).
    static const BACK_SWALLOW = 1000;

    private var _app as App;
    // When a held BACK opened the menu, on a two-button watch, while its one onBack is still to come.
    private var _heldAt as Number?;

    function initialize(app as App, heldAt as Number?) {
        Menu2InputDelegate.initialize();
        _app = app;
        _heldAt = heldAt;
    }

    // BACK resumes, or goes back to the screen the menu came from; but the first onBack within
    // BACK_SWALLOW of a menu a held BACK opened is the hold's: a firmware that sends onBack at the
    // release, or after its own onMenu, would otherwise close the menu as it opens (6.7).
    function onBack() as Void {
        if (swallows(System.getTimer())) {
            return;
        }
        Menu2InputDelegate.onBack();
    }

    // Whether an onBack at now is the hold's, once.
    function swallows(now as Number) as Boolean {
        var at = _heldAt;
        _heldAt = null;
        return at != null && now - at < BACK_SWALLOW;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :settings) {
            var settings = SettingsMenu.build();
            WatchUi.pushView(settings, new SettingsMenuDelegate(settings), WatchUi.SLIDE_IMMEDIATE);
            return;
        }
        if (id == :about) {
            WatchUi.pushView(new AboutView(), new AboutDelegate(), WatchUi.SLIDE_IMMEDIATE);
            return;
        }
        if (_app.probe.onRow(item, _app.game)) {
            return;
        }
        if (id == :restart) {
            _app.game.newGame();
        }
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        if (id == :quit) {
            // The game's own view, the root: leaving it leaves the app.
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        }
    }

}

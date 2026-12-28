import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;


// Draws the game, and changes nothing of it (design/DESIGN.md, 15). Vector lines on black, the ship
// solid; every place and size is a share of the screen, so any round screen gets the same picture.
class Render {

    private static const CENTRE = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
    // A shot or a respawn blinks the ship this often, in seconds.
    private static const BLINK = 0.15;
    // The shield flickers for its last FLICKER_FROM seconds, every FLICKER.
    private static const FLICKER_FROM = 0.4;
    private static const FLICKER = 0.08;
    // The disc's brightness in the flicker's off phases.
    private static const DIMMED = 0.35;

    private var _palette as Palette;
    private var _w as Number = 0;
    private var _c as Float = 0.0;
    private var _s as Float = 0.0;
    private var _pen as Number = 1;
    // The hull's corners on the screen, one pair for each of ShipShape.HULL's, made once.
    private var _corners as Array<Array<Float> > = [[0.0, 0.0], [0.0, 0.0], [0.0, 0.0], [0.0, 0.0],
        [0.0, 0.0], [0.0, 0.0], [0.0, 0.0]] as Array<Array<Float> >;
    private var _spark as Number = 1;
    private var _bullet as Float = 1.5;
    // The texts' fonts, by their share of the screen: the system's nearest.
    private var _scoreFont as Graphics.FontType = Graphics.FONT_SMALL;
    private var _waveFont as Graphics.FontType = Graphics.FONT_SMALL;
    private var _titleFont as Graphics.FontType = Graphics.FONT_SMALL;
    private var _labelFont as Graphics.FontType = Graphics.FONT_SMALL;
    private var _promptFont as Graphics.FontType = Graphics.FONT_SMALL;
    private var _hintFont as Graphics.FontType = Graphics.FONT_SMALL;
    private var _name as String;
    private var _gameOver as String;
    private var _start as String;
    private var _again as String;
    private var _exit as String;
    private var _wave as String;
    private var _best as String;
    private var _hint as String;
    // The notices under the title and the final score while touch is off (#44, #148), by Touch.note's
    // codes less one, and their fonts.
    private var _notes as Array<String>;
    private var _noteFonts as Array<Graphics.FontType> =
        [Graphics.FONT_SMALL, Graphics.FONT_SMALL, Graphics.FONT_SMALL] as Array<Graphics.FontType>;
    // The score and the wave as texts, made again only when they change.
    private var _scoreOf as Number = 0;
    private var _scoreText as String = "0";
    private var _waveOf as Number = 0;
    private var _waveText as String = "";
    private var _bestOf as Number = -1;
    private var _bestText as String = "";

    function initialize() {
        _palette = new Palette();
        _name = string(Rez.Strings.Title);
        _gameOver = string(Rez.Strings.GameOver);
        _start = string(Rez.Strings.StartPrompt);
        _again = string(Rez.Strings.AgainPrompt);
        _exit = string(Rez.Strings.ExitHint);
        _wave = string(Rez.Strings.WaveMessage);
        _best = string(Rez.Strings.BestScore);
        // A two-button watch's menu is a held BACK (6.1, #44).
        _hint = string(Layouts.twoButtons() ? Rez.Strings.TitleHintBack : Rez.Strings.TitleHint);
        _notes = [string(Rez.Strings.TouchOffNote), string(Rez.Strings.TouchOffButtonsNote),
            string(Rez.Strings.TouchOffTiltNote)] as Array<String>;
    }

    private function string(id as ResourceId) as String {
        return Application.loadResource(id) as String;
    }

    function layout(dc as Graphics.Dc) as Void {
        _w = dc.getWidth();
        _c = _w / 2.0;
        _s = _c - 1.0;
        _pen = _palette.pen > 0 ? _palette.pen : atLeastOne(_w / 190.0);
        _spark = atLeastOne(_pen * 1.2);
        var r = Physics.BULLET_R * _s;
        _bullet = r > 1.5 ? r : 1.5;
        _scoreFont = fontFor(dc, 0.085, null);
        _waveFont = fontFor(dc, 0.06, null);
        _titleFont = fontFor(dc, 0.11, _name);
        _labelFont = fontFor(dc, 0.04, null);
        _promptFont = fontFor(dc, 0.06, null);
        _hintFont = fontFor(dc, 0.045, _hint);
        for (var i = 0; i < _notes.size(); i++) {
            _noteFonts[i] = fontFor(dc, 0.045, _notes[i]);
        }
    }

    private function atLeastOne(width as Float) as Number {
        var n = Math.round(width).toNumber();
        return n < 1 ? 1 : n;
    }

    // The largest of the system's text fonts whose letters are no taller than a share of the
    // screen, and in which text, if given, stays within the middle of the screen. A font's height
    // takes in its line spacing, about a quarter more than its size.
    private function fontFor(dc as Graphics.Dc, share as Float, text as String?) as Graphics.FontType {
        var fonts = [Graphics.FONT_LARGE, Graphics.FONT_MEDIUM, Graphics.FONT_SMALL, Graphics.FONT_TINY];
        for (var i = 0; i < fonts.size(); i++) {
            if (dc.getFontHeight(fonts[i]) <= share * 1.35 * _w
                    && (text == null || dc.getTextWidthInPixels(text, fonts[i]) < _w * 0.84)) {
                return fonts[i];
            }
        }
        return Graphics.FONT_XTINY;
    }

    function draw(dc as Graphics.Dc, g as Game) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setAntiAlias(true);
        // Behind the title and the final score the rocks are only scenery.
        drawRocks(dc, g.w, g.playing() ? _palette.rock : _palette.scenery);
        drawBullets(dc, g.w);
        drawParticles(dc, g.w);
        if (g.state == Game.PLAY) {
            drawShip(dc, g);
        }
        if (g.state == Game.TITLE) {
            drawTitle(dc, g);
            return;
        }
        drawHud(dc, g);
        if (g.state == Game.OVER) {
            drawOver(dc, g);
        }
    }

    // Every vertex of every rock in every frame (#86). So everything the loop reads is in a local
    // first, a field, an array's element or a module's constant costing more to read than a local,
    // and the outline's 11 vertices are written out rather than looped over. The arithmetic is
    // Outline's, unchanged, so the same lines are drawn; a test holds Outline.VERTICES to 11.
    private function drawRocks(dc as Graphics.Dc, w as World, colour as Number) as Void {
        dc.setPenWidth(_pen);
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        var sines = Trig.SIN;
        var radii = Rocks.RADIUS;
        var ax = w.ax;
        var ay = w.ay;
        var arot = w.arot;
        var asize = w.asize;
        var aseed = w.aseed;
        var c = _c;
        var s = _s;
        var rocks = w.rocks;
        // The vertices' directions, unrotated.
        var ux = Outline.DX;
        var uy = Outline.DY;
        var u0 = ux[0];
        var v0 = uy[0];
        var u1 = ux[1];
        var v1 = uy[1];
        var u2 = ux[2];
        var v2 = uy[2];
        var u3 = ux[3];
        var v3 = uy[3];
        var u4 = ux[4];
        var v4 = uy[4];
        var u5 = ux[5];
        var v5 = uy[5];
        var u6 = ux[6];
        var v6 = uy[6];
        var u7 = ux[7];
        var v7 = uy[7];
        var u8 = ux[8];
        var v8 = uy[8];
        var u9 = ux[9];
        var v9 = uy[9];
        var u10 = ux[10];
        var v10 = uy[10];
        for (var i = 0; i < rocks; i++) {
            var cx = c + ax[i] * s;
            var cy = c + ay[i] * s;
            var turn = (arot[i] * Trig.PER_RADIAN).toNumber();
            // The rotation and the radius in one: a vertex is (u, v) turned and scaled.
            var radius = radii[asize[i]] * s;
            var sin = sines[turn & Trig.MASK] * radius;
            var cos = sines[(turn + Trig.QUARTER) & Trig.MASK] * radius;
            // Each vertex's share of the radius: Outline.next and Outline.share, written out.
            var seed = aseed[i];
            seed = seed * 1664525 + 1013904223;
            var f = 0.72 + ((seed >> 16) & 0xFF) * 0.0012941177;
            var x0 = cx + (u0 * cos - v0 * sin) * f;
            var y0 = cy + (u0 * sin + v0 * cos) * f;
            seed = seed * 1664525 + 1013904223;
            f = 0.72 + ((seed >> 16) & 0xFF) * 0.0012941177;
            var x1 = cx + (u1 * cos - v1 * sin) * f;
            var y1 = cy + (u1 * sin + v1 * cos) * f;
            dc.drawLine(x0, y0, x1, y1);
            seed = seed * 1664525 + 1013904223;
            f = 0.72 + ((seed >> 16) & 0xFF) * 0.0012941177;
            var x2 = cx + (u2 * cos - v2 * sin) * f;
            var y2 = cy + (u2 * sin + v2 * cos) * f;
            dc.drawLine(x1, y1, x2, y2);
            seed = seed * 1664525 + 1013904223;
            f = 0.72 + ((seed >> 16) & 0xFF) * 0.0012941177;
            var x3 = cx + (u3 * cos - v3 * sin) * f;
            var y3 = cy + (u3 * sin + v3 * cos) * f;
            dc.drawLine(x2, y2, x3, y3);
            seed = seed * 1664525 + 1013904223;
            f = 0.72 + ((seed >> 16) & 0xFF) * 0.0012941177;
            var x4 = cx + (u4 * cos - v4 * sin) * f;
            var y4 = cy + (u4 * sin + v4 * cos) * f;
            dc.drawLine(x3, y3, x4, y4);
            seed = seed * 1664525 + 1013904223;
            f = 0.72 + ((seed >> 16) & 0xFF) * 0.0012941177;
            var x5 = cx + (u5 * cos - v5 * sin) * f;
            var y5 = cy + (u5 * sin + v5 * cos) * f;
            dc.drawLine(x4, y4, x5, y5);
            seed = seed * 1664525 + 1013904223;
            f = 0.72 + ((seed >> 16) & 0xFF) * 0.0012941177;
            var x6 = cx + (u6 * cos - v6 * sin) * f;
            var y6 = cy + (u6 * sin + v6 * cos) * f;
            dc.drawLine(x5, y5, x6, y6);
            seed = seed * 1664525 + 1013904223;
            f = 0.72 + ((seed >> 16) & 0xFF) * 0.0012941177;
            var x7 = cx + (u7 * cos - v7 * sin) * f;
            var y7 = cy + (u7 * sin + v7 * cos) * f;
            dc.drawLine(x6, y6, x7, y7);
            seed = seed * 1664525 + 1013904223;
            f = 0.72 + ((seed >> 16) & 0xFF) * 0.0012941177;
            var x8 = cx + (u8 * cos - v8 * sin) * f;
            var y8 = cy + (u8 * sin + v8 * cos) * f;
            dc.drawLine(x7, y7, x8, y8);
            seed = seed * 1664525 + 1013904223;
            f = 0.72 + ((seed >> 16) & 0xFF) * 0.0012941177;
            var x9 = cx + (u9 * cos - v9 * sin) * f;
            var y9 = cy + (u9 * sin + v9 * cos) * f;
            dc.drawLine(x8, y8, x9, y9);
            seed = seed * 1664525 + 1013904223;
            f = 0.72 + ((seed >> 16) & 0xFF) * 0.0012941177;
            var x10 = cx + (u10 * cos - v10 * sin) * f;
            var y10 = cy + (u10 * sin + v10 * cos) * f;
            dc.drawLine(x9, y9, x10, y10);
            dc.drawLine(x10, y10, x0, y0);
        }
    }

    private function drawBullets(dc as Graphics.Dc, w as World) as Void {
        dc.setColor(_palette.bullet, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < w.bullets; i++) {
            dc.fillCircle(_c + w.bx[i] * _s, _c + w.by[i] * _s, _bullet);
        }
    }

    private function drawParticles(dc as Graphics.Dc, w as World) as Void {
        dc.setColor(_palette.spark, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < w.particles; i++) {
            if (_palette.fades) {
                dc.setColor(_palette.faded(_palette.spark, w.plife[i] / w.pmax[i]), Graphics.COLOR_TRANSPARENT);
            }
            dc.fillRectangle(_c + w.px[i] * _s - _spark / 2, _c + w.py[i] * _s - _spark / 2, _spark, _spark);
        }
    }

    // The ship, filled, with its flame, a dot behind it; the shield up, a disc with the ship cut out of
    // it in black; and the shield recharging, an arc round the ship (15.2, 10.5).
    private function drawShip(dc as Graphics.Dc, g as Game) as Void {
        var sh = g.shield;
        var x = _c + g.sx * _s;
        var y = _c + g.sy * _s;
        var disc = sh.phase == NoShield.ACTIVE;
        if (disc) {
            var colour;
            if (g.cfg.timedShield() && sh.left < FLICKER_FROM && (sh.left / FLICKER).toNumber() % 2 == 0) {
                // A timed shield's last FLICKER_FROM s flicker: the off phases dimmed, or in the dim
                // colour where the screen cannot fade.
                colour = _palette.fades ? _palette.faded(_palette.accent, DIMMED) : _palette.dim;
            } else {
                // A pulse of about three a second.
                colour = _palette.faded(_palette.accent,
                    0.85 + 0.15 * Trig.SIN[(g.t * 18 * Trig.PER_RADIAN).toNumber() & Trig.MASK]);
            }
            dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x, y, Physics.SHIELD_R * _s);
        } else if (sh.phase == NoShield.RECHARGING && sh.span > 0.0) {
            drawRecharge(dc, x, y, sh);
        }
        // Invulnerable, the ship blinks.
        if (g.invT > 0.0 && (g.invT / BLINK).toNumber() % 2 == 0) {
            return;
        }
        var size = Physics.SHIP_R * _s;
        var sin = g.headings.dx[g.h] * size;
        var cos = -g.headings.dy[g.h] * size;
        if (g.flameT > 0.0 || g.thrust > 0.0) {
            dc.setColor(disc ? Graphics.COLOR_BLACK : _palette.flame, Graphics.COLOR_TRANSPARENT);
            // Flickering in size, from 0.85 to 1.0; driven by tilt, times the thrust's share.
            var flicker = 0.85 + 0.15 * ((g.t * 1000).toNumber() % 7) / 6;
            var r = ShipShape.FLAME_R * size * flicker * (g.flameT > 0.0 ? 1.0 : 0.75 + 0.45 * g.thrust);
            dc.fillCircle(x - ShipShape.FLAME_AT * sin, y + ShipShape.FLAME_AT * cos, r > 1.5 ? r : 1.5);
        }
        dc.setColor(disc ? Graphics.COLOR_BLACK : _palette.ship, Graphics.COLOR_TRANSPARENT);
        fill(dc, ShipShape.HULL, x, y, sin, cos);
    }

    // Clockwise from the top, as far as the recharge has come, in the shield's colour and the ship's
    // pen. An arc from an angle to itself is a whole circle, so the first degrees are left out.
    private function drawRecharge(dc as Graphics.Dc, x as Float, y as Float, sh as NoShield) as Void {
        var degrees = (360 * (1.0 - sh.left / sh.span)).toNumber();
        if (degrees < 2) {
            return;
        }
        var r = Physics.SHIELD_R * _s;
        dc.setPenWidth(_pen);
        dc.setColor(_palette.accent, Graphics.COLOR_TRANSPARENT);
        if (degrees >= 360) {
            dc.drawCircle(x, y, r);
        } else {
            dc.drawArc(x, y, r, Graphics.ARC_CLOCKWISE, 90, (450 - degrees) % 360);
        }
    }

    // The hull, filled: its points, (x, y) pairs y down, scaled and turned by (sin, cos), its origin
    // at (x, y), written into the corners made once.
    private function fill(dc as Graphics.Dc, points as Array<Float>, x as Float, y as Float,
            sin as Float, cos as Float) as Void {
        for (var i = 0; i < _corners.size(); i++) {
            var corner = _corners[i];
            corner[0] = x + points[2 * i] * cos - points[2 * i + 1] * sin;
            corner[1] = y + points[2 * i] * sin + points[2 * i + 1] * cos;
        }
        dc.fillPolygon(_corners as Array<Graphics.Point2D>);
    }

    private function drawHud(dc as Graphics.Dc, g as Game) as Void {
        if (g.score != _scoreOf) {
            _scoreOf = g.score;
            _scoreText = g.score.toString();
        }
        write(dc, _c, _w * 0.13, _scoreFont, _palette.text, _scoreText);
        // The ship on the screen is one of the lives.
        var spare = g.state == Game.PLAY ? g.lives - 1 : g.lives;
        dc.setColor(_palette.dim, Graphics.COLOR_TRANSPARENT);
        var gap = _w * 0.06;
        var x = _c - (spare - 1) * gap / 2;
        for (var i = 0; i < spare; i++) {
            fill(dc, ShipShape.HULL, x + i * gap, _w * 0.88, 0.0, _w * 0.022);
        }
        if (g.state == Game.PLAY && g.waveMsgT > 0.0) {
            if (g.wave != _waveOf) {
                _waveOf = g.wave;
                _waveText = Lang.format(_wave, [g.wave]);
            }
            write(dc, _c, _c + _w * 0.2, _waveFont, _palette.accent, _waveText);
        }
    }

    private function drawTitle(dc as Graphics.Dc, g as Game) as Void {
        write(dc, _c, _c - _w * 0.18, _labelFont, _palette.dim, Edition.label());
        write(dc, _c, _c - _w * 0.08, _titleFont, _palette.accent, _name);
        write(dc, _c, _c + _w * 0.05, _promptFont, _palette.text, _start);
        write(dc, _c, _c + _w * 0.15, _hintFont, _palette.dim, _hint);
        drawNote(dc, g);
    }

    private function drawOver(dc as Graphics.Dc, g as Game) as Void {
        if (g.best != _bestOf) {
            _bestOf = g.best;
            _bestText = Lang.format(_best, [g.best]);
        }
        write(dc, _c, _c - _w * 0.18, _hintFont, _palette.dim, _bestText);
        write(dc, _c, _c - _w * 0.05, _titleFont, _palette.accent, _gameOver);
        write(dc, _c, _c + _w * 0.07, _promptFont, _palette.text, _again);
        write(dc, _c, _c + _w * 0.15, _hintFont, _palette.dim, _exit);
        drawNote(dc, g);
    }

    // In Touch or tilt and tap mode on a watch whose player turned touch off, the screens between games
    // say what that takes away: the game never turns touch on against the player (6.6, 6.7, #44, #148).
    private function drawNote(dc as Graphics.Dc, g as Game) as Void {
        var note = Touch.note(g.cfg);
        if (note != Touch.NO_NOTE) {
            write(dc, _c, _c + _w * 0.24, _noteFonts[note - 1], _palette.accent, _notes[note - 1]);
        }
    }

    private function write(dc as Graphics.Dc, x as Float, y as Float, font as Graphics.FontType,
            colour as Number, text as String) as Void {
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, text, CENTRE);
    }

}

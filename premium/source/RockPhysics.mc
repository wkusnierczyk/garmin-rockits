import Toybox.Lang;
import Toybox.Math;


// Rocks bounce off each other, or split as well (design/DESIGN.md, 9.4). Masses go with r
// squared, the rocks being flat, so a large one is about ten times a small one. Every pair is
// tried in every frame, in order, so the pair test is written out in the loop, and most pairs,
// far apart across the screen, are passed over on a box round each rock before the exact test.
class RockPhysics extends NoRockPhysics {

    // How far apart in x or in y two rocks may be and still touch, past the first one's radius: the
    // largest radius, and a margin far above the floats' rounding, so that every pair the box test
    // passes over is one the exact test would have passed over too (9.4, #86).
    static const REACH = 0.171;

    function initialize() {
        NoRockPhysics.initialize();
    }

    function collide(g as Game, count as Number) as Void {
        if (g.cfg.rockHits == Config.PASS) {
            return;
        }
        var w = g.w;
        var ax = w.ax;
        var ay = w.ay;
        var size = w.asize;
        var dead = w.adead;
        var ghost = w.aghost;
        var radius = Rocks.RADIUS;
        for (var i = 0; i < count; i++) {
            if (dead[i] || ghost[i] > 0.0) {
                continue;
            }
            var ri = radius[size[i]];
            var reach = ri + REACH;
            var xi = ax[i];
            var yi = ay[i];
            var loX = xi - reach;
            var hiX = xi + reach;
            var loY = yi - reach;
            var hiY = yi + reach;
            for (var j = i + 1; j < count; j++) {
                var x = ax[j];
                if (x >= hiX || x <= loX) {
                    continue;
                }
                var y = ay[j];
                if (y >= hiY || y <= loY) {
                    continue;
                }
                // The exact test, as it was but for its test on dx alone, which the box makes
                // needless: a pair whose dx alone reaches rr has d2 at least rr squared, in floats
                // too, so the test on d2 passes over it all the same.
                var rr = ri + radius[size[j]];
                var dx = x - xi;
                var dy = y - yi;
                var d2 = dx * dx + dy * dy;
                if (d2 >= rr * rr || d2 == 0.0 || dead[j] || ghost[j] > 0.0) {
                    continue;
                }
                var closing = bounce(g, i, j, dx, dy, rr, d2);
                // The bounce moved rock i, so its place is read again for the pairs left.
                xi = ax[i];
                yi = ay[i];
                loX = xi - reach;
                hiX = xi + reach;
                loY = yi - reach;
                hiY = yi + reach;
                if (closing && g.cfg.rockHits == Config.SPLIT) {
                    // After the bounce, so the fragments fly off the way it sent them.
                    if (size[i] < Rocks.SMALL) {
                        g.split(i);
                    }
                    if (size[j] < Rocks.SMALL) {
                        g.split(j);
                    }
                    if (dead[i]) {
                        break;
                    }
                }
            }
        }
    }

    // An elastic bounce of two touching rocks, if they are closing, and the overlap undone
    // either way. Returns whether they were closing.
    private function bounce(g as Game, i as Number, j as Number, dx as Float, dy as Float,
            rr as Float, d2 as Float) as Boolean {
        var w = g.w;
        var d = Math.sqrt(d2).toFloat();
        var nx = dx / d;
        var ny = dy / d;
        var ri = Rocks.RADIUS[w.asize[i]];
        var rj = Rocks.RADIUS[w.asize[j]];
        // Their inverse masses, as shares of the two's sum.
        var mi = rj * rj / (ri * ri + rj * rj);
        var mj = 1.0 - mi;
        var vn = (w.avx[j] - w.avx[i]) * nx + (w.avy[j] - w.avy[i]) * ny;
        if (vn < 0.0) {
            var p = -2 * vn;
            w.avx[i] -= p * mi * nx;
            w.avy[i] -= p * mi * ny;
            w.avx[j] += p * mj * nx;
            w.avy[j] += p * mj * ny;
            // The one place where energy is not conserved: the speeds' budget comes first.
            g.capRock(i);
            g.capRock(j);
        }
        var overlap = rr - d;
        w.ax[i] -= nx * overlap * mi;
        w.ay[i] -= ny * overlap * mi;
        w.ax[j] += nx * overlap * mj;
        w.ay[j] += ny * overlap * mj;
        return vn < 0.0;
    }

}

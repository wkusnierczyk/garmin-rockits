import Toybox.Lang;
import Toybox.Math;
import Toybox.Test;


// RockPhysics.collide as it was before #86, without the box round each rock, and its bounce: the
// reference the new loop is held to.
(:test)
module OldPairs {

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
            for (var j = i + 1; j < count; j++) {
                var rr = ri + radius[size[j]];
                var dx = ax[j] - ax[i];
                if (dx >= rr || dx <= -rr) {
                    continue;
                }
                var dy = ay[j] - ay[i];
                var d2 = dx * dx + dy * dy;
                if (d2 >= rr * rr || d2 == 0.0 || dead[j] || ghost[j] > 0.0) {
                    continue;
                }
                if (bounce(g, i, j, dx, dy, rr, d2) && g.cfg.rockHits == Config.SPLIT) {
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

    function bounce(g as Game, i as Number, j as Number, dx as Float, dy as Float,
            rr as Float, d2 as Float) as Boolean {
        var w = g.w;
        var d = Math.sqrt(d2).toFloat();
        var nx = dx / d;
        var ny = dy / d;
        var ri = Rocks.RADIUS[w.asize[i]];
        var rj = Rocks.RADIUS[w.asize[j]];
        var mi = rj * rj / (ri * ri + rj * rj);
        var mj = 1.0 - mi;
        var vn = (w.avx[j] - w.avx[i]) * nx + (w.avy[j] - w.avy[i]) * ny;
        if (vn < 0.0) {
            var p = -2 * vn;
            w.avx[i] -= p * mi * nx;
            w.avy[i] -= p * mi * ny;
            w.avx[j] += p * mj * nx;
            w.avy[j] += p * mj * ny;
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


// The rocks' box passes over no pair the exact test would find (#86): random crowded fields, in
// Bounce and in Split, and pairs on the edge of touch and of the box, give the same places,
// velocities, splits and fragments from the new loop and the old.
(:test)
class PairsTest {

    private static function games(mode as Number) as Array<Game> {
        var gs = [] as Array<Game>;
        for (var k = 0; k < 2; k++) {
            var cfg = PremiumTest.config();
            cfg.rockHits = mode;
            gs.add(PremiumTest.game(cfg));
        }
        return gs;
    }

    private static function rock(gs as Array<Game>, size as Number, x as Float, y as Float,
            vx as Float, vy as Float, ghost as Float) as Void {
        for (var k = 0; k < 2; k++) {
            gs[k].w.addRock(gs[k].rng, size, x, y, vx, vy, ghost);
        }
    }

    // The new loop on the first game, the old on the second; then the two compared. Returns how many
    // rocks the pass moved, so that a test can tell that it found contacts at all.
    private static function run(gs as Array<Game>, what as String) as Number {
        var count = gs[0].w.rocks;
        var beforeX = World.floats(count);
        var beforeY = World.floats(count);
        for (var i = 0; i < count; i++) {
            beforeX[i] = gs[0].w.ax[i];
            beforeY[i] = gs[0].w.ay[i];
        }
        gs[0].rockPhysics.collide(gs[0], count);
        OldPairs.collide(gs[1], count);
        ShotsTest.same(gs, what);
        var moved = 0;
        for (var i = 0; i < count; i++) {
            if (gs[0].w.ax[i] != beforeX[i] || gs[0].w.ay[i] != beforeY[i]) {
                moved++;
            }
        }
        return moved;
    }

    (:test)
    static function thePairsMeetAsTheyMetBefore(logger as Test.Logger) as Boolean {
        var largest = 0.0;
        for (var size = 0; size < Rocks.RADIUS.size(); size++) {
            largest = Rocks.RADIUS[size] > largest ? Rocks.RADIUS[size] : largest;
        }
        Test.assert(RockPhysics.REACH > largest);
        var pick = new Rng(86);
        var moved = 0;
        for (var mode = Config.BOUNCE; mode <= Config.SPLIT; mode++) {
            for (var trial = 0; trial < 40; trial++) {
                var gs = games(mode);
                // Crowded, so that many pairs touch, some of them more than one other rock.
                for (var i = 0; i < 24; i++) {
                    rock(gs, ((pick.draw() >> 8) & 0xFF) % 3, pick.between(-0.7, 0.7), pick.between(-0.7, 0.7),
                        pick.between(-0.3, 0.3), pick.between(-0.3, 0.3), trial % 4 == 0 && i % 5 == 0 ? 0.2 : 0.0);
                }
                moved += run(gs, "mode " + mode + " field " + trial);
            }
        }
        Test.assertMessage(moved > 100, "moved " + moved);
        // Each pair of sizes, small against large among them, closing: on the edge of touch across x,
        // across y and on the diagonal, and on the edge of the box across x and across y.
        var ways = [[1.0, 0.0], [0.0, 1.0], [0.6, 0.8], [-0.8, 0.6]] as Array<Array<Float> >;
        for (var a = 0; a < Rocks.RADIUS.size(); a++) {
            for (var b = 0; b < Rocks.RADIUS.size(); b++) {
                var rr = Rocks.RADIUS[a] + Rocks.RADIUS[b];
                var box = Rocks.RADIUS[a] + RockPhysics.REACH;
                var gaps = [rr * 0.99999, rr * 1.00001, box * 0.99999, box * 1.00001] as Array<Float>;
                for (var g = 0; g < gaps.size(); g++) {
                    for (var k = 0; k < ways.size(); k++) {
                        var gs = games(Config.SPLIT);
                        var ux = ways[k][0];
                        var uy = ways[k][1];
                        rock(gs, a, 0.1, -0.1, 0.05 * ux, 0.05 * uy, 0.0);
                        rock(gs, b, 0.1 + gaps[g] * ux, -0.1 + gaps[g] * uy, -0.05 * ux, -0.05 * uy, 0.0);
                        var got = run(gs, "sizes " + a + "," + b + " gap " + g + " way " + k);
                        Check.equal(got > 0 ? 1 : 0, g == 0 ? 1 : 0, "sizes " + a + "," + b + " gap " + g + " way " + k);
                    }
                }
            }
        }
        return true;
    }

}

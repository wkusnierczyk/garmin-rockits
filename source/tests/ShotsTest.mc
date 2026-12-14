import Toybox.Lang;
import Toybox.Test;


// Game.hitRocks as it was before #86, without the box round each shot's path: the reference the
// new loop is held to.
(:test)
module OldShots {

    function hitRocks(g as Game, count as Number) as Void {
        var w = g.w;
        for (var b = 0; b < w.bullets; b++) {
            if (w.blife[b] <= 0.0) {
                continue;
            }
            for (var i = 0; i < count; i++) {
                if (w.adead[i] || !w.bulletHits(b, w.ax[i], w.ay[i], Rocks.RADIUS[w.asize[i]] + Physics.BULLET_R)) {
                    continue;
                }
                w.blife[b] = 0.0;
                if (g.playing()) {
                    g.score += Rocks.POINTS[w.asize[i]];
                }
                g.split(i);
                break;
            }
        }
    }

}


// The shots' box passes over no rock the swept test would hit (#86): random fields, and rocks on the
// edge of a shot's reach, give the same hits, splits and fragments from the new loop and the old.
(:test)
class ShotsTest {

    // A rock or a shot, the same in both games.
    private static function rock(gs as Array<Game>, size as Number, x as Float, y as Float) as Void {
        for (var k = 0; k < 2; k++) {
            gs[k].w.addRock(gs[k].rng, size, x, y, 0.0, 0.0, 0.0);
        }
    }

    private static function shot(gs as Array<Game>, x0 as Float, y0 as Float, x1 as Float, y1 as Float,
            wrapped as Boolean) as Void {
        for (var k = 0; k < 2; k++) {
            var w = gs[k].w;
            w.addBullet(x1, y1, 0.0, 0.0, 1.0);
            var b = w.bullets - 1;
            w.bpx[b] = x0;
            w.bpy[b] = y0;
            w.bwrapped[b] = wrapped;
        }
    }

    // Both games' worlds, field by field, exactly; and the hits they score.
    static function same(gs as Array<Game>, what as String) as Number {
        var a = gs[0].w;
        var b = gs[1].w;
        Check.equal(a.rocks, b.rocks, what + ": rocks");
        Check.equal(gs[0].score, gs[1].score, what + ": score");
        for (var i = 0; i < a.rocks; i++) {
            if (a.ax[i] != b.ax[i] || a.ay[i] != b.ay[i] || a.avx[i] != b.avx[i] || a.avy[i] != b.avy[i]
                    || a.asize[i] != b.asize[i] || a.adead[i] != b.adead[i] || a.aghost[i] != b.aghost[i]) {
                Test.assertMessage(false, what + ": rock " + i);
            }
        }
        var hits = 0;
        for (var i = 0; i < a.bullets; i++) {
            if (a.blife[i] != b.blife[i]) {
                Test.assertMessage(false, what + ": shot " + i);
            }
            if (a.blife[i] <= 0.0) {
                hits++;
            }
        }
        return hits;
    }

    private static function games() as Array<Game> {
        return [Check.emptyGame(new Config()), Check.emptyGame(new Config())] as Array<Game>;
    }

    private static function run(gs as Array<Game>, what as String) as Number {
        var count = gs[0].w.rocks;
        gs[0].hitRocks(count);
        OldShots.hitRocks(gs[1], count);
        return same(gs, what);
    }

    (:test)
    static function theShotsHitWhatTheyHitBefore(logger as Test.Logger) as Boolean {
        var reach = Game.BULLET_REACH;
        for (var size = 0; size < Rocks.RADIUS.size(); size++) {
            Test.assert(reach > Rocks.RADIUS[size] + Physics.BULLET_R);
        }
        var pick = new Rng(86);
        var hits = 0;
        for (var trial = 0; trial < 60; trial++) {
            var gs = games();
            for (var i = 0; i < 24; i++) {
                rock(gs, ((pick.draw() >> 8) & 0xFF) % 3, pick.between(-1.1, 1.1), pick.between(-1.1, 1.1));
            }
            for (var s = 0; s < World.BULLETS; s++) {
                var x0 = pick.between(-1.0, 1.0);
                var y0 = pick.between(-1.0, 1.0);
                var wrapped = trial % 5 == 0 && s == 0;
                if (wrapped) {
                    // Across the screen on the frame it wraps: only its position counts.
                    shot(gs, -x0, -y0, x0 * 0.995, y0 * 0.995, true);
                } else {
                    shot(gs, x0, y0, x0 + pick.between(-0.13, 0.13), y0 + pick.between(-0.13, 0.13), false);
                }
            }
            hits += run(gs, "field " + trial);
        }
        Test.assertMessage(hits > 20, "hits " + hits);
        // On the edge of reach, each size: across x of a shot going up, across y of a shot going
        // right, past its end, and a wrapped shot's position; just within, then just past.
        for (var size = 0; size < Rocks.RADIUS.size(); size++) {
            var rr = Rocks.RADIUS[size] + Physics.BULLET_R;
            for (var past = 0; past < 2; past++) {
                var d = past == 0 ? rr * 0.99999 : rr * 1.00001;
                var gs = games();
                shot(gs, 0.3, 0.2, 0.3, 0.1, false);
                rock(gs, size, 0.3 + d, 0.15);
                shot(gs, -0.4, 0.5, -0.3, 0.5, false);
                rock(gs, size, -0.35, 0.5 - d);
                shot(gs, 0.1, -0.6, 0.2, -0.6, false);
                rock(gs, size, 0.2 + d, -0.6);
                shot(gs, 0.7, -0.1, -0.7, 0.1, true);
                rock(gs, size, -0.7 + d * 0.6, 0.1 - d * 0.8);
                var got = run(gs, "edge " + size + (past == 0 ? " within" : " past"));
                Check.equal(got, past == 0 ? 4 : 0, "edge " + size + " hits");
            }
        }
        return true;
    }

}

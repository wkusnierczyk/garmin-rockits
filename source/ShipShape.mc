import Toybox.Lang;


// The ship's outline, as (x, y) pairs in units of the hull's radius, the nose up, and where its flame
// is (design/DESIGN.md, 15.2). A space shuttle seen from above, filled: a slim body and swept wings,
// on one flat line across the back, and not the notched triangle of 1979 (15.5). Every point but the
// nose is within the hull's circle, and the nose is where bullets start. The body is no slimmer than
// this because the hull is some 25 pixels wide, 17 on the smaller screens, and its two sides would
// run together.
module ShipShape {

    var HULL as Array<Float> = [
        0.0, -1.2,
        0.27, -0.75,
        0.3, -0.05,
        0.74, 0.67,
        -0.74, 0.67,
        -0.3, -0.05,
        -0.27, -0.75
    ] as Array<Float>;

    // The flame: a dot on the axis, its centre FLAME_AT behind the ship's centre and its radius
    // FLAME_R, both in the hull's radius; clear of the flat back at 0.67 however it flickers, and not
    // a V or a triangle (15.5). The launcher icon has the same dot (15.2).
    const FLAME_AT = 1.17;
    const FLAME_R = 0.27;

}

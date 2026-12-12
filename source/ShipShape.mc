import Toybox.Lang;


// The ship's outline and its flame, as (x, y) pairs in units of the hull's radius, the nose up
// (design/DESIGN.md, 15.2). A space shuttle seen from above, in outline: a slim body and swept wings,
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

    // The flame: a thick line along the axis, a filled bar from FLAME_FROM behind the centre, clear
    // of the flat back at 0.67, FLAME_WIDTH wide; not a V or a triangle (15.5).
    const FLAME_FROM = 0.95;
    const FLAME_WIDTH = 0.4;

    // Its four corners, for a flame as long and as wide to each side as given; the array is made once.
    var _flame as Array<Float> = [
        -0.2, FLAME_FROM,
        0.2, FLAME_FROM,
        0.2, FLAME_FROM + 0.9,
        -0.2, FLAME_FROM + 0.9
    ] as Array<Float>;

    function flame(length as Float, half as Float) as Array<Float> {
        _flame[0] = -half;
        _flame[2] = half;
        _flame[4] = half;
        _flame[5] = FLAME_FROM + length;
        _flame[6] = -half;
        _flame[7] = FLAME_FROM + length;
        return _flame;
    }

}

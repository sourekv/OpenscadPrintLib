// holes/bridged_hole.scad - horizontal round hole with a one-layer bridge (FDM)
// Negative: subtract with difference(). Units mm.
//     use <OpenscadPrintLib/holes/bridged_hole.scad>
//
// The roof of the hole ends in a short flat bridge one layer above the circle
// top instead of a sagging arc; the hole stays round. Two shapes (style):
//
//   "tangent" (default) - two 45-degree lines tangent to the circle, cut off
//       one layer above the circle top. No kink and no overhang flatter than
//       45 degrees anywhere; bridge about 0.83 r - 2 layer_h wide.
//   "diamond" - after gregsaun/vertical_hole (Gregoire Saunier, MIT License,
//       https://github.com/gregsaun/vertical_hole), reimplemented here:
//       a 45-degree diamond of width w = k r sits on the circle and is cut
//       off one layer above the circle top. Narrower bridge, but a kink where
//       the diamond meets the circle and a short arc below it flatter than
//       45 degrees. Author tested 0.2 mm layers (PETG); k = 0.8 is a tuning
//       value.
//
// Axis along X, bridge toward +Z. layer_h = slicer layer height.
// size = "M3" / "M4" instead of d: bolt clearance hole (3.4 / 4.5, metric.scad):
//     bridged_hole(size = "M3", l = 10);

include <metric.scad>

module bridged_hole_2d(d = undef, layer_h = 0.2, k = 0.8, style = "tangent", size = undef) {
    r = metric_pick(d, size, function(s) bolt_d(s), "bridged_hole: d") / 2;
    h = r + layer_h;                              // height of the bridge
    assert(style == "tangent" || style == "diamond",
           "bridged_hole: style must be \"tangent\" or \"diamond\"");
    union() {
        circle(r = r, $fn = 48);
        if (style == "tangent") {
            a = r / sqrt(2);                      // tangent point at 45 degrees
            top = min(h, r * sqrt(2));            // the 45-degree lines meet at r * sqrt(2)
            t = r * sqrt(2) - top;                // half-width of the bridge
            polygon([[0, 0], [a, a], [t, top], [-t, top], [-a, a]]);
        } else {
            w = k * r;                            // diamond width where it meets the circle
            zc = sqrt(r * r - (w / 2) * (w / 2)); // height of that chord
            intersection() {
                translate([0, zc]) rotate(45) square(w / sqrt(2), center = true);
                translate([-w, 0]) square([2 * w, h]);
            }
        }
    }
}

module bridged_hole(d = undef, l = undef, layer_h = 0.2, k = 0.8, center = true, style = "tangent",
                    size = undef) {
    assert(!is_undef(l), "bridged_hole: l missing");
    translate([center ? -l / 2 : 0, 0, 0])
        rotate([90, 0, 90]) linear_extrude(height = l) bridged_hole_2d(d, layer_h, k, style, size);
}

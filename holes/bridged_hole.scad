// holes/bridged_hole.scad - horizontal round hole with a one-layer bridge (FDM)
// Negative: subtract with difference(). Units mm.
//     use <OpenscadPrintLib/holes/bridged_hole.scad>

// After gregsaun/vertical_hole (Gregoire Saunier, MIT License,
// https://github.com/gregsaun/vertical_hole), reimplemented here.
// A 45-degree diamond of width w = 0.8 r sits on the circle and is cut off one
// layer above the circle top: the roof becomes a short bridge (w wide) instead
// of a sagging arc, the hole stays round, no long point like the teardrop.
// Axis along X, bridge toward +Z. layer_h = slicer layer height.
// Author tested 0.2 mm layers (PETG); the 0.8 factor is still a tuning value.
module bridged_hole_2d(d, layer_h = 0.2, k = 0.8) {
    r = d / 2;
    w = k * r;                                    // diamond width where it meets the circle
    zc = sqrt(r * r - (w / 2) * (w / 2));         // height of that chord
    union() {
        circle(r = r, $fn = 48);
        intersection() {
            translate([0, zc]) rotate(45) square(w / sqrt(2), center = true);
            translate([-w, 0]) square([2 * w, r + layer_h]);
        }
    }
}

module bridged_hole(d, l, layer_h = 0.2, k = 0.8, center = true) {
    translate([center ? -l / 2 : 0, 0, 0])
        rotate([90, 0, 90]) linear_extrude(height = l) bridged_hole_2d(d, layer_h, k);
}

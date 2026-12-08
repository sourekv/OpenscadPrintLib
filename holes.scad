// holes.scad - holes that print without supports (FDM)
//
// All modules are NEGATIVES: subtract them with difference(). Units mm.
//
// Usage: link this folder into the OpenSCAD user library folder as
// Documents/OpenSCAD/libraries/OpenscadPrintLib (see README), then in any model:
//     use <OpenscadPrintLib/holes.scad>
// OpenSCAD finds it without a path, in the GUI and on the command line.

// ---------------------------------------------------------------------------
// Counterbore opening on the BED side (e.g. bolt heads under a base plate),
// printed without supports and without a sacrificial layer.
//
// Above the wide bore come two bridge layers:
//   layer 1: slot d_small x d_large  -> two bridges span the wide bore along X
//   layer 2: square d_small x d_small -> bridges across the slot along Y
// then the narrow hole. Every overhang is a straight bridge anchored on both
// ends, the hole stays open (no drilling).
//
// h_large must be a multiple of layer_h (counted from the bed), otherwise the
// bridge layers fall between slicer layers. rot turns the bridge directions.
// Wide end at z = 0, narrow hole goes up to h_total.
module bridged_counterbore(d_small, d_large, h_large, h_total, layer_h = 0.2, rot = 0, fn = 48) {
    rotate([0, 0, rot]) union() {
        cylinder(h = h_large, d = d_large, $fn = fn);
        translate([0, 0, h_large + layer_h / 2])
            cube([d_small, d_large, layer_h + 0.002], center = true);
        translate([0, 0, h_large + layer_h * 1.5])
            cube([d_small, d_small, layer_h + 0.002], center = true);
        translate([0, 0, h_large + layer_h * 2 - 0.001])
            cylinder(h = h_total - h_large - layer_h * 2 + 0.001, d = d_small, $fn = fn);
    }
}

// ---------------------------------------------------------------------------
// Horizontal hole as a teardrop: a circle with a 45-degree point on top, so the
// roof is self-supporting. Axis along X, point toward +Z, centred on the axis.
// flat = true cuts the point at the circle's top (bolt still guided, less gap).
module teardrop_2d(d, flat = false) {
    r = d / 2;
    hull() {
        circle(r = r, $fn = 48);
        if (flat)
            translate([-r * tan(22.5), 0]) square([2 * r * tan(22.5), r]);
        else
            polygon([[-r * cos(45), r * sin(45)], [r * cos(45), r * sin(45)], [0, r * sqrt(2)]]);
    }
}

module teardrop_hole(d, l, flat = false, center = true) {
    translate([center ? -l / 2 : 0, 0, 0])
        rotate([90, 0, 90]) linear_extrude(height = l) teardrop_2d(d, flat);
}

// ---------------------------------------------------------------------------
// Horizontal hole, variant 2: round hole with a one-layer bridge on top.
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

// ---------------------------------------------------------------------------
// Square nut pocket (DIN 562) opening sideways (+Y) from the bolt axis.
// Bolt axis along Z through the origin, nut centred at z = 0.
// Clearances for M3: s = 5.8 (nut 5.5), t = 2.2 (nut 1.8).
// Print with the pocket opening facing up or sideways; the pocket roof is a
// short bridge of width s.
module square_nut_pocket(s = 5.8, t = 2.2, open_len = 10) {
    translate([-s / 2, -s / 2, -t / 2]) cube([s, s / 2 + open_len, t]);
}

// Hex nut trap, vertical bolt axis, nut flat on the bed side (no overhang).
module hex_nut_trap(af = 5.7, h = 2.6) {
    cylinder(d = af / cos(30), h = h, $fn = 6);
}

// ---------------------------------------------------------------------------
// 90-degree countersink opening on the BED side: the cone is a 45-degree
// overhang, prints without supports. Wide end at z = 0.
// sink lowers the head below the surface.
module countersink_bed(d_head, d_hole, h_total, sink = 0.3, fn = 48) {
    union() {
        translate([0, 0, -0.01]) cylinder(d = d_head, h = sink + 0.01, $fn = fn);
        translate([0, 0, sink - 0.001]) cylinder(d1 = d_head, d2 = 0, h = d_head / 2, $fn = fn);
        cylinder(d = d_hole, h = h_total, $fn = fn);
    }
}

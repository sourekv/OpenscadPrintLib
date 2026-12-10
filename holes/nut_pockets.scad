// holes/nut_pockets.scad - nut pockets and traps with their bolt holes, no supports (FDM)
// Negatives: subtract with difference(). Units mm.
//     use <OpenscadPrintLib/holes/nut_pockets.scad>
//
// Every module includes the bolt hole (d, total length l) and prints without
// supports: where the bolt hole starts above a flat pocket roof, two one-layer
// bridge cuts (slot d wide, then square d x d) make it a hanging hole, as in
// bridged_counterbore. layer_h = slicer layer height.
// Lead-in chamfer c (45 degrees, default 0.5; square nuts: none) widens the mouth where the nut
// goes in; c = 0: none. The lead-in is built square to the pocket axis: use
// it only where the mouth is on a flat face perpendicular to that axis. On a
// sloped face it comes out lopsided and does not look good: use c = 0 there.

use <bridged_hole.scad>

np_e = 0.01;

module nut_hex_2d(af) circle(d = af / cos(30), $fn = 6);   // corners toward +-X

// Two one-layer bridge cuts above a flat roof at z = 0 (bolt axis Z):
// layer 1 slot d wide along X inside the pocket outline (2D children),
// layer 2 square d x d. The round hole starts at z = 2 * layer_h.
module nut_hanging_layers(d, layer_h) {
    translate([0, 0, -np_e]) linear_extrude(height = layer_h + np_e) intersection() {
        children();
        square([1000, d], center = true);
    }
    translate([0, 0, layer_h - np_e]) linear_extrude(height = layer_h + 2 * np_e) square(d, center = true);
}

// Lead-in from outline a (at z = 0) to outline b (at z = c), as a hull.
module nut_lead_in(c) {
    hull() {
        linear_extrude(height = np_e) children(0);
        translate([0, 0, c]) linear_extrude(height = np_e) children(1);
    }
}

// Hex nut trap, nut entered along the bolt axis. Three styles, in print
// orientation:
//   "bottom" (default) - mouth on the bed face at z = 0, pocket up to h,
//       hanging-hole bridge layers on the pocket roof, bolt hole up to z = l.
//   "top"  - mouth on the top face at z = 0, pocket down to -h, bolt hole
//       down to z = -l. No overhang, no bridges.
//   "side" - mouth on a side face at x = 0, bolt axis along +X at z = 0,
//       pocket to x = h (a flat on top: the roof is a short bridge), bolt
//       hole to x = l as bridged_hole ("tangent").
// M3 DIN 934 (5.5 x 2.4): af = 5.7 across flats, h = 2.6 (with clearance).
// "bottom": h should be a multiple of layer_h so the bridges fall on layers.
module hex_nut_trap(style = "bottom", af = 5.7, h = 2.6, c = 0.5, d = 3.4, l = 10,
                    layer_h = 0.2) {
    assert(style == "bottom" || style == "top" || style == "side",
           "hex_nut_trap: style must be \"bottom\", \"top\" or \"side\"");
    if (style == "bottom") {
        linear_extrude(height = h) nut_hex_2d(af);
        if (c > 0) nut_lead_in(c) { nut_hex_2d(af + 2 * c); nut_hex_2d(af); }
        translate([0, 0, h]) nut_hanging_layers(d, layer_h) nut_hex_2d(af);
        translate([0, 0, h + 2 * layer_h - np_e]) cylinder(d = d, h = l - h - 2 * layer_h + np_e, $fn = 48);
    } else if (style == "top") {
        mirror([0, 0, 1]) {
            linear_extrude(height = h) nut_hex_2d(af);
            if (c > 0) nut_lead_in(c) { nut_hex_2d(af + 2 * c); nut_hex_2d(af); }
            translate([0, 0, h - np_e]) cylinder(d = d, h = l - h + np_e, $fn = 48);
        }
    } else {
        // local frame: axis Z, corners toward +-Y; rotate([0, 90, 0]) turns
        // local Z into +X and keeps the flats on top and bottom
        rotate([0, 90, 0]) {
            linear_extrude(height = h) rotate(30) nut_hex_2d(af);
            if (c > 0) nut_lead_in(c) { rotate(30) nut_hex_2d(af + 2 * c); rotate(30) nut_hex_2d(af); }
        }
        translate([h - np_e, 0, 0]) bridged_hole(d, l - h + np_e, layer_h, center = false);
    }
}

// Nut pocket with a slot: the nut slides in through the slot (length open_len
// from the bolt axis to the outer face). Nut centred at the origin, bolt hole
// of total length l centred on it. Two orientations (orient):
//   "lying" (default) - nut lying flat, bolt axis vertical (Z), slot opening
//       sideways (+Y). Hanging-hole bridge layers on the pocket roof.
//   "standing" - nut standing, bolt axis horizontal (X), slot opening up
//       (+Z): the nut drops in from the top face. Bolt hole as bridged_hole
//       ("tangent") on both sides of the nut.
// Two nut shapes (style):
//   "hex" (default) - hex nut M3 DIN 934 (5.5 x 2.4): s = 5.7 across flats,
//       t = 2.6; flats face the slot walls, so the nut cannot turn.
//   "square" - square nut DIN 562 M3 (5.5 x 1.8): s = 5.8, t = 2.2.
// Lead-in c on the slot mouth: default 0.5 for "hex", none for "square";
// pass c to set it (c = 0 none).
// Other sizes: pass s (across flats / side) and t. "lying": t should be a
// multiple of 2 * layer_h with the nut centre on a layer boundary, so the
// bridges fall on layers.
module nut_pocket(style = "hex", s = undef, t = undef, open_len = 10, c = undef, d = 3.4,
                  l = 10, layer_h = 0.2, orient = "lying") {
    assert(style == "hex" || style == "square",
           "nut_pocket: style must be \"hex\" or \"square\"");
    assert(orient == "lying" || orient == "standing",
           "nut_pocket: orient must be \"lying\" or \"standing\"");
    ss = is_undef(s) ? (style == "hex" ? 5.7 : 5.8) : s;
    tt = is_undef(t) ? (style == "hex" ? 2.6 : 2.2) : t;
    cc = is_undef(c) ? (style == "hex" ? 0.5 : 0) : c;   // square: no lead-in by default
    module outline() {
        if (style == "hex") rotate(30) nut_hex_2d(ss);            // corners toward +-Y
        else translate([-ss / 2, -ss / 2]) square([ss, ss / 2]);
        translate([-ss / 2, 0]) square([ss, open_len]);
    }
    // the pocket in the "lying" frame: bolt along Z, slot toward +Y
    module pocket() {
        translate([0, 0, -tt / 2]) linear_extrude(height = tt) outline();
        if (cc > 0)
            translate([0, open_len, 0]) rotate([90, 0, 0])
                nut_lead_in(cc) { square([ss + 2 * cc, tt + 2 * cc], center = true); square([ss, tt], center = true); }
    }
    if (orient == "lying") {
        pocket();
        translate([0, 0, tt / 2]) nut_hanging_layers(d, layer_h) outline();
        translate([0, 0, tt / 2 + 2 * layer_h - np_e]) cylinder(d = d, h = l / 2 - tt / 2 - 2 * layer_h + np_e, $fn = 48);
        translate([0, 0, -l / 2]) cylinder(d = d, h = l / 2 - tt / 2 + np_e, $fn = 48);
    } else {
        // (x, y, z) -> (z, x, y): bolt Z -> X, slot +Y -> +Z, nut width X -> Y
        multmatrix([[0, 0, 1, 0], [1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]]) pocket();
        translate([tt / 2 - np_e, 0, 0]) bridged_hole(d, l / 2 - tt / 2 + np_e, layer_h, center = false);
        mirror([1, 0, 0])
            translate([tt / 2 - np_e, 0, 0]) bridged_hole(d, l / 2 - tt / 2 + np_e, layer_h, center = false);
    }
}

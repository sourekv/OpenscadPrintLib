// holes/nut_pockets.scad - nut pockets and traps with their bolt holes, no supports (FDM)
// Negatives: subtract with difference(). Units mm.
//     use <OpenscadPrintLib/holes/nut_pockets.scad>
//
// Every module includes the bolt hole (d, total length l) and prints without
// supports: where the bolt hole starts above a flat pocket roof, two one-layer
// bridge cuts (slot d wide, then square d x d) make it a hanging hole, as in
// bridged_counterbore. layer_h = slicer layer height.
// Lead-in chamfer c (45 degrees) widens the mouth where the nut goes in. It
// is optional, off by default (c = 0); e.g. c = 0.5. Use it only where the
// nut goes in through an opening perpendicular to the face the opening is in:
// the lead-in is built square to the pocket axis, so on a sloped face it
// comes out lopsided and does not look good.

use <bridged_hole.scad>

np_e = 0.01;

// Nut sizes with print clearance: nut_dims(style, size) = [s, t, d]
//   s = across flats (hex) / side (square) + 0.2 (hex) or 0.3 (square)
//   t = nut height + 0.2 (hex) or 0.4 (square)
//   d = bolt clearance hole (ISO 273 medium)
//   hex    M3 ISO 4032 / DIN 934 (5.5 x 2.4): [5.7, 2.6, 3.4]
//   hex    M4 ISO 4032 / DIN 934 (7 x 3.2):   [7.2, 3.4, 4.5]
//   square M3 DIN 562 (5.5 x 1.8):            [5.8, 2.2, 3.4]
//   square M4 DIN 562 (7 x 2.2):              [7.3, 2.6, 4.5]
// Explicit s / t / d (af / h / d in hex_nut_trap) override the table.
function nut_dims(style, size) =
    let(t = [["hex", "M3", [5.7, 2.6, 3.4]], ["hex", "M4", [7.2, 3.4, 4.5]],
             ["square", "M3", [5.8, 2.2, 3.4]], ["square", "M4", [7.3, 2.6, 4.5]]],
        m = [for (r = t) if (r[0] == style && r[1] == size) r[2]])
    assert(len(m) == 1, str("nut_dims: no size \"", size, "\" for style \"", style,
                            "\" (use \"M3\" or \"M4\")"))
    m[0];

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
// size = "M3" (default) or "M4" picks af, h and d from nut_dims ("M3": af =
// 5.7 across flats, h = 2.6, d = 3.4); explicit af / h / d override it.
// "bottom": h should be a multiple of layer_h so the bridges fall on layers.
module hex_nut_trap(style = "bottom", size = "M3", af = undef, h = undef, c = 0, d = undef,
                    l = 10, layer_h = 0.2) {
    assert(style == "bottom" || style == "top" || style == "side",
           "hex_nut_trap: style must be \"bottom\", \"top\" or \"side\"");
    dims = nut_dims("hex", size);
    hex_nut_trap_dims(style, is_undef(af) ? dims[0] : af, is_undef(h) ? dims[1] : h, c,
                      is_undef(d) ? dims[2] : d, l, layer_h);
}

module hex_nut_trap_dims(style, af, h, c, d, l, layer_h) {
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
//   "hex" (default) - hex nut ISO 4032 / DIN 934; flats face the slot walls,
//       so the nut cannot turn.
//   "square" - square nut DIN 562.
// size = "M3" (default) or "M4" picks s, t and d from nut_dims (see above).
// Lead-in c on the slot mouth: off by default (see the top of the file).
// Other sizes: pass s (across flats / side), t and d. "lying": t should be a
// multiple of 2 * layer_h with the nut centre on a layer boundary, so the
// bridges fall on layers.
module nut_pocket(style = "hex", size = "M3", s = undef, t = undef, open_len = 10, c = 0,
                  d = undef, l = 10, layer_h = 0.2, orient = "lying") {
    assert(style == "hex" || style == "square",
           "nut_pocket: style must be \"hex\" or \"square\"");
    assert(orient == "lying" || orient == "standing",
           "nut_pocket: orient must be \"lying\" or \"standing\"");
    dims = nut_dims(style, size);
    ss = is_undef(s) ? dims[0] : s;
    tt = is_undef(t) ? dims[1] : t;
    dd = is_undef(d) ? dims[2] : d;
    cc = c;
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
        translate([0, 0, tt / 2]) nut_hanging_layers(dd, layer_h) outline();
        translate([0, 0, tt / 2 + 2 * layer_h - np_e]) cylinder(d = dd, h = l / 2 - tt / 2 - 2 * layer_h + np_e, $fn = 48);
        translate([0, 0, -l / 2]) cylinder(d = dd, h = l / 2 - tt / 2 + np_e, $fn = 48);
    } else {
        // (x, y, z) -> (z, x, y): bolt Z -> X, slot +Y -> +Z, nut width X -> Y
        multmatrix([[0, 0, 1, 0], [1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]]) pocket();
        translate([tt / 2 - np_e, 0, 0]) bridged_hole(dd, l / 2 - tt / 2 + np_e, layer_h, center = false);
        mirror([1, 0, 0])
            translate([tt / 2 - np_e, 0, 0]) bridged_hole(dd, l / 2 - tt / 2 + np_e, layer_h, center = false);
    }
}

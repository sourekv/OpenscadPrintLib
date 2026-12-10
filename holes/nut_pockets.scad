// holes/nut_pockets.scad - nut pockets and traps, no supports (FDM)
// Negatives: subtract with difference(). Units mm.
//     use <OpenscadPrintLib/holes/nut_pockets.scad>

// Nut pocket opening sideways (+Y) from the bolt axis: the nut slides in from
// the side. Bolt axis along Z through the origin, nut centred at z = 0.
// Two shapes (style), each with its own default size (with clearance):
//   "hex"    - hex nut M3 DIN 934 (5.5 across flats, 2.4 thick):
//              s = 5.7 across flats, t = 2.6. The flats face the slot walls,
//              so the slot is s wide and the nut cannot turn in it.
//   "square" - square nut DIN 562 M3 (5.5 x 1.8): s = 5.8, t = 2.2.
// Other sizes: pass s (across flats / side) and t.
// Print with the bolt axis vertical; the pocket roof is a short bridge s wide.
module nut_pocket(style = "hex", s = undef, t = undef, open_len = 10) {
    assert(style == "hex" || style == "square",
           "nut_pocket: style must be \"hex\" or \"square\"");
    ss = is_undef(s) ? (style == "hex" ? 5.7 : 5.8) : s;
    tt = is_undef(t) ? (style == "hex" ? 2.6 : 2.2) : t;
    translate([0, 0, -tt / 2]) union() {
        if (style == "hex")
            rotate([0, 0, 30]) cylinder(d = ss / cos(30), h = tt, $fn = 6);  // corners toward +-Y
        else
            translate([-ss / 2, -ss / 2, 0]) cube([ss, ss / 2, tt]);
        translate([-ss / 2, 0, 0]) cube([ss, open_len, tt]);
    }
}

// Hex nut trap, vertical bolt axis, nut flat on the bed side (no overhang).
// Pocket from z = 0 (bed face) up to h.
// M3 DIN 934: af = 5.7 across flats, h = 2.6 (with clearance).
// c = lead-in chamfer at the mouth (45 degrees, every flat c wider at z = 0),
// helps the nut in; on the bed side it prints as a 45-degree overhang.
// c = 0: plain hex pocket.
module hex_nut_trap(af = 5.7, h = 2.6, c = 0.5) {
    module hex(a) circle(d = a / cos(30), $fn = 6);
    linear_extrude(height = h) hex(af);
    if (c > 0)
        hull() {
            linear_extrude(height = 0.01) hex(af + 2 * c);
            translate([0, 0, c]) linear_extrude(height = 0.01) hex(af);
        }
}

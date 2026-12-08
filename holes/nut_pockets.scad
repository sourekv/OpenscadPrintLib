// holes/nut_pockets.scad - nut pockets and traps, no supports (FDM)
// Negatives: subtract with difference(). Units mm.
//     use <OpenscadPrintLib/holes/nut_pockets.scad>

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

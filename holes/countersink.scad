// holes/countersink.scad - countersink on the bed side, no supports (FDM)
// Negative: subtract with difference(). Units mm.
//     use <OpenscadPrintLib/holes/countersink.scad>

// 90-degree countersink opening on the BED side: the cone is a 45-degree
// overhang, prints without supports. Wide end at z = 0.
// sink lowers the head below the surface.
// M3 countersunk (ISO 10642, head 6.0): d_head = 6.6, sink = 0.3.
module countersink_bed(d_head, d_hole, h_total, sink = 0.3, fn = 48) {
    union() {
        translate([0, 0, -0.01]) cylinder(d = d_head, h = sink + 0.01, $fn = fn);
        translate([0, 0, sink - 0.001]) cylinder(d1 = d_head, d2 = 0, h = d_head / 2, $fn = fn);
        cylinder(d = d_hole, h = h_total, $fn = fn);
    }
}

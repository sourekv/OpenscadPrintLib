// holes/countersink.scad - countersink on the bed side, no supports (FDM)
// Negative: subtract with difference(). Units mm.
//     use <OpenscadPrintLib/holes/countersink.scad>

// 90-degree countersink opening on the BED side: the cone is a 45-degree
// overhang, prints without supports. Wide end at z = 0.
// sink lowers the head below the surface.
// size = "M3" / "M4" (countersunk ISO 10642) fills in d_head and d_hole not
// given (M3: head 6.0 -> d_head 6.6, d_hole 3.4; see metric.scad):
//     countersink_bed(size = "M3", h_total = 10);

include <metric.scad>

module countersink_bed(d_head = undef, d_hole = undef, h_total = undef, sink = 0.3, fn = 48,
                       size = undef) {
    assert(!is_undef(h_total), "countersink_bed: h_total missing");
    countersink_bed_dims(metric_pick(d_head, size, function(s) countersunk_d(s), "countersink_bed: d_head"),
                         metric_pick(d_hole, size, function(s) bolt_d(s), "countersink_bed: d_hole"),
                         h_total, sink, fn);
}

module countersink_bed_dims(d_head, d_hole, h_total, sink, fn) {
    union() {
        translate([0, 0, -0.01]) cylinder(d = d_head, h = sink + 0.01, $fn = fn);
        translate([0, 0, sink - 0.001]) cylinder(d1 = d_head, d2 = 0, h = d_head / 2, $fn = fn);
        cylinder(d = d_hole, h = h_total, $fn = fn);
    }
}

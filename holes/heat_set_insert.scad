// holes/heat_set_insert.scad - hole for a heat-set threaded insert (FDM)
// Negative: subtract with difference(). Units mm.
//     use <OpenscadPrintLib/holes/heat_set_insert.scad>
//
// The mouth is at z = 0 and the hole goes up (+Z); rotate it to the face the
// insert is melted into. Behind the insert continues a free hole for the screw
// tip up to the total length l.
//
// Sizes (CNC Kitchen inserts, table insert_dims in metric.scad): size = "M2",
// "M2.5", "M3" (default), "M4", "M5", "M6", "M8" or "M10"; length =
// "standard" (default), "short" (M3 x 3, M4 x 4, M5 x 5.8) or "voron"
// (M3 x 5 x 4). Default depth = insert length + 1. Leave at least the wall
// insert_dims(size, length)[2] around the hole (M3: 1.6 mm).
//     heat_set_insert(size = "M3", l = 10);
//     heat_set_insert(size = "M4", length = "short", l = 8);
//
// Mouth in the ceiling of a cavity (printed mouth down, above a recess): pass
// span = [y_min, y_max], the cavity walls seen from the hole axis. Two bridge
// layers are added above the ceiling (slot across the cavity, then a square),
// so the hole prints open without supports or a membrane to punch through.
// Same "hanging holes" trick as bridged_counterbore (see counterbore.scad).
// rot turns the bridge direction.

include <metric.scad>

module heat_set_insert(size = "M3", l = undef, length = "standard", d = undef, depth = undef,
                       d_screw = undef, span = undef, layer_h = 0.2, rot = 0, fn = 48) {
    assert(!is_undef(l), "heat_set_insert: l (total hole length) missing");
    di = !is_undef(d) ? d : insert_dims(size, length)[1];
    hi = !is_undef(depth) ? depth : insert_dims(size, length)[0] + 1;
    ds = !is_undef(d_screw) ? d_screw : bolt_d(size);
    assert(l >= hi, str("heat_set_insert: l = ", l, " is shorter than the insert depth ", hi));
    start = is_undef(span) ? 0 : 2 * layer_h;
    rotate([0, 0, rot]) {
        if (!is_undef(span)) {
            translate([-di / 2, span[0], 0]) cube([di, span[1] - span[0], layer_h + 0.001]);
            translate([-di / 2, -di / 2, layer_h]) cube([di, di, layer_h + 0.001]);
        }
        translate([0, 0, start]) cylinder(h = hi - start, d = di, $fn = fn);
        if (l > hi)
            translate([0, 0, hi - 0.001]) cylinder(h = l - hi + 0.001, d = ds, $fn = fn);
    }
}

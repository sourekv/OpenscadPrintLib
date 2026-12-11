// holes/teardrop.scad - horizontal hole as a teardrop, no supports (FDM)
// Negative: subtract with difference(). Units mm.
//     use <OpenscadPrintLib/holes/teardrop.scad>

// A circle with a 45-degree point on top, so the roof is self-supporting.
// Axis along X, point toward +Z, centred on the axis.
// flat = true cuts the point at the circle's top (bolt still guided, less gap).
// size = "M3" / "M4" instead of d: bolt clearance hole (3.4 / 4.5, metric.scad):
//     teardrop_hole(size = "M3", l = 10);

include <metric.scad>

module teardrop_2d(d = undef, flat = false, size = undef) {
    r = metric_pick(d, size, function(s) bolt_d(s), "teardrop: d") / 2;
    hull() {
        circle(r = r, $fn = 48);
        if (flat)
            translate([-r * tan(22.5), 0]) square([2 * r * tan(22.5), r]);
        else
            polygon([[-r * cos(45), r * sin(45)], [r * cos(45), r * sin(45)], [0, r * sqrt(2)]]);
    }
}

module teardrop_hole(d = undef, l = undef, flat = false, center = true, size = undef) {
    assert(!is_undef(l), "teardrop_hole: l missing");
    translate([center ? -l / 2 : 0, 0, 0])
        rotate([90, 0, 90]) linear_extrude(height = l) teardrop_2d(d, flat, size);
}

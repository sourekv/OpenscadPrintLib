// holes/teardrop.scad - horizontal hole as a teardrop, no supports (FDM)
// Negative: subtract with difference(). Units mm.
//     use <OpenscadPrintLib/holes/teardrop.scad>

// A circle with a 45-degree point on top, so the roof is self-supporting.
// Axis along X, point toward +Z, centred on the axis.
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

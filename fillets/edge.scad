// fillets/edge.scad - round one edge of an existing part
// Negative: subtract with difference(). Units mm.
//     use <OpenscadPrintLib/fillets/edge.scad>

// Fillet of radius r along an edge of length l.
// The edge lies on the X axis from x = 0 to l (center = true: -l/2 .. l/2),
// the material is on the -Y / -Z side. Rotate and move it onto the edge.
// On a bottom edge in print orientation use chamfer_edge instead: a rounded
// bottom edge overhangs almost flat near the bed.
module fillet_edge(l, r, center = false) {
    e = 0.01;
    translate([center ? -l / 2 - e : -e, 0, 0]) difference() {
        translate([0, -r, -r]) cube([l + 2 * e, r + e, r + e]);
        translate([-e, -r, -r]) rotate([0, 90, 0]) cylinder(r = r, h = l + 4 * e);
    }
}

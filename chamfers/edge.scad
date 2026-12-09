// chamfers/edge.scad - chamfer one edge of an existing part
// Negative: subtract with difference(). Units mm.
//     use <OpenscadPrintLib/chamfers/edge.scad>

// 45-degree chamfer c along an edge of length l.
// The edge lies on the X axis from x = 0 to l (center = true: -l/2 .. l/2),
// the material is on the -Y / -Z side. Rotate and move it onto the edge.
// On a bottom edge in print orientation the chamfer is a 45-degree overhang.
module chamfer_edge(l, c, center = false) {
    e = 0.01;
    translate([center ? -l / 2 - e : -e, 0, 0])
        rotate([90, 0, 90]) linear_extrude(height = l + 2 * e)
            polygon([[-c, e], [e, e], [e, -c]]);
}

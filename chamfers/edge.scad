// chamfers/edge.scad - chamfer one edge of an existing part
// Negative: subtract with difference(). Units mm.
//     use <OpenscadPrintLib/chamfers/edge.scad>

// Chamfer along an edge of length l. Three types, as in CAD programs:
//   chamfer_edge(l, c)                  45-degree / equal-distance: c on both faces
//   chamfer_edge(l, d1 = a, d2 = b)     asymmetric / two-distance: a on face 1, b on face 2
//                                       (also chamfer_edge(l, [a, b]), as in chamfered_extrude)
//   chamfer_edge(l, d = a, angle = w)   distance and angle: a on face 1, the chamfer
//                                       meets face 1 at w degrees (b = a * tan(w))
// The edge lies on the X axis from x = 0 to l (center = true: -l/2 .. l/2),
// the material is on the -Y / -Z side:
//   face 1 = the face in the XY plane (top face), distances along -Y,
//   face 2 = the face in the XZ plane (side face), distances along -Z.
// Rotate and move it onto the edge.
// On a bottom edge in print orientation the chamfer is an overhang: the
// distance up the upright face must be at least the distance along the bed
// face (slope 45 degrees or steeper), otherwise it needs supports.
module chamfer_edge(l, c = undef, center = false, d1 = undef, d2 = undef, d = undef, angle = undef) {
    a = !is_undef(d1) ? d1 : !is_undef(d) ? d : is_list(c) ? c[0] : c;
    b = !is_undef(d2) ? d2
      : !is_undef(angle) ? a * tan(angle)
      : is_list(c) ? c[1] : a;
    assert(!is_undef(a) && a > 0, "chamfer_edge: give c, d1 (and d2), or d and angle");
    assert(is_undef(angle) || (angle > 0 && angle < 90), "chamfer_edge: angle must be between 0 and 90");
    e = 0.01;
    translate([center ? -l / 2 - e : -e, 0, 0])
        rotate([90, 0, 90]) linear_extrude(height = l + 2 * e)
            polygon([[-a, e], [e, e], [e, -b]]);
}

// chamfers/extrude.scad - extrude a 2D shape with chamfered faces
// Positive solid. Units mm.
//     use <OpenscadPrintLib/chamfers/extrude.scad>

// Extrude the CONVEX 2D children to height h with chamfered top and bottom
// edges. Each chamfer is one of three types, as in CAD programs:
//   c = 2                  45-degree / equal distance: 2 in, 2 down
//   c = [3, 1]             asymmetric / two distances: 3 in (along the top
//                          face), 1 down (along the side wall)
//   c = 3, angle = 30      distance and angle: 3 in, the chamfer meets the
//                          top face at 30 degrees (down = 3 * tan(30))
// c_bottom / angle_bottom do the same for the bottom edges (default: as the
// top; c_bottom = 0: sharp edge flat on the bed). The bottom chamfer prints
// without supports when it is at least 45 degrees steep: its "up" distance
// (second value, or angle >= 45) not smaller than its "in" distance.
// Built as a hull, so concave shapes get filled: split them into convex parts.
module chamfered_extrude(h, c, c_bottom = -1, angle = undef, angle_bottom = undef) {
    t = chamfer_in_down(c, angle);
    b = (is_num(c_bottom) && c_bottom < 0)
        ? (is_undef(angle_bottom) ? t : chamfer_in_down(t[0], angle_bottom))
        : chamfer_in_down(c_bottom, angle_bottom);
    e = 0.001;
    hull() {
        linear_extrude(height = e) offset(delta = -b[0]) children();
        translate([0, 0, b[1]]) linear_extrude(height = max(e, h - b[1] - t[1])) children();
        translate([0, 0, h - e]) linear_extrude(height = e) offset(delta = -t[0]) children();
    }
}

// [in, down] of a chamfer given as a number (45 degrees), [in, down], or a
// number with an angle to the face.
function chamfer_in_down(c, angle = undef) =
    is_list(c) ? c
    : is_undef(angle) ? [c, c]
    : [c, c * tan(angle)];

// chamfers/cube.scad - box with all edges chamfered
// Positive solid. Units mm.
//     use <OpenscadPrintLib/chamfers/cube.scad>
use <extrude.scad>
use <rect.scad>

// Box size = [x, y, z] with chamfered edges. The top and bottom edge
// chamfers take the three types of chamfered_extrude:
//   c = 2 (45 degrees), c = [in, down] (two distances), c = 3, angle = 30
// and c_bottom / angle_bottom for the bottom (default as the top, 0 = sharp).
// The vertical edges get a 45-degree chamfer of the top "in" distance.
// center = true centres it.
module chamfered_cube(size, c, c_bottom = -1, center = false, angle = undef, angle_bottom = undef) {
    vc = is_list(c) ? c[0] : c;
    translate(center ? -size / 2 : [0, 0, 0])
        chamfered_extrude(size[2], c, c_bottom, angle, angle_bottom)
            chamfered_rect([size[0], size[1]], vc);
}

// chamfers/cube.scad - box with all edges chamfered at 45 degrees
// Positive solid. Units mm.
//     use <OpenscadPrintLib/chamfers/cube.scad>
use <extrude.scad>
use <rect.scad>

// Box size = [x, y, z]; vertical and top edges chamfered by c, bottom edges by
// c_bottom (default c, 0 = sharp on the bed). center = true centres it.
module chamfered_cube(size, c, c_bottom = -1, center = false) {
    translate(center ? -size / 2 : [0, 0, 0])
        chamfered_extrude(size[2], c, c_bottom) chamfered_rect([size[0], size[1]], c);
}

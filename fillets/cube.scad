// fillets/cube.scad - box with rounded edges
// Positive solid. Units mm.
//     use <OpenscadPrintLib/fillets/cube.scad>
use <extrude.scad>
use <rect.scad>

// Box size = [x, y, z]; vertical and top edges rounded by r. Bottom edges:
// "chamfer" (default, 45 degrees, no supports), "tangent" (rounded, no
// supports), "round" or "sharp", see rounded_extrude. center = true centres it.
module rounded_cube(size, r, bottom = "chamfer", center = false) {
    translate(center ? -size / 2 : [0, 0, 0])
        rounded_extrude(size[2], r, bottom) rounded_rect([size[0], size[1]], r);
}

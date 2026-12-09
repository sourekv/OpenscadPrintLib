// chamfers/rect.scad - 2D rectangle with chamfered (cut) corners
// Units mm.
//     use <OpenscadPrintLib/chamfers/rect.scad>

// Rectangle size = [x, y] with each corner cut at 45 degrees by c
// (an octagon-like outline). center = true centres it on the origin.
module chamfered_rect(size, c, center = false) {
    x = size[0];
    y = size[1];
    translate(center ? [-x / 2, -y / 2] : [0, 0])
        polygon([[c, 0], [x - c, 0], [x, c], [x, y - c],
                 [x - c, y], [c, y], [0, y - c], [0, c]]);
}

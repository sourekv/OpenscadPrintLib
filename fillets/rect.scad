// fillets/rect.scad - 2D rectangle with rounded corners
// Units mm.
//     use <OpenscadPrintLib/fillets/rect.scad>

// Rectangle size = [x, y] with each corner rounded by radius r.
// center = true centres it on the origin.
module rounded_rect(size, r, center = false) {
    translate(center ? [-size[0] / 2, -size[1] / 2] : [0, 0])
        offset(r = r) offset(delta = -r) square([size[0], size[1]]);
}

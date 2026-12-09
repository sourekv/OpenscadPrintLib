// chamfers/extrude.scad - extrude a 2D shape with 45-degree chamfered faces
// Positive solid. Units mm.
//     use <OpenscadPrintLib/chamfers/extrude.scad>

// Extrude the CONVEX 2D children to height h; the edges of the top face get a
// 45-degree chamfer c, the edges of the bottom face c_bottom (default c,
// 0 = sharp). A 45-degree bottom chamfer prints without supports.
// Built as a hull, so concave shapes get filled: split them into convex parts.
module chamfered_extrude(h, c, c_bottom = -1) {
    cb = c_bottom < 0 ? c : c_bottom;
    e = 0.001;
    hull() {
        linear_extrude(height = e) offset(delta = -cb) children();
        translate([0, 0, cb]) linear_extrude(height = max(e, h - cb - c)) children();
        translate([0, 0, h - e]) linear_extrude(height = e) offset(delta = -c) children();
    }
}

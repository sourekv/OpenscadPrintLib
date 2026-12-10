// chamfers/demo.scad - open this file in OpenSCAD (F5 preview, F6 render).
// One test piece per chamfer type, spaced apart, in print orientation
// (bottom on the bed).
use <all.scad>

size = [30, 20, 12];   // box size
px = 45;               // spacing in X (gap = px - size.x)
py = 35;               // spacing in Y (gap = py - size.y)

// For the README previews (render_previews.ps1): only = name of one piece.
only = "all";
// (a single piece goes through a dummy difference, so every preview gets the
// same render colour as the pieces made by subtraction)
module piece(name)
    if (only == name) difference() { children(); translate([1000, 0, 0]) cube(0.01); }
    else if (only == "all") children();

// piece centred on its grid cell in XY, bottom on the bed
module cell(col, row) translate([col * px, -row * py, 0]) children();
module box_at(col, row) cell(col, row) translate([-size.x / 2, -size.y / 2, 0]) children();

// row 0: chamfered_cube, the three chamfer types on the top edges
piece("cube_45") box_at(0, 0) chamfered_cube(size, 3);                                // 45 degrees, equal distance 3
piece("cube_two_distances") box_at(1, 0) chamfered_cube(size, [5, 1.5], [1, 2]);                 // two distances 5 in / 1.5 down;
                                                                    // bottom 1 in / 2 up (steeper than 45)
piece("cube_angle") box_at(2, 0) chamfered_cube(size, 4, 0, angle = 30);                 // 4 in at 30 degrees, sharp bottom

// row 1: chamfered_cube with sharp bottom, chamfered_extrude, chamfered_rect
piece("cube_sharp_bottom") box_at(0, 1) chamfered_cube(size, 2, 0);                             // sharp bottom edge flat on the bed
piece("extrude") cell(1, 1) chamfered_extrude(size.z, 1.5) circle(d = 20, $fn = 8);   // convex 2D outline
piece("rect") cell(2, 1) linear_extrude(height = 2) chamfered_rect([size.x, size.y], 5, center = true);  // 2D cut corners

// row 2: chamfer_edge, the three types on the top front edge of plain boxes
// (the negative is mirrored: its material side is -Y by default)
module edge_box() difference() {
    cube(size);
    translate([0, 0, size.z]) mirror([0, 1, 0]) children();
}
piece("edge_45") box_at(0, 2) edge_box() chamfer_edge(size.x, 4);                     // 45 degrees, equal distance 4
piece("edge_two_distances") box_at(1, 2) edge_box() chamfer_edge(size.x, d1 = 6, d2 = 2);        // two distances 6 / 2
piece("edge_angle") box_at(2, 2) edge_box() chamfer_edge(size.x, d = 4, angle = 30);     // distance 4 at 30 degrees

// fillets/demo.scad - open this file in OpenSCAD (F5 preview, F6 render).
// One test piece per fillet type, spaced apart, in print orientation
// (bottom on the bed).
use <all.scad>
$fn = 48;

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

// row 0: rounded_cube with the three bottom edge types
piece("cube_chamfer") box_at(0, 0) rounded_cube(size, 3);                // bottom 45-degree chamfer (default, no supports)
piece("cube_round") box_at(1, 0) rounded_cube(size, 3, "round");       // rounded bottom edges
piece("cube_sharp") box_at(2, 0) rounded_cube(size, 3, "sharp");       // sharp bottom edges

// row 1: rounded_extrude, fillet_edge, rounded_rect
piece("extrude") cell(0, 1) rounded_extrude(size.z, 3) circle(d = 20);            // convex 2D outline, rounded top
piece("edge") box_at(1, 1) difference() {                                       // plain box, top front edge rounded
    cube(size);
    translate([0, 0, size.z]) mirror([0, 1, 0]) fillet_edge(size.x, 5);
}
piece("rect") cell(2, 1) linear_extrude(height = 2) rounded_rect([size.x, size.y], 5, center = true);  // 2D rounded corners

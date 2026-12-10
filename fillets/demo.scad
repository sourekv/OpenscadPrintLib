// fillets/demo.scad - open this file in OpenSCAD (F5 preview, F6 render).
// One test piece per fillet type, spaced apart, in print orientation
// (bottom on the bed).
use <all.scad>
$fn = 48;

size = [30, 20, 12];   // box size
px = 45;               // spacing in X (gap = px - size.x)
py = 35;               // spacing in Y (gap = py - size.y)

// For the README previews (render_previews.ps1): only = name of one piece.
// The script first exports part = "remnant" (the plain body minus the piece,
// i.e. what the fillets cut away) to an STL, then renders the plain body
// minus that imported STL (remnant_stl): OpenSCAD colours faces of an
// imported mesh that was subtracted yellow, so the rounded faces stand out.
only = "all";
part = "piece";
remnant_stl = "";
// piece(name) { the piece; the same body without fillets; }
// highlight = false: drawn through a dummy difference, all in one colour.
module piece(name, highlight = true)
    if (only == "all") children(0);
    else if (only == name) {
        if (!highlight) difference() { children(0); translate([1000, 0, 0]) cube(0.01); }
        else if (part == "remnant") difference() { children(1); children(0); }
        else if (remnant_stl != "") difference() { children(1); import(remnant_stl); }
        else children(0);
    }

// piece centred on its grid cell in XY, bottom on the bed
// (a single piece stays where it is built, so the remnant STL lines up)
module cell(col, row)
    if (only == "all") translate([col * px, -row * py, 0]) children(); else children();
module box_at(col, row)
    if (only == "all") cell(col, row) translate([-size.x / 2, -size.y / 2, 0]) children(); else children();

// row 0: rounded_cube with the three bottom edge types
box_at(0, 0) piece("cube_chamfer") {
    rounded_cube(size, 3);                           // bottom 45-degree chamfer (default, no supports)
    cube(size); }
box_at(1, 0) piece("cube_round") {
    rounded_cube(size, 3, "round");                  // rounded bottom edges
    cube(size); }
box_at(2, 0) piece("cube_sharp") {
    rounded_cube(size, 3, "sharp");                  // sharp bottom edges
    cube(size); }

// row 1: rounded_extrude, fillet_edge, rounded_rect
// (no highlight here: CGAL cannot subtract the thin layers of the hull)
cell(0, 1) piece("extrude", highlight = false) {
    rounded_extrude(size.z, 3) circle(d = 20);       // convex 2D outline, rounded top
    linear_extrude(height = size.z) circle(d = 20); }
box_at(1, 1) piece("edge") {
    difference() {                                   // plain box, top front edge rounded
        cube(size);
        translate([0, 0, size.z]) mirror([0, 1, 0]) fillet_edge(size.x, 5);
    }
    cube(size); }
cell(2, 1) piece("rect") {
    linear_extrude(height = 2) rounded_rect([size.x, size.y], 5, center = true);  // 2D rounded corners
    linear_extrude(height = 2) square([size.x, size.y], center = true); }

// chamfers/demo.scad - open this file in OpenSCAD (F5 preview, F6 render).
// One test piece per chamfer type, spaced apart, in print orientation
// (bottom on the bed).
use <all.scad>

size = [30, 20, 12];   // box size
px = 45;               // spacing in X (gap = px - size.x)
py = 35;               // spacing in Y (gap = py - size.y)

// For the README previews (render_previews.ps1): only = name of one piece,
// or "all" for the whole grid. The script first exports part = "remnant"
// (the plain bodies minus the pieces, i.e. what the chamfers cut away) to an
// STL, then renders the plain bodies minus that imported STL (remnant_stl):
// OpenSCAD colours faces of an imported mesh that was subtracted yellow, so
// the chamfer faces stand out.
only = "all";
part = "piece";
remnant_stl = "";
$pos = [0, 0, 0];   // where the current piece sits (to place the remnant STL)

// piece(name) { the piece; the same body without chamfers; }
// highlight = false: no yellow faces, the piece is drawn as it is.
module piece(name, highlight = true)
    if (only == "all" || only == name) {
        if (part == "remnant") {
            if (highlight || only == name) difference() { children(1); children(0); }
        } else if (highlight && remnant_stl != "")
            difference() { children(1); translate(-$pos) import(remnant_stl); }
        else if (only == name)   // dummy difference: same colour as the others
            difference() { children(0); translate([1000, 0, 0]) cube(0.01); }
        else children(0);
    }

// piece centred on its grid cell in XY, bottom on the bed
// (a single piece stays where it is built)
module cell(col, row)
    let(t = only == "all" ? [col * px, -row * py, 0] : [0, 0, 0])
        translate(t) let($pos = $pos + t) children();
module box_at(col, row)
    cell(col, row) let(t = only == "all" ? [-size.x / 2, -size.y / 2, 0] : [0, 0, 0])
        translate(t) let($pos = $pos + t) children();
module octagon() circle(d = 20, $fn = 8);

// row 0: chamfered_cube, the three chamfer types on the top edges
box_at(0, 0) piece("cube_45") {
    chamfered_cube(size, 3);                         // 45 degrees, equal distance 3
    cube(size); }
box_at(1, 0) piece("cube_two_distances") {
    chamfered_cube(size, [5, 1.5], [1, 2]);          // two distances 5 in / 1.5 down;
    cube(size); }                                    // bottom 1 in / 2 up (steeper than 45)
box_at(2, 0) piece("cube_angle") {
    chamfered_cube(size, 4, 0, angle = 30);          // 4 in at 30 degrees, sharp bottom
    cube(size); }

// row 1: chamfered_cube with sharp bottom, chamfered_extrude, chamfered_rect
box_at(0, 1) piece("cube_sharp_bottom") {
    chamfered_cube(size, 2, 0);                      // sharp bottom edge flat on the bed
    cube(size); }
cell(1, 1) piece("extrude") {
    chamfered_extrude(size.z, 1.5) octagon();        // convex 2D outline
    linear_extrude(height = size.z) octagon(); }
cell(2, 1) piece("rect") {
    linear_extrude(height = 2) chamfered_rect([size.x, size.y], 5, center = true);  // 2D cut corners
    linear_extrude(height = 2) square([size.x, size.y], center = true); }

// row 2: chamfer_edge, the three types on the top front edge of plain boxes
// (the negative is mirrored: its material side is -Y by default)
module edge_box() difference() {
    cube(size);
    translate([0, 0, size.z]) mirror([0, 1, 0]) children();
}
box_at(0, 2) piece("edge_45") {
    edge_box() chamfer_edge(size.x, 4);              // 45 degrees, equal distance 4
    cube(size); }
box_at(1, 2) piece("edge_two_distances") {
    edge_box() chamfer_edge(size.x, d1 = 6, d2 = 2); // two distances 6 / 2
    cube(size); }
box_at(2, 2) piece("edge_angle") {
    edge_box() chamfer_edge(size.x, d = 4, angle = 30);  // distance 4 at 30 degrees
    cube(size); }

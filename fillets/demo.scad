// fillets/demo.scad - open this file in OpenSCAD (F5 preview, F6 render).
// One test piece per fillet type, spaced apart, in print orientation
// (bottom on the bed).
use <all.scad>
$fn = 48;

size = [30, 20, 12];   // box size
px = 45;               // spacing in X (gap = px - size.x)
py = 50;               // spacing in Y (room for the labels)

// For the README previews (render_previews.ps1): only = name of one piece,
// or "all" for the whole grid. The script first exports part = "remnant"
// (the plain bodies minus the pieces, i.e. what the fillets cut away) to an
// STL, then renders the plain bodies minus that imported STL (remnant_stl):
// OpenSCAD colours faces of an imported mesh that was subtracted yellow, so
// the fillet faces stand out.
only = "all";
part = "piece";
remnant_stl = "";

// Labels: a loose tag in front of each piece (not joined to it, so the bottom
// edge stays free) with the module, type and size engraved.
// labels = false: pieces only.
labels = true;
tag = [36, 14, 1.2];   // width, depth, thickness
gap = 2;               // piece to tag
body = "#3f9aa3";      // colours, F5 preview only
cut = "#ffc400";

module label(lines) translate([0, -size.y / 2 - gap - tag.y / 2, 0]) difference() {
    color(body) translate([-tag.x / 2, -tag.y / 2, 0]) cube(tag);
    color("white") translate([0, 0, tag.z - 0.6]) linear_extrude(height = 1)
        for (i = [0 : len(lines) - 1])
            translate([0, ((len(lines) - 1) / 2 - i) * 4.3])
                text(lines[i], size = 2.8, font = "Liberation Sans:style=Bold",
                     halign = "center", valign = "center", $fn = 12);
}

$pos = [0, 0, 0];   // where the current piece sits (to place the remnant STL)

// piece(name) { the piece; the same body without fillets; }
// highlight = false: no yellow faces, the piece is drawn as it is.
module piece(name, highlight = true)
    if (only == "all" || only == name) {
        if (part == "remnant") {
            if (highlight || only == name) difference() { children(1); children(0); }
        } else if (highlight && remnant_stl != "")
            difference() { color(body) children(1); color(cut) translate(-$pos) import(remnant_stl); }
        else if (only == name)   // dummy difference: same colour as the others
            difference() { children(0); translate([1000, 0, 0]) cube(0.01); }
        else color(body) children(0);
    }

// piece centred on its grid cell in XY, bottom on the bed
// (a single piece stays where it is built)
module cell(col, row, lines)
    let(t = only == "all" ? [col * px, -row * py, 0] : [0, 0, 0])
        translate(t) {
            let($pos = $pos + t) children();
            if (only == "all" && labels && part == "piece") label(lines);
        }
module box_at(col, row, lines)
    cell(col, row, lines) let(t = only == "all" ? [-size.x / 2, -size.y / 2, 0] : [0, 0, 0])
        translate(t) let($pos = $pos + t) children();
// row 0: rounded_cube with the four bottom edge types
box_at(0, 0, ["rounded_cube", "bottom chamfer", "r = 3"])
    piece("cube_chamfer") {
    rounded_cube(size, 3);                           // bottom 45-degree chamfer (default, no supports)
    cube(size); }
box_at(1, 0, ["rounded_cube", "bottom round", "r = 3"])
    piece("cube_round") {
    rounded_cube(size, 3, "round");                  // rounded bottom edges
    cube(size); }
box_at(2, 0, ["rounded_cube", "bottom sharp", "r = 3"])
    piece("cube_sharp") {
    rounded_cube(size, 3, "sharp");                  // sharp bottom edges
    cube(size); }
box_at(3, 0, ["rounded_cube", "bottom tangent", "r = 3"])
    piece("cube_tangent") {
    rounded_cube(size, 3, "tangent");                // rounded bottom, 45-degree start (no supports)
    cube(size); }

// row 1: rounded_extrude, fillet_edge, rounded_rect
// (no highlight here: CGAL cannot subtract the thin layers of the hull)
cell(0, 1, ["rounded_extrude", "bottom chamfer", "r = 3"])
    piece("extrude", highlight = false) {
    rounded_extrude(size.z, 3) circle(d = 20);       // convex 2D outline, rounded top
    linear_extrude(height = size.z) circle(d = 20); }
box_at(1, 1, ["fillet_edge", "r = 5"])
    piece("edge") {
    difference() {                                   // plain box, top front edge rounded
        cube(size);
        translate([0, 0, size.z]) mirror([0, 1, 0]) fillet_edge(size.x, 5);
    }
    cube(size); }
cell(2, 1, ["rounded_rect", "2D corners", "r = 5"])
    piece("rect") {
    linear_extrude(height = 2) rounded_rect([size.x, size.y], 5, center = true);  // 2D rounded corners
    linear_extrude(height = 2) square([size.x, size.y], center = true); }

// previews/fillet_bottom_sections.scad - bottom edge profiles of rounded_cube for the README
// Vertical cut through the bottom left corner of rounded_cube(size, r = 4,
// bottom = ...), print orientation: the bed is at the bottom. Red on "round":
// the gap under the arc where it is flatter than 45 degrees (supports there).
// Rendered by render_previews.ps1 (--preview, so the colours show).
use <../fillets/cube.scad>

r = 4;
size = [20, 20, 12];
win = [7, 7];        // shown window at the corner
styles = ["chamfer", "tangent", "round", "sharp"];
pitch = 10;
lw = 0.06;           // line width of the marks

// XZ profile at y = size.y / 2, cropped to the bottom left corner
module profile(style)
    render() intersection() {
        projection(cut = true) rotate([-90, 0, 0]) translate([0, -size.y / 2, 0])
            rounded_cube(size, r, style, $fn = 96);
        square(win);
    }

for (i = [0 : 3]) translate([i * pitch, 0]) {
    color("SteelBlue")
        profile(styles[i]);
    color("Black") translate([win.x / 2, -1.6]) text(str("\"", styles[i], "\""), size = 0.8, halign = "center");
}

// "round": below the 45-degree point the arc overhangs flatter than 45
// degrees; the slicer fills the red gap under it with supports. "tangent"
// fills it with material instead: a straight 45-degree slope.
color("Red") translate([2 * pitch, 0])
    render() difference() { profile("tangent"); profile("round"); }

// bed line under all profiles
color("Black") translate([-1.5, -lw]) square([3 * pitch + win.x + 1.5, lw]);

// marks on "tangent": the straight 45-degree part, 0.29 r high, meets the bed 0.59 r in
f = 2 * r * (1 - cos(45));   // 0.59 r
z = r * (1 - sin(45));       // 0.29 r
color("Black") translate([pitch, 0]) {
    translate([-0.6, 0]) square([lw, z]);
    translate([-0.8, -lw / 2]) square([0.4, lw]);
    translate([-0.8, z - lw / 2]) square([0.4, lw]);
    translate([-0.9, z / 2]) text("0.29 r", size = 0.45, halign = "right", valign = "center");
    translate([0, -0.6]) square([f, lw]);
    translate([-lw / 2, -0.8]) square([lw, 0.4]);
    translate([f - lw / 2, -0.8]) square([lw, 0.4]);
    translate([f + 0.2, -0.6]) text("0.59 r", size = 0.45, valign = "center");
}

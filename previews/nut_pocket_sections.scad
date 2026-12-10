// previews/nut_pocket_sections.scad - sections of nut_pocket for the README
// Section at nut height: left "hex" (M3 DIN 934, default), right "square" (DIN 562).
// The nut slides in from the open side (top of the picture, +Y).
// Rendered by render_previews.ps1.
use <../holes/nut_pockets.scad>

for (i = [0:1]) translate([i * 14, 0]) {
    difference() {
        translate([-6, -6]) square([12, 12]);
        projection(cut = true) nut_pocket(["hex", "square"][i], open_len = 6);
        circle(d = 3.4, $fn = 48);
    }
    translate([0, -8]) text(["hex", "square"][i], size = 1.2, halign = "center");
}

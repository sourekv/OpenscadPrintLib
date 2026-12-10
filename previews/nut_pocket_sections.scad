// previews/nut_pocket_sections.scad - sections of nut_pocket for the README
// Top row, orient = "lying": section at nut height, the nut slides in from the
// top of the picture (+Y).
// Bottom row, orient = "standing", seen along the bolt (print orientation, up =
// up): section through the nut (the nut drops in from the top face) and
// through the bolt hole next to it.
// Left "hex" (M3 DIN 934, default), right "square" (DIN 562).
// Rendered by render_previews.ps1.
use <../holes/nut_pockets.scad>

styles = ["hex", "square"];

// lying
for (i = [0:1]) translate([i * 28 + 7, 0]) {
    difference() {
        translate([-6, -6]) square([12, 12]);
        projection(cut = true) nut_pocket(styles[i], open_len = 6, l = 12);
    }
    translate([0, -8]) text(styles[i], size = 1.2, halign = "center");
}
translate([-3, 0]) text("lying", size = 1.2, halign = "right", valign = "center");

// standing: section plane x = x0 of the block with the pocket, turned so that
// Y goes right and Z goes up
module standing_cut(style, x0)
    rotate(-90) projection(cut = true) rotate([0, -90, 0]) translate([-x0, 0, 0])
        difference() {
            translate([-8, -6, -6]) cube([16, 12, 12]);
            nut_pocket(style, open_len = 6.01, l = 16.02, orient = "standing");
        }

for (i = [0:1]) translate([i * 28, -22]) {
    standing_cut(styles[i], 0);
    translate([14, 0]) standing_cut(styles[i], 3);
    translate([0, -8]) text("nut", size = 1.2, halign = "center");
    translate([14, -8]) text("bolt hole", size = 1.2, halign = "center");
    translate([7, -10.5]) text(styles[i], size = 1.2, halign = "center");
}
translate([-10, -22]) text("standing", size = 1.2, halign = "right", valign = "center");

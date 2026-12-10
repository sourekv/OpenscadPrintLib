// previews/bridged_hole_sections.scad - cross-sections of bridged_hole for the README
// Left "tangent" (default), right "diamond"; top d = 6, bottom d = 3.4; layer 0.2.
// Print orientation: up = up. Rendered by render_previews.ps1.
use <../holes/bridged_hole.scad>

layer_h = 0.2;

for (i = [0:1]) for (j = [0:1]) translate([i * 12, j * 11]) {
    difference() {
        square([10, 9.5], center = true);
        bridged_hole_2d([3.4, 6][j], layer_h, style = ["tangent", "diamond"][i]);
    }
}
for (i = [0:1])
    translate([i * 12, -6.5]) text(["tangent", "diamond"][i], size = 1.2, halign = "center");
for (j = [0:1])
    translate([-6, j * 11]) text(str("d ", [3.4, 6][j]), size = 1.2, halign = "right", valign = "center");

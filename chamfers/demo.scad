// chamfers/demo.scad - open this file in OpenSCAD (F5 preview, F6 render).
// Every chamfer module side by side, in print orientation (bottom on the bed).
use <all.scad>

// box, 45-degree chamfers on all edges
chamfered_cube([30, 20, 12], 2);

// box with a sharp bottom edge (sits flat on the bed)
translate([40, 0, 0]) chamfered_cube([30, 20, 12], 2, 0);

// convex 2D outline extruded with chamfers
translate([95, 10, 0]) chamfered_extrude(12, 1.5) circle(d = 20, $fn = 8);

// plain block with one top edge chamfered afterwards
translate([0, 30, 0]) difference() {
    cube([30, 20, 12]);
    translate([0, 20, 12]) chamfer_edge(30, 4);
}

// the three edge chamfer types on the top back edges of plain blocks:
// equal distance 4, two distances 6 / 2, distance 4 at 30 degrees
translate([80, 30, 0]) difference() {
    cube([20, 20, 12]);
    translate([0, 20, 12]) chamfer_edge(20, 4);
}
translate([105, 30, 0]) difference() {
    cube([20, 20, 12]);
    translate([0, 20, 12]) chamfer_edge(20, d1 = 6, d2 = 2);
}
translate([130, 30, 0]) difference() {
    cube([20, 20, 12]);
    translate([0, 20, 12]) chamfer_edge(20, d = 4, angle = 30);
}

// the three chamfer types on whole boxes (top edges):
// equal 3, two distances 5 in / 1.5 down, 4 in at 30 degrees;
// bottom 1 in / 2 up (steeper than 45 degrees, prints without supports)
translate([0, 60, 0]) chamfered_cube([30, 20, 12], 3);
translate([40, 60, 0]) chamfered_cube([30, 20, 12], [5, 1.5], [1, 2]);
translate([80, 60, 0]) chamfered_cube([30, 20, 12], 4, 0, angle = 30);

// 2D outline with cut corners
translate([40, 30, 0]) linear_extrude(height = 2) chamfered_rect([30, 20], 5);

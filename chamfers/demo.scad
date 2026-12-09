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

// 2D outline with cut corners
translate([40, 30, 0]) linear_extrude(height = 2) chamfered_rect([30, 20], 5);

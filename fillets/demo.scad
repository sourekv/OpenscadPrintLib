// fillets/demo.scad - open this file in OpenSCAD (F5 preview, F6 render).
// Every fillet module side by side, in print orientation (bottom on the bed).
use <all.scad>
$fn = 48;

// box, rounded edges, 45-degree chamfer at the bottom (prints without supports)
rounded_cube([30, 20, 12], 3);

// the same with rounded bottom edges and with a sharp bottom
translate([40, 0, 0]) rounded_cube([30, 20, 12], 3, "round");
translate([80, 0, 0]) rounded_cube([30, 20, 12], 3, "sharp");

// convex 2D outline extruded with rounded top edges
translate([125, 10, 0]) rounded_extrude(12, 3) circle(d = 20);

// plain block with one top edge rounded afterwards
translate([0, 30, 0]) difference() {
    cube([30, 20, 12]);
    translate([0, 20, 12]) fillet_edge(30, 5);
}

// 2D outline with rounded corners
translate([40, 30, 0]) linear_extrude(height = 2) rounded_rect([30, 20], 5);

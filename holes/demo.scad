// holes/demo.scad - open this file in OpenSCAD (F5 preview, F6 render).
// Test block with every hole type in this folder, in print orientation
// (bottom of the block on the bed). Print it to tune clearances for your printer.
use <all.scad>

layer_h = 0.2;   // your slicer layer height

difference() {
    translate([-40, -12, 0]) cube([95, 24, 14]);

    // bed side: counterbore with two bridge layers (M3 socket head)
    translate([-30, 0, -0.01]) bridged_counterbore(3.4, 6.2, 3.4, 14.02, layer_h);

    // bed side: 90-degree countersink (M3 countersunk head)
    translate([-15, 0, -0.01]) countersink_bed(6.6, 3.4, 14.02);

    // vertical bolt hole with a square nut pocket opening toward +Y
    translate([0, 0, -0.01]) cylinder(d = 3.4, h = 14.02, $fn = 48);
    translate([0, 0, 7]) square_nut_pocket();

    // horizontal holes across the block (axis along Y):
    // bridged hole "tangent" (default) and "diamond", teardrop
    translate([15, 0, 7]) rotate([0, 0, 90]) bridged_hole(6, 30, layer_h);
    translate([30, 0, 7]) rotate([0, 0, 90]) bridged_hole(6, 30, layer_h, style = "diamond");
    translate([45, 0, 7]) rotate([0, 0, 90]) teardrop_hole(6, 30);
}

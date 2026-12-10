// holes/demo.scad - open this file in OpenSCAD (F5 preview, F6 render).
// Test block with every hole type in this folder, in print orientation
// (bottom of the block on the bed). Print it to tune clearances for your printer.
use <all.scad>

layer_h = 0.2;   // your slicer layer height

difference() {
    translate([-100, -12, 0]) cube([190, 24, 14]);

    // hex nut traps M3 DIN 934 with their bolt holes and lead-in chamfers:
    // "side" from the end face (bolt along X), "top" from the top face,
    // "bottom" (default) from the bed side
    translate([-100.01, 0, 7]) hex_nut_trap("side", l = 12, layer_h = layer_h);
    translate([-78, 0, 14.01]) hex_nut_trap("top", l = 14.02, layer_h = layer_h);
    translate([-60, 0, -0.01]) hex_nut_trap("bottom", l = 14.02, layer_h = layer_h);

    // bed side: counterbore with two bridge layers (M3 socket head)
    translate([-30, 0, -0.01]) bridged_counterbore(3.4, 6.2, 3.4, 14.02, layer_h);

    // bed side: 90-degree countersink (M3 countersunk head)
    translate([-15, 0, -0.01]) countersink_bed(6.6, 3.4, 14.02);

    // nut pockets opening toward +Y, with their bolt holes through the block:
    // hex nut M3 DIN 934 ("hex", default, lead-in) and square nut DIN 562 ("square")
    translate([-45, 0, 7]) nut_pocket("hex", open_len = 12.01, l = 14.04, layer_h = layer_h);
    translate([0, 0, 7]) nut_pocket("square", open_len = 12.01, l = 14.04, layer_h = layer_h);

    // horizontal holes across the block (axis along Y):
    // bridged hole "tangent" (default) and "diamond", teardrop
    translate([15, 0, 7]) rotate([0, 0, 90]) bridged_hole(6, 30, layer_h);
    translate([30, 0, 7]) rotate([0, 0, 90]) bridged_hole(6, 30, layer_h, style = "diamond");
    translate([45, 0, 7]) rotate([0, 0, 90]) teardrop_hole(6, 30);

    // standing nut pockets (bolt along X, the nut drops in from the top face):
    // hex nut M3 DIN 934 and square nut DIN 562
    translate([65, 0, 7]) nut_pocket("hex", open_len = 7.01, l = 12, layer_h = layer_h, orient = "standing");
    translate([80, 0, 7]) nut_pocket("square", open_len = 7.01, l = 12, layer_h = layer_h, orient = "standing");
}

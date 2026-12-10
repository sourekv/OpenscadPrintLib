// holes/demo.scad - open this file in OpenSCAD (F5 preview, F6 render).
// One test block per hole type, spaced apart, in print orientation (bottom of
// each block on the bed). Print them to tune clearances for your printer.
// Openings to the side face the front (-Y).
use <all.scad>

layer_h = 0.2;   // your slicer layer height
b = 16;          // block size X and Y
h = 12;          // block height
pitch = 30;      // block spacing (gap = pitch - b)
e = 0.01;

// block centred on [x, y] in XY, bottom on the bed; children = hole negatives
// placed relative to the block centre at z = 0
module block(col, row) {
    translate([col * pitch, -row * pitch, 0]) difference() {
        translate([-b / 2, -b / 2, 0]) cube([b, b, h]);
        children();
    }
}

// row 0: bed-side holes and horizontal holes
block(0, 0) translate([0, 0, -e]) bridged_counterbore(3.4, 6.2, 3.4, h + 2 * e, layer_h);   // M3 socket head
block(1, 0) translate([0, 0, -e]) countersink_bed(6.6, 3.4, h + 2 * e);                    // M3 countersunk
block(2, 0) translate([0, 0, h / 2]) rotate([0, 0, 90]) bridged_hole(6, b + 2 * e, layer_h);  // "tangent"
block(3, 0) translate([0, 0, h / 2]) rotate([0, 0, 90]) bridged_hole(6, b + 2 * e, layer_h, style = "diamond");
block(4, 0) translate([0, 0, h / 2]) rotate([0, 0, 90]) teardrop_hole(6, b + 2 * e);

// row 1: nut pockets with a slot (bolt hole included)
// lying: slot to the front face; standing: slot to the top, bolt along X
block(0, 1) translate([0, 0, h / 2]) rotate([0, 0, 180])
    nut_pocket("hex", open_len = b / 2 + e, l = h + 2 * e, layer_h = layer_h);
block(1, 1) translate([0, 0, h / 2]) rotate([0, 0, 180])
    nut_pocket("square", open_len = b / 2 + e, l = h + 2 * e, layer_h = layer_h);
block(2, 1) translate([0, 0, h / 2])
    nut_pocket("hex", open_len = h / 2 + e, l = b + 2 * e, layer_h = layer_h, orient = "standing");
block(3, 1) translate([0, 0, h / 2])
    nut_pocket("square", open_len = h / 2 + e, l = b + 2 * e, layer_h = layer_h, orient = "standing");

// row 2: hex nut traps M3 DIN 934 (nut entered along the bolt, bolt hole included)
block(0, 2) translate([0, 0, -e]) hex_nut_trap("bottom", l = h + 2 * e, layer_h = layer_h);
block(1, 2) translate([0, 0, h + e]) hex_nut_trap("top", l = h + 2 * e, layer_h = layer_h);
block(2, 2) translate([0, -b / 2 - e, h / 2]) rotate([0, 0, 90])
    hex_nut_trap("side", l = b + 2 * e, layer_h = layer_h);

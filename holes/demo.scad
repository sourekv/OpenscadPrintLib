// holes/demo.scad - open this file in OpenSCAD (F5 preview, F6 render).
// One test block per hole type and variant, spaced apart, in print orientation
// (bottom of each block on the bed). Print them to tune clearances for your
// printer. Openings to the side face the front (-Y).
use <all.scad>

layer_h = 0.2;   // your slicer layer height
b = 16;          // block size X and Y
h = 12;          // block height
px = 34;         // block spacing X
py = 46;         // block spacing Y (room to read the labels)
e = 0.01;

// For the README previews (render_previews.ps1): only = name of one block,
// cut = true removes the +X half of the block to show the inside.
only = "all";
cut = false;

// Labels: a thin tag in front of each block with the hole type, variant and
// size engraved. labels = "top" (default), "bottom" (readable from below, for
// the preview seen from below) or "none" (plain blocks).
labels = "top";
tag = [30, 14, 1.2];   // width, depth, thickness
body = "#3f9aa3";      // colours, F5 preview only
hole = "#f0b400";

// lines = text of the tag, one string per line
module label(lines) {
    difference() {
        // reaches 0.5 into the block, so block and tag print as one piece
        color(body) translate([-tag.x / 2, -b / 2 - tag.y, 0]) cube([tag.x, tag.y + 0.5, tag.z]);
        color("white") translate([0, -b / 2 - tag.y / 2, labels == "top" ? tag.z - 0.6 : -e])
            mirror([0, labels == "bottom" ? 1 : 0, 0]) linear_extrude(height = 0.6 + e)
                for (i = [0 : len(lines) - 1])
                    translate([0, ((len(lines) - 1) / 2 - i) * 4.3])
                        text(lines[i], size = 2.8, font = "Liberation Sans:style=Bold",
                             halign = "center", valign = "center", $fn = 12);
    }
}

// block centred on [x, y] in XY, bottom on the bed; children = hole negatives
// placed relative to the block centre at z = 0
module block(col, row, name, lines) {
    if (only == "all" || only == name)
        translate([col * px, -row * py, 0]) {
            difference() {
                color(body) translate([-b / 2, -b / 2, 0]) cube([cut ? b / 2 : b, b, h]);
                color(hole) render(convexity = 6) children();
            }
            if (only == "all" && labels != "none") difference() {
                label(lines);
                children();   // the tag must not close a hole
            }
        }
}

// row 0: bed-side holes
block(0, 0, "counterbore", ["counterbore", "M3"]) translate([0, 0, -e])
    bridged_counterbore(size = "M3", h_total = h + 2 * e, layer_h = layer_h);   // M3 socket head
block(1, 0, "countersink", ["countersink", "M3"]) translate([0, 0, -e])
    countersink_bed(size = "M3", h_total = h + 2 * e);                       // M3 countersunk

// row 1: horizontal holes across the block (axis along Y)
block(0, 1, "bridged_hole_tangent", ["bridged hole", "tangent", "d = 6"]) translate([0, 0, h / 2]) rotate([0, 0, 90])
    bridged_hole(6, b + 2 * e, layer_h);
block(1, 1, "bridged_hole_diamond", ["bridged hole", "diamond", "d = 6"]) translate([0, 0, h / 2]) rotate([0, 0, 90])
    bridged_hole(6, b + 2 * e, layer_h, style = "diamond");
block(2, 1, "teardrop", ["teardrop", "d = 6"]) translate([0, 0, h / 2]) rotate([0, 0, 90])
    teardrop_hole(6, b + 2 * e);
block(3, 1, "teardrop_flat", ["teardrop", "flat", "d = 6"]) translate([0, 0, h / 2]) rotate([0, 0, 90])
    teardrop_hole(6, b + 2 * e, flat = true);

// row 2: nut pockets with a slot (bolt hole included)
// lying: slot to the front face; standing: slot to the top, bolt along X
block(0, 2, "nut_pocket_hex_lying", ["nut pocket", "hex, lying", "M3"]) translate([0, 0, h / 2]) rotate([0, 0, 180])
    nut_pocket("hex", open_len = b / 2 + e, l = h + 2 * e, layer_h = layer_h);
block(1, 2, "nut_pocket_square_lying", ["nut pocket", "square, lying", "M3"]) translate([0, 0, h / 2]) rotate([0, 0, 180])
    nut_pocket("square", open_len = b / 2 + e, l = h + 2 * e, layer_h = layer_h);
block(2, 2, "nut_pocket_hex_standing", ["nut pocket", "hex, standing", "M3"]) translate([0, 0, h / 2])
    nut_pocket("hex", open_len = h / 2 + e, l = b + 2 * e, layer_h = layer_h, orient = "standing");
block(3, 2, "nut_pocket_square_standing", ["nut pocket", "sq., standing", "M3"]) translate([0, 0, h / 2])
    nut_pocket("square", open_len = h / 2 + e, l = b + 2 * e, layer_h = layer_h, orient = "standing");

// row 3: hex nut traps M3 DIN 934 (nut entered along the bolt, bolt hole included)
block(0, 3, "hex_nut_trap_bottom", ["hex nut trap", "bottom", "M3"]) translate([0, 0, -e])
    hex_nut_trap("bottom", l = h + 2 * e, layer_h = layer_h);
block(1, 3, "hex_nut_trap_top", ["hex nut trap", "top", "M3"]) translate([0, 0, h + e])
    hex_nut_trap("top", l = h + 2 * e, layer_h = layer_h);
block(2, 3, "hex_nut_trap_side", ["hex nut trap", "side", "M3"]) translate([0, -b / 2 - e, h / 2]) rotate([0, 0, 90])
    hex_nut_trap("side", l = b + 2 * e, layer_h = layer_h);
// optional lead-in (off by default): only on a face perpendicular to the opening
block(3, 3, "hex_nut_trap_top_lead_in", ["hex nut trap", "top, c = 0.5", "M3"]) translate([0, 0, h + e])
    hex_nut_trap("top", c = 0.5, l = h + 2 * e, layer_h = layer_h);

// row 4: the same with size = "M4" (default size is "M3")
block(0, 4, "counterbore_m4", ["counterbore", "M4"]) translate([0, 0, -e])
    bridged_counterbore(size = "M4", h_total = h + 2 * e, layer_h = layer_h);
block(1, 4, "countersink_m4", ["countersink", "M4"]) translate([0, 0, -e])
    countersink_bed(size = "M4", h_total = h + 2 * e);
block(2, 4, "bridged_hole_m4", ["bridged hole", "tangent", "M4"]) translate([0, 0, h / 2]) rotate([0, 0, 90])
    bridged_hole(size = "M4", l = b + 2 * e, layer_h = layer_h);
block(3, 4, "nut_pocket_square_standing_m4", ["nut pocket", "sq., standing", "M4"]) translate([0, 0, h / 2])
    nut_pocket("square", "M4", open_len = h / 2 + e, l = b + 2 * e, layer_h = layer_h, orient = "standing");
block(4, 4, "hex_nut_trap_bottom_m4", ["hex nut trap", "bottom", "M4"]) translate([0, 0, -e])
    hex_nut_trap("bottom", "M4", l = h + 2 * e, layer_h = layer_h);

// row 5: heat-set insert M3; "hanging": mouth in the ceiling of a recess
block(0, 5, "heat_set_insert", ["heat-set insert", "mouth up", "M3"]) translate([0, 0, h + e]) mirror([0, 0, 1])
    heat_set_insert(l = 10);
block(1, 5, "heat_set_insert_hanging", ["heat-set insert", "in a recess", "M3"]) {
    translate([-b / 2 - e, -4, -e]) cube([b + 2 * e, 8, 3 + e]);
    translate([0, 0, 3]) heat_set_insert(l = h - 3 + e, span = [-4, 4], layer_h = layer_h);
}

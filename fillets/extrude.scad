// fillets/extrude.scad - extrude a 2D shape with rounded faces
// Positive solid. Units mm.
//     use <OpenscadPrintLib/fillets/extrude.scad>

// Extrude the CONVEX 2D children to height h; the edges of the top face get a
// fillet of radius r. The edges of the bottom face depend on bottom:
//   "chamfer" (default) - 45-degree chamfer r: prints without supports
//   "round"             - fillet r like the top (overhang near the bed)
//   "sharp"             - no edge break, sits flat on the bed
// Built as a hull, so concave shapes get filled: split them into convex parts.
// Smoothness follows $fn (default 8 steps per quarter circle).
module rounded_extrude(h, r, bottom = "chamfer") {
    e = 0.001;
    n = $fn > 0 ? max(2, ceil($fn / 4)) : 8;
    hull() {
        // top: quarter circle in n steps
        for (i = [0 : n]) let(a = 90 * i / n)
            translate([0, 0, h - r + r * sin(a) - (i == n ? e : 0)])
                linear_extrude(height = e) offset(delta = -r * (1 - cos(a))) children();
        // bottom
        if (bottom == "round")
            for (i = [0 : n]) let(a = 90 * i / n)
                translate([0, 0, r - r * sin(a)])
                    linear_extrude(height = e) offset(delta = -r * (1 - cos(a))) children();
        else if (bottom == "chamfer") {
            linear_extrude(height = e) offset(delta = -r) children();
            translate([0, 0, r]) linear_extrude(height = e) children();
        } else
            linear_extrude(height = e) children();
    }
}

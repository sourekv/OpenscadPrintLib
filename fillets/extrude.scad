// fillets/extrude.scad - extrude a 2D shape with rounded faces
// Positive solid. Units mm.
//     use <OpenscadPrintLib/fillets/extrude.scad>

// Extrude the CONVEX 2D children to height h; the edges of the top face get a
// fillet of radius r. The edges of the bottom face depend on bottom:
//   "chamfer" (default) - 45-degree chamfer r: prints without supports
//   "tangent"           - fillet r whose lowest part is the 45-degree
//                         tangent: looks rounded, prints without supports
//                         (the flat part is 0.29 r high and reaches 0.59 r in)
//                         What it solves: a rounded edge on the bed starts
//                         almost flat, so the slicer adds thin supports along
//                         it; a plain chamfer avoids them but no longer looks
//                         rounded. First used on a headset and phone stand
//                         printed lying on its side (12. 12. 2026).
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
        if (bottom == "tangent") {
            m = max(1, ceil(n / 2));       // steps of the arc from 0 to 45 degrees
            for (i = [0 : m]) let(a = 45 * i / m)
                translate([0, 0, r - r * sin(a)])
                    linear_extrude(height = e) offset(delta = -r * (1 - cos(a))) children();
            // straight 45-degree slope from the arc down to the bed
            linear_extrude(height = e) offset(delta = -2 * r * (1 - cos(45))) children();
        } else if (bottom == "round")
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

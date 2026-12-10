// holes/counterbore.scad - counterbore on the bed side, no supports (FDM)
// Negative: subtract with difference(). Units mm.
//     use <OpenscadPrintLib/holes/counterbore.scad>

// Counterbore opening on the BED side (e.g. bolt heads under a base plate),
// printed without supports and without a sacrificial layer.
//
// Above the wide bore come two bridge layers:
//   layer 1: slot d_small x d_large  -> two bridges span the wide bore along X
//   layer 2: square d_small x d_small -> bridges across the slot along Y
// then the narrow hole. Every overhang is a straight bridge anchored on both
// ends, the hole stays open (no drilling).
//
// h_large must be a multiple of layer_h (counted from the bed), otherwise the
// bridge layers fall between slicer layers. rot turns the bridge directions.
// Wide end at z = 0, narrow hole goes up to h_total.
//
// Known as "hanging holes" or "sequential bridging", an old community trick:
// nophead (Chris Palmer), "Buried nuts and hanging holes", HydraRaptor blog, 2014,
//   https://hydraraptor.blogspot.com/2014/03/buried-nuts-and-hanging-holes.html
// Angus, Maker's Muse, 2023, https://www.youtube.com/watch?v=KBuWcT8XkhA
// and printed parts of Prusa Research printers, where Angus picked it up.
// The original author of the technique is not known.
module bridged_counterbore(d_small, d_large, h_large, h_total, layer_h = 0.2, rot = 0, fn = 48) {
    rotate([0, 0, rot]) union() {
        cylinder(h = h_large, d = d_large, $fn = fn);
        translate([0, 0, h_large + layer_h / 2])
            cube([d_small, d_large, layer_h + 0.002], center = true);
        translate([0, 0, h_large + layer_h * 1.5])
            cube([d_small, d_small, layer_h + 0.002], center = true);
        translate([0, 0, h_large + layer_h * 2 - 0.001])
            cylinder(h = h_total - h_large - layer_h * 2 + 0.001, d = d_small, $fn = fn);
    }
}

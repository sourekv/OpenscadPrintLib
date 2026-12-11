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
//
// size = "M3" / "M4" (socket head ISO 4762) fills in d_small, d_large and
// h_large not given (M3: 3.4, 6.2, 3.4; see metric.scad); h_total always:
//     bridged_counterbore(size = "M3", h_total = 10);

include <metric.scad>

module bridged_counterbore(d_small = undef, d_large = undef, h_large = undef, h_total = undef,
                           layer_h = 0.2, rot = 0, fn = 48, size = undef) {
    assert(!is_undef(h_total), "bridged_counterbore: h_total missing");
    ds = metric_pick(d_small, size, function(s) bolt_d(s), "bridged_counterbore: d_small");
    dl = metric_pick(d_large, size, function(s) socket_counterbore(s)[0], "bridged_counterbore: d_large");
    hl = metric_pick(h_large, size, function(s) socket_counterbore(s)[1], "bridged_counterbore: h_large");
    bridged_counterbore_dims(ds, dl, hl, h_total, layer_h, rot, fn);
}

module bridged_counterbore_dims(d_small, d_large, h_large, h_total, layer_h, rot, fn) {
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

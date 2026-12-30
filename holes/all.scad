// holes/all.scad - all hole modules at once (holes that print without supports)
//
// Each hole type has its own file in this folder; attach only the one you need:
//     use <OpenscadPrintLib/holes/counterbore.scad>   bridged_counterbore
//     use <OpenscadPrintLib/holes/countersink.scad>   countersink_bed
//     use <OpenscadPrintLib/holes/bridged_hole.scad>  bridged_hole, bridged_hole_2d
//     use <OpenscadPrintLib/holes/teardrop.scad>      teardrop_hole, teardrop_2d
//     use <OpenscadPrintLib/holes/nut_pockets.scad>   nut_pocket, hex_nut_trap
//     use <OpenscadPrintLib/holes/heat_set_insert.scad>  heat_set_insert
//     use <OpenscadPrintLib/holes/metric.scad>        bolt_d, nut_dims, ... (size tables)
// Every module takes size = "M3" / "M4" for the metric dimensions.
// or all of them through this file:
//     use <OpenscadPrintLib/holes/all.scad>
//
// OpenSCAD finds the library through OPENSCADPATH (see README).

include <counterbore.scad>
include <countersink.scad>
include <bridged_hole.scad>
include <teardrop.scad>
include <nut_pockets.scad>
include <heat_set_insert.scad>
include <metric.scad>

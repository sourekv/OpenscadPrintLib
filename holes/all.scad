// holes/all.scad - all hole modules at once (holes that print without supports)
//
// Each hole type has its own file in this folder; attach only the one you need:
//     use <OpenscadPrintLib/holes/counterbore.scad>   bridged_counterbore
//     use <OpenscadPrintLib/holes/countersink.scad>   countersink_bed
//     use <OpenscadPrintLib/holes/bridged_hole.scad>  bridged_hole, bridged_hole_2d
//     use <OpenscadPrintLib/holes/teardrop.scad>      teardrop_hole, teardrop_2d
//     use <OpenscadPrintLib/holes/nut_pockets.scad>   square_nut_pocket, hex_nut_trap
// or all of them through this file:
//     use <OpenscadPrintLib/holes/all.scad>
//
// The library folder is linked into the OpenSCAD user library folder as
// Documents/OpenSCAD/libraries/OpenscadPrintLib (see README).

include <counterbore.scad>
include <countersink.scad>
include <bridged_hole.scad>
include <teardrop.scad>
include <nut_pockets.scad>

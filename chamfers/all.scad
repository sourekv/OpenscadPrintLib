// chamfers/all.scad - all chamfer modules at once
//
// Each type has its own file in this folder; attach only the one you need:
//     use <OpenscadPrintLib/chamfers/extrude.scad>  chamfered_extrude
//     use <OpenscadPrintLib/chamfers/rect.scad>     chamfered_rect (2D)
//     use <OpenscadPrintLib/chamfers/cube.scad>     chamfered_cube
//     use <OpenscadPrintLib/chamfers/edge.scad>     chamfer_edge (negative)
// or all of them through this file:
//     use <OpenscadPrintLib/chamfers/all.scad>

include <extrude.scad>
include <rect.scad>
include <cube.scad>
include <edge.scad>

// fillets/all.scad - all fillet modules at once
//
// Each type has its own file in this folder; attach only the one you need:
//     use <OpenscadPrintLib/fillets/extrude.scad>  rounded_extrude
//     use <OpenscadPrintLib/fillets/rect.scad>     rounded_rect (2D)
//     use <OpenscadPrintLib/fillets/cube.scad>     rounded_cube
//     use <OpenscadPrintLib/fillets/edge.scad>     fillet_edge (negative)
// or all of them through this file:
//     use <OpenscadPrintLib/fillets/all.scad>

include <extrude.scad>
include <rect.scad>
include <cube.scad>
include <edge.scad>

# Renders the preview images in previews/ (shown in README.md) with OpenSCAD.
# Run from anywhere: .\render_previews.ps1
$scad = "C:\Program Files\OpenSCAD\openscad.exe"
$out  = Join-Path $PSScriptRoot "previews"
New-Item -ItemType Directory -Force $out | Out-Null
$common = @("--colorscheme=Tomorrow", "--viewall", "--autocenter")

function Invoke-Scad([string[]]$a) {
    $log = & $scad @a 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0 -or $log -match "ERROR|WARNING") { Write-Host $log }
}

# demo models with labels, rendered (F6), seen from the front above
# chamfers and fillets: what they cut away is exported first and subtracted
# as a mesh, so the chamfer and fillet faces are drawn yellow
$rem = Join-Path ([IO.Path]::GetTempPath()) "openscadprintlib_remnant.stl"
$remD = "remnant_stl=`"$($rem -replace '\\', '/')`""
$view = @{ chamfers = "1200,1100", "45,-58,0,35,0,0,400"; fillets = "1200,750", "67,-35,0,35,0,0,315" }
foreach ($d in "chamfers", "fillets") {
    $demo = Join-Path $PSScriptRoot "$d\demo.scad"
    Invoke-Scad @("-o", $rem, "-D", "part=`"remnant`"", $demo)
    Invoke-Scad (@("-o", (Join-Path $out "${d}_demo.png"), "--render", "--imgsize=$($view[$d][0])",
        "--camera=$($view[$d][1])", "--colorscheme=Tomorrow", "-D", $remD, $demo))
    Remove-Item $rem
}
# holes: one block per hole type; from the front above (side openings face
# the front) and from below (bed side)
$holes = Join-Path $PSScriptRoot "holes\demo.scad"
Invoke-Scad (@("-o", (Join-Path $out "holes_demo_top.png"), "--preview", "--imgsize=1200,1350",
    "--camera=68,-128,0,35,0,0,665", "--colorscheme=Tomorrow", $holes))
Invoke-Scad (@("-o", (Join-Path $out "holes_demo_bottom.png"), "--preview", "--imgsize=1200,1350",
    "--camera=68,-128,0,145,0,0,665", "--colorscheme=Tomorrow", "-D", "labels=`"bottom`"", $holes))
# holes: one picture per hole type and variant (README table rows), the block
# cut in half (+X half removed) and seen from the front right above
$variants = "counterbore", "countersink", "bridged_hole_tangent", "bridged_hole_diamond",
    "teardrop", "teardrop_flat", "nut_pocket_hex_lying", "nut_pocket_square_lying",
    "nut_pocket_hex_standing", "nut_pocket_square_standing",
    "hex_nut_trap_bottom", "hex_nut_trap_top", "hex_nut_trap_side",
    "hex_nut_trap_top_lead_in", "counterbore_m4", "countersink_m4", "bridged_hole_m4",
    "nut_pocket_square_standing_m4", "hex_nut_trap_bottom_m4",
    "heat_set_insert", "heat_set_insert_hanging"
New-Item -ItemType Directory -Force (Join-Path $out "holes") | Out-Null
foreach ($v in $variants) {
    Invoke-Scad (@("-o", (Join-Path $out "holes\$v.png"), "--render", "--imgsize=480,360",
        "--camera=0,0,0,70,0,55,0", "-D", "only=`"$v`"", "-D", "cut=true") + $common + @($holes))
}

# chamfers and fillets: one picture per piece (README table rows)
$pieces = @{
    chamfers = "cube_45", "cube_two_distances", "cube_angle", "cube_sharp_bottom",
        "extrude", "rect", "edge_45", "edge_two_distances", "edge_angle"
    fillets  = "cube_chamfer", "cube_tangent", "cube_round", "cube_sharp", "extrude", "edge", "rect"
}
foreach ($d in $pieces.Keys) {
    New-Item -ItemType Directory -Force (Join-Path $out $d) | Out-Null
    $demo = Join-Path $PSScriptRoot "$d\demo.scad"
    foreach ($v in $pieces[$d]) {
        Invoke-Scad @("-o", $rem, "-D", "only=`"$v`"", "-D", "part=`"remnant`"", $demo)
        Invoke-Scad (@("-o", (Join-Path $out "$d\$v.png"), "--render", "--imgsize=480,360",
            "--camera=0,0,0,55,0,25,0", "-D", "only=`"$v`"",
            "-D", $remD) + $common + @($demo))
        Remove-Item $rem
    }
}

# 2D cross-sections, seen from above
foreach ($s in "bridged_hole_sections", "nut_pocket_sections") {
    Invoke-Scad (@("-o", (Join-Path $out "$s.png"), "--render", "--imgsize=900,700",
        "--camera=0,0,0,0,0,0,0", "--projection=ortho") + $common + @((Join-Path $out "$s.scad")))
}
# bottom edge profiles: preview mode keeps the colours, fixed close camera
Invoke-Scad @("-o", (Join-Path $out "fillet_bottom_sections.png"), "--preview", "--imgsize=1200,360",
    "--camera=18.5,2.6,0,0,0,0,40", "--projection=ortho", "--colorscheme=Tomorrow",
    (Join-Path $out "fillet_bottom_sections.scad"))

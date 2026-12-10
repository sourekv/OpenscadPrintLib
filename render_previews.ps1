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

# demo models, rendered (F6), seen from the front left above
foreach ($d in "chamfers", "fillets") {
    Invoke-Scad (@("-o", (Join-Path $out "${d}_demo.png"), "--render", "--imgsize=1200,700",
        "--camera=0,0,0,55,0,25,0") + $common + @((Join-Path $PSScriptRoot "$d\demo.scad")))
}
# holes: from the open side of the nut pockets (+Y) above, and from below (bed side)
$holes = Join-Path $PSScriptRoot "holes\demo.scad"
Invoke-Scad (@("-o", (Join-Path $out "holes_demo_top.png"), "--render", "--imgsize=1200,600",
    "--camera=0,0,0,55,0,200,0") + $common + @($holes))
Invoke-Scad (@("-o", (Join-Path $out "holes_demo_bottom.png"), "--render", "--imgsize=1200,600",
    "--camera=0,0,0,130,0,340,0") + $common + @($holes))
# holes: the end face with the side-entry nut trap ("side")
Invoke-Scad (@("-o", (Join-Path $out "holes_demo_end.png"), "--render", "--imgsize=1200,600",
    "--camera=-100,0,7,75,0,300,90") + $common[0] + @($holes))

# 2D cross-sections, seen from above
foreach ($s in "bridged_hole_sections", "nut_pocket_sections") {
    Invoke-Scad (@("-o", (Join-Path $out "$s.png"), "--render", "--imgsize=900,700",
        "--camera=0,0,0,0,0,0,0", "--projection=ortho") + $common + @((Join-Path $out "$s.scad")))
}

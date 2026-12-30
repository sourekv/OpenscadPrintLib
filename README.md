# OpenscadPrintLib

[English](#english) | [Česky](#česky)

## English

OpenSCAD helpers for 3D printing on an FDM printer, designed to print
without supports:

- `holes/` - counterbores and countersinks opening on the bed side,
  horizontal holes, nut pockets
- `chamfers/` - 45° chamfered edges and corners
- `fillets/` - rounded edges and corners

Each kind of helper has its own folder; inside it, one file per type,
`all.scad` with everything and `demo.scad` as a test model. The pictures in
`previews/` are made by `render_previews.ps1`.

### Install

Clone the repository next to your other projects and add the folder that
holds the clone to the OpenSCAD library path `OPENSCADPATH`, so OpenSCAD
finds it without a path. Windows (PowerShell, run from the folder with the
clone, then restart OpenSCAD):

```
[Environment]::SetEnvironmentVariable("OPENSCADPATH", "$PWD", "User")
```

Linux and macOS: `export OPENSCADPATH=<folder with the clone>` in the shell
profile. Several folders: separate them with `;` (Windows) or `:`.

Do not link the clone into the OpenSCAD library folder with a junction or a
symbolic link: OpenSCAD 2021.01 on Windows then fails on files that load
other files of the library (`cube.scad`, `all.scad`).

Then in any model attach only the files you use (see the tables), or a whole
folder at once:

```
use <OpenscadPrintLib/holes/counterbore.scad>
use <OpenscadPrintLib/holes/all.scad>
```

Keep one clone of the library; do not copy it into projects.

### Library updates in projects (current state)

This describes how projects deal with library changes today. It is not a
finished solution; the open points are listed at the end.

The library is not copied into projects and not pinned (no git submodule):
every project loads it from the one clone through `OPENSCADPATH`. A change in
the library therefore applies to all projects at once, the next time they are
opened or rendered. That is intended, but a project's committed outputs (STL,
PNG) can then come from an older library version than the one on disk.

What projects with 3D-printed parts do now:

1. **Record the version.** The project's render script writes, before
   rendering, `output/library_version.txt` with the library commit, plus the
   note `(uncommitted changes)` when the library folders the project uses
   have uncommitted changes. The file is committed together with the
   outputs. Example (PowerShell):

   ```powershell
   $lib = Join-Path $PSScriptRoot "..\OpenscadPrintLib"
   $libCommit = git -C $lib rev-parse HEAD
   $libDirty = if (git -C $lib status --porcelain -- holes chamfers fillets) { " (uncommitted changes)" } else { "" }
   Set-Content (Join-Path $out "library_version.txt") "OpenscadPrintLib $libCommit$libDirty"
   ```

2. **Check by hand whether a re-render is needed.** After a library change,
   list the changes since the recorded commit in the folders or files the
   project uses; no output means the outputs are still current:

   ```powershell
   git -C ..\OpenscadPrintLib log <recorded commit>..HEAD -- holes chamfers fillets
   ```

3. **Compare geometry, not files, after a re-render.** OpenSCAD writes STL
   facets in a different order on every render, so the file changes even when
   the shape does not. Volume, facet count and bounds (for PNG a pixel diff)
   decide; outputs with unchanged geometry are restored
   (`git checkout -- <file>`) so no empty commits arise.

Open points:

- Step 2 is manual. Nothing reminds you of it, so a project can keep outputs
  from an older library version without anyone noticing.
- The check works per folder or file. A change in a file the project loads
  is reported even when it does not change the project's geometry (for
  example a comment); step 3 then shows that nothing changed.
- Changing a default in the library (for example the nut lead-in) changes
  every project that relies on that default, the next time it is rendered.
- Projects outside this machine see the library only as the version they
  cloned; `library_version.txt` tells which commit the outputs need.

### Holes

All hole modules are negatives: subtract them with `difference()`.

| File in `holes/` | Module | Use | Preview |
|---|---|---|---|
| `counterbore.scad` | `bridged_counterbore(d_small, d_large, h_large, h_total, layer_h, rot, fn, size)` | counterbore on the bed side; two bridge layers (slot, then square) above the wide bore, the hole stays open; `size` for a socket head ISO 4762 | <img src="previews/holes/counterbore.png" width="160" alt="counterbore"><br><sub>"M3"</sub><br><img src="previews/holes/counterbore_m4.png" width="160" alt="counterbore_m4"><br><sub>"M4"</sub> |
| `countersink.scad` | `countersink_bed(d_head, d_hole, h_total, sink, fn, size)` | 90° countersink on the bed side (45° overhang); `size` for a countersunk head ISO 10642 | <img src="previews/holes/countersink.png" width="160" alt="countersink"><br><sub>"M3"</sub><br><img src="previews/holes/countersink_m4.png" width="160" alt="countersink_m4"><br><sub>"M4"</sub> |
| `bridged_hole.scad` | `bridged_hole(d, l, layer_h, k, center, style, size)` | horizontal round hole with a one-layer bridge on top; `size` instead of `d` for a bolt clearance hole; `style = "tangent"` (default: 45° lines tangent to the circle, no overhang flatter than 45°) or `"diamond"` (narrower bridge after gregsaun, `k` sets its width) | <img src="previews/holes/bridged_hole_tangent.png" width="160" alt="bridged_hole_tangent"><br><sub>"tangent"</sub><br><img src="previews/holes/bridged_hole_diamond.png" width="160" alt="bridged_hole_diamond"><br><sub>"diamond"</sub><br><img src="previews/holes/bridged_hole_m4.png" width="160" alt="bridged_hole_m4"><br><sub>size = "M4"</sub> |
| `teardrop.scad` | `teardrop_hole(d, l, flat, center, size)` | horizontal hole as a teardrop (45° point on top); `size` instead of `d` for a bolt clearance hole | <img src="previews/holes/teardrop.png" width="160" alt="teardrop"><br><sub>flat = false</sub><br><img src="previews/holes/teardrop_flat.png" width="160" alt="teardrop_flat"><br><sub>flat = true</sub> |
| `nut_pockets.scad` | `nut_pocket(style, size, s, t, open_len, c, d, l, layer_h, orient)` | nut pocket with a slot, the nut slides in through the slot; includes the bolt hole (`d`, length `l`); `orient = "lying"` (default, bolt vertical, slot sideways, hanging-hole bridge above the pocket) or `"standing"` (bolt horizontal, nut drops in from the top, bolt hole as `bridged_hole`); `style = "hex"` (default, hex nut ISO 4032 / DIN 934) or `"square"` (square nut DIN 562); `size = "M3"` (default) or `"M4"` picks the nut size and bolt hole (table below); lead-in `c` on the slot mouth (45°, optional, off by default, e.g. `c = 0.5`; only where the nut goes in through an opening perpendicular to the face the opening is in, on a sloped face it does not look good); other sizes through `s`, `t` and `d`, which override `size` | <img src="previews/holes/nut_pocket_hex_lying.png" width="160" alt="nut_pocket_hex_lying"><br><sub>"hex" lying</sub><br><img src="previews/holes/nut_pocket_square_lying.png" width="160" alt="nut_pocket_square_lying"><br><sub>"square" lying</sub><br><img src="previews/holes/nut_pocket_hex_standing.png" width="160" alt="nut_pocket_hex_standing"><br><sub>"hex" standing</sub><br><img src="previews/holes/nut_pocket_square_standing.png" width="160" alt="nut_pocket_square_standing"><br><sub>"square" standing</sub><br><img src="previews/holes/nut_pocket_square_standing_m4.png" width="160" alt="nut_pocket_square_standing_m4"><br><sub>"square", "M4"</sub> |
| `nut_pockets.scad` | `hex_nut_trap(style, size, af, h, c, d, l, layer_h)` | hex nut trap, nut entered along the bolt, bolt hole included, `size = "M3"` (default) or `"M4"` (explicit `af`, `h`, `d` override it), lead-in `c` (45°, optional, off by default, e.g. `c = 0.5`; only where the nut goes in through an opening perpendicular to the face the opening is in, on a sloped face it does not look good); `style = "bottom"` (default, from the bed side, hanging-hole bridge above the pocket), `"top"` (from the top face, no bridges) or `"side"` (from a side face, bolt hole as `bridged_hole`) | <img src="previews/holes/hex_nut_trap_bottom.png" width="160" alt="hex_nut_trap_bottom"><br><sub>"bottom"</sub><br><img src="previews/holes/hex_nut_trap_top.png" width="160" alt="hex_nut_trap_top"><br><sub>"top"</sub><br><img src="previews/holes/hex_nut_trap_side.png" width="160" alt="hex_nut_trap_side"><br><sub>"side"</sub><br><img src="previews/holes/hex_nut_trap_top_lead_in.png" width="160" alt="hex_nut_trap_top_lead_in"><br><sub>"top", c = 0.5</sub><br><img src="previews/holes/hex_nut_trap_bottom_m4.png" width="160" alt="hex_nut_trap_bottom_m4"><br><sub>"bottom", "M4"</sub> |
| `heat_set_insert.scad` | `heat_set_insert(size, l, length, d, depth, d_screw, span, layer_h, rot, fn)` | hole for a heat-set threaded insert, `size = "M2"` to `"M10"` (CNC Kitchen, default `"M3"`; `length = "standard"`, `"short"` or `"voron"`, table below) with a free hole for the screw tip up to `l`; `span` for a mouth in the ceiling of a recess: two bridge layers, no supports, no membrane | <img src="previews/holes/heat_set_insert.png" width="160" alt="heat_set_insert"><br><sub>mouth up</sub><br><img src="previews/holes/heat_set_insert_hanging.png" width="160" alt="heat_set_insert_hanging"><br><sub>"span"</sub> |

Metric sizes (`holes/metric.scad`): every hole module takes `size = "M3"` or `"M4"`
and fills in each dimension you do not pass (explicit values win). Nut modules
default to `"M3"`; the other modules need either `size` or the dimensions.

| `size` | Bolt hole `bolt_d` | Counterbore `socket_counterbore` (socket head ISO 4762) | Countersink `countersunk_d` (ISO 10642) |
|---|---|---|---|
| `"M3"` | 3.4 | 6.2 wide, 3.4 deep (head 5.5 x 3) | 6.6 (head 6.0) |
| `"M4"` | 4.5 | 8.0 wide, 4.4 deep (head 7 x 4) | 8.6 (head 8.0) |

Nut sizes (`nut_dims(style, size)` returns `[s, t, d]`, with print clearance):

| `style` | `size` | Nut | `s` | `t` | `d` |
|---|---|---|---|---|---|
| `"hex"` | `"M3"` | ISO 4032 / DIN 934, 5.5 x 2.4 | 5.7 | 2.6 | 3.4 |
| `"hex"` | `"M4"` | ISO 4032 / DIN 934, 7 x 3.2 | 7.2 | 3.4 | 4.5 |
| `"square"` | `"M3"` | DIN 562, 5.5 x 1.8 | 5.8 | 2.2 | 3.4 |
| `"square"` | `"M4"` | DIN 562, 7 x 2.2 | 7.3 | 2.6 | 4.5 |

Heat-set inserts (`insert_dims(size, length)` returns `[L, D3, W]`; dimensions
from the CNC Kitchen design guidelines for metric inserts). The default hole
depth is `L` + 1 mm; keep at least the wall `W` around the hole:

| `size` | `length` | Insert | Length `L` | Hole `D3` | Min. wall `W` | Screw hole `bolt_d` |
|---|---|---|---|---|---|---|
| `"M2"` | `"standard"` | M2 x 3 | 3.0 | 3.2 | 1.3 | 2.4 |
| `"M2.5"` | `"standard"` | M2.5 x 4 | 4.0 | 4.0 | 1.6 | 2.9 |
| `"M3"` | `"standard"` | M3 x 5.7 | 5.7 | 4.0 | 1.6 | 3.4 |
| `"M3"` | `"short"` | M3 x 3 | 3.0 | 4.0 | 1.6 | 3.4 |
| `"M3"` | `"voron"` | M3 x 5 x 4 Voron | 4.0 | 4.4 | 1.6 | 3.4 |
| `"M4"` | `"standard"` | M4 x 8.1 | 8.1 | 5.7 | 2.1 | 4.5 |
| `"M4"` | `"short"` | M4 x 4 | 4.0 | 5.7 | 2.1 | 4.5 |
| `"M5"` | `"standard"` | M5 x 9.5 | 9.5 | 6.5 | 2.6 | 5.5 |
| `"M5"` | `"short"` | M5 x 5.8 | 5.8 | 6.5 | 2.6 | 5.5 |
| `"M6"` | `"standard"` | M6 x 12.7 | 12.7 | 8.1 | 3.3 | 6.6 |
| `"M8"` | `"standard"` | M8 x 12.7 | 12.7 | 9.7 | 4.5 | 9.0 |
| `"M10"` | `"standard"` | M10 x 12.7 | 12.7 | 12.0 | 6.0 | 11.0 |

`layer_h` must equal the slicer layer height, and `h_large` must be a multiple
of it, so the bridge layers fall on slicer layers.

`holes/demo.scad` has one test block per hole type, spaced apart (openings to
the side face the front): open it in OpenSCAD, or print the blocks to tune
the clearances for your printer.

Every block has a loose tag in front of it with the hole type, variant and size;
`labels = "none"` gives the blocks only.

![holes/demo.scad from the front above](previews/holes_demo_top.png)
![holes/demo.scad from below, bed side](previews/holes_demo_bottom.png)

Sections of `bridged_hole` (left `"tangent"`, right `"diamond"`) and of
`nut_pocket` (`"hex"`, `"square"`): `orient = "lying"` at nut height, the nut
slides in from the top of the picture; `orient = "standing"` seen along the
bolt, through the nut (it drops in from the top face) and through the bolt
hole next to it:

![bridged_hole sections](previews/bridged_hole_sections.png)
![nut_pocket sections](previews/nut_pocket_sections.png)

### Chamfers

| File in `chamfers/` | Module | Use | Preview |
|---|---|---|---|
| `extrude.scad` | `chamfered_extrude(h, c, c_bottom, angle, angle_bottom)` | extrudes a convex 2D shape with chamfered top and bottom edges; each chamfer: `c = 2` (45°), `c = [in, down]` (two distances) or `c = 3, angle = 30` (distance and angle to the face); `c_bottom = 0`: sharp on the bed | <img src="previews/chamfers/extrude.png" width="160" alt="extrude"> |
| `rect.scad` | `chamfered_rect(size, c, center)` | 2D rectangle with cut corners | <img src="previews/chamfers/rect.png" width="160" alt="rect"> |
| `cube.scad` | `chamfered_cube(size, c, c_bottom, center, angle, angle_bottom)` | box with all edges chamfered; top and bottom chamfers as above, vertical edges 45° | <img src="previews/chamfers/cube_45.png" width="160" alt="cube_45"><br><sub>45°</sub><br><img src="previews/chamfers/cube_two_distances.png" width="160" alt="cube_two_distances"><br><sub>two distances</sub><br><img src="previews/chamfers/cube_angle.png" width="160" alt="cube_angle"><br><sub>distance and angle</sub><br><img src="previews/chamfers/cube_sharp_bottom.png" width="160" alt="cube_sharp_bottom"><br><sub>sharp bottom</sub> |
| `edge.scad` | `chamfer_edge(l, c)`, `chamfer_edge(l, d1 =, d2 =)`, `chamfer_edge(l, d =, angle =)` | negative: chamfers one edge of an existing part; three types: 45° / equal distance `c`, asymmetric (two distances `d1` on the top face, `d2` on the side face), distance and angle (`d` on the top face, `angle` to it) | <img src="previews/chamfers/edge_45.png" width="160" alt="edge_45"><br><sub>45°</sub><br><img src="previews/chamfers/edge_two_distances.png" width="160" alt="edge_two_distances"><br><sub>two distances</sub><br><img src="previews/chamfers/edge_angle.png" width="160" alt="edge_angle"><br><sub>distance and angle</sub> |

The tags in the demo name the module, type and size (`labels = false`: pieces only).

![chamfers/demo.scad](previews/chamfers_demo.png)

### Fillets

| File in `fillets/` | Module | Use | Preview |
|---|---|---|---|
| `extrude.scad` | `rounded_extrude(h, r, bottom)` | extrudes a convex 2D shape with rounded top edges; bottom edges `"chamfer"` (default, 45°, no supports), `"tangent"` (rounded, its lowest part a 45° slope, no supports), `"round"` or `"sharp"` | <img src="previews/fillets/extrude.png" width="160" alt="extrude"> |
| `rect.scad` | `rounded_rect(size, r, center)` | 2D rectangle with rounded corners | <img src="previews/fillets/rect.png" width="160" alt="rect"> |
| `cube.scad` | `rounded_cube(size, r, bottom, center)` | box with rounded edges, bottom as above | <img src="previews/fillets/cube_chamfer.png" width="160" alt="cube_chamfer"><br><sub>bottom "chamfer"</sub><br><img src="previews/fillets/cube_tangent.png" width="160" alt="cube_tangent"><br><sub>bottom "tangent"</sub><br><img src="previews/fillets/cube_round.png" width="160" alt="cube_round"><br><sub>bottom "round"</sub><br><img src="previews/fillets/cube_sharp.png" width="160" alt="cube_sharp"><br><sub>bottom "sharp"</sub> |
| `edge.scad` | `fillet_edge(l, r, center)` | negative: rounds one edge of an existing part (not a bottom edge: use `chamfer_edge` there) | <img src="previews/fillets/edge.png" width="160" alt="edge"> |

The tags in the demo name the module, type and size (`labels = false`: pieces only).

![fillets/demo.scad](previews/fillets_demo.png)

#### Rounded bottom edge without supports (`bottom = "tangent"`)

A rounded edge on the bed side would be the most natural look, but its lowest
part starts almost flat: near the bed the arc overhangs much flatter than
45 degrees. The slicer then adds thin supports along the whole edge (red in
the picture), and they are hard to remove and leave a rough edge. A plain
45-degree chamfer prints cleanly but no longer looks rounded.

`bottom = "tangent"` combines both: the fillet of radius `r` goes down only to
its 45-degree point, and from there a straight 45-degree slope, tangent to the
arc, runs to the bed. Every overhang is 45 degrees or steeper, so it prints
without supports, and the edge still looks rounded. The straight part is
0.29 r high and meets the bed 0.59 r in from the side face (for r = 2: 0.6 mm
high, 1.2 mm in).

![bottom edge profiles](previews/fillet_bottom_sections.png)

Use it on rounded parts whose bottom edges lie on the bed:
`rounded_cube([40, 30, 10], 2, bottom = "tangent")`, or
`rounded_extrude(h, r, bottom = "tangent")` for a convex 2D outline. The
default `"chamfer"` stays for parts where a chamfer is fine; `"round"` only
where supports do not matter, `"sharp"` for a plain edge.

The extrude modules use `hull()`: give them convex shapes, split concave
ones into convex parts. Edge negatives lie along X with the material on the
-Y / -Z side; rotate and move them onto the edge.

### Credits

`bridged_hole` in the `"diamond"` style follows the idea of
[gregsaun/vertical_hole](https://github.com/gregsaun/vertical_hole)
(Grégoire Saunier, MIT License), reimplemented here.

`bridged_counterbore` uses the "hanging holes" or "sequential bridging"
technique, an old community trick, as described by nophead (Chris Palmer) in
[Buried nuts and hanging holes](https://hydraraptor.blogspot.com/2014/03/buried-nuts-and-hanging-holes.html)
(2014) and by Angus of Maker's Muse in
[a video](https://www.youtube.com/watch?v=KBuWcT8XkhA) (2023), who picked it
up from printed parts of Prusa Research printers. The original author of the
technique is not known.

## Česky

Pomůcky pro 3D tisk v OpenSCADu na FDM tiskárně, navržené pro tisk bez
podpěr:

- `holes/` - válcová a kuželová zahloubení ze strany podložky, vodorovné
  otvory, kapsy na matice
- `chamfers/` - zkosení hran a rohů pod 45°
- `fillets/` - zaoblení hran a rohů

Každý druh pomůcek má svou složku; v ní jeden soubor na každý typ,
`all.scad` se vším a `demo.scad` jako zkušební model. Obrázky v `previews/`
vytváří `render_previews.ps1`.

### Instalace

Repozitář naklonujte k ostatním projektům a složku, ve které klon leží,
přidejte do cesty knihoven OpenSCADu `OPENSCADPATH`, ať ho OpenSCAD najde
bez cesty. Windows (PowerShell, spustit ve složce s klonem, pak OpenSCAD
restartovat):

```
[Environment]::SetEnvironmentVariable("OPENSCADPATH", "$PWD", "User")
```

Linux a macOS: `export OPENSCADPATH=<složka s klonem>` v profilu shellu.
Více složek se odděluje `;` (Windows) nebo `:`.

Klon nepropojujte do složky knihoven OpenSCADu přes junction ani symbolický
odkaz: OpenSCAD 2021.01 na Windows pak spadne u souborů, které načítají
další soubory knihovny (`cube.scad`, `all.scad`).

Pak v kterémkoli modelu připojte jen soubory, které používáte (viz
tabulky), nebo celou složku najednou:

```
use <OpenscadPrintLib/holes/counterbore.scad>
use <OpenscadPrintLib/holes/all.scad>
```

Knihovnu mějte jen v jednom klonu, do projektů ji nekopírujte.

### Aktualizace knihovny v projektech (současný stav)

Popis toho, jak projekty dnes zacházejí se změnami knihovny. Není to hotové
řešení; otevřené body jsou na konci.

Knihovna se do projektů nekopíruje ani nepřipíná (žádný git submodule):
každý projekt ji načítá z jednoho klonu přes `OPENSCADPATH`. Změna knihovny
se tak projeví ve všech projektech najednou, při jejich dalším otevření nebo
renderu. To je záměr, ale commitnuté výstupy projektu (STL, PNG) pak mohou
pocházet ze starší verze knihovny, než je ta na disku.

Co dnes dělají projekty s díly pro 3D tisk:

1. **Zapsat verzi.** Renderovací skript projektu před renderem zapíše do
   `output/library_version.txt` commit knihovny a poznámku
   `(uncommitted changes)`, když mají používané složky knihovny necommitnuté
   změny. Soubor se commituje spolu s výstupy. Příklad (PowerShell):

   ```powershell
   $lib = Join-Path $PSScriptRoot "..\OpenscadPrintLib"
   $libCommit = git -C $lib rev-parse HEAD
   $libDirty = if (git -C $lib status --porcelain -- holes chamfers fillets) { " (uncommitted changes)" } else { "" }
   Set-Content (Join-Path $out "library_version.txt") "OpenscadPrintLib $libCommit$libDirty"
   ```

2. **Ručně ověřit, jestli je potřeba znovu renderovat.** Po změně knihovny
   vypsat změny od zapsaného commitu ve složkách nebo souborech, které
   projekt používá; prázdný výpis znamená, že výstupy jsou pořád aktuální:

   ```powershell
   git -C ..\OpenscadPrintLib log <zapsaný commit>..HEAD -- holes chamfers fillets
   ```

3. **Po renderu porovnat geometrii, ne soubory.** OpenSCAD zapisuje plochy
   STL pokaždé v jiném pořadí, takže se soubor změní, i když tvar ne.
   Rozhoduje objem, počet ploch a rozměry (u PNG rozdíl pixelů); výstupy se
   stejnou geometrií se vrátí (`git checkout -- <soubor>`), aby nevznikaly
   prázdné commity.

Otevřené body:

- Krok 2 je ruční. Nic na něj neupozorní, takže projekt může mít výstupy ze
  starší verze knihovny, aniž si toho někdo všimne.
- Kontrola pracuje po složkách nebo souborech. Ohlásí i změnu, která
  geometrii projektu nemění (třeba komentář); krok 3 pak ukáže, že se nic
  nezměnilo.
- Změna výchozí hodnoty v knihovně (třeba náběhu u matic) změní každý
  projekt, který na ní stojí, při jeho dalším renderu.
- Mimo tento počítač vidí projekt knihovnu jen ve verzi, kterou si kdo
  naklonoval; `library_version.txt` říká, ze kterého commitu výstupy jsou.

### Otvory

Všechny moduly otvorů jsou negativy: odečítají se přes `difference()`.

| Soubor v `holes/` | Modul | Použití | Náhled |
|---|---|---|---|
| `counterbore.scad` | `bridged_counterbore(d_small, d_large, h_large, h_total, layer_h, rot, fn, size)` | válcové zahloubení ze strany podložky; nad širokým otvorem dvě vrstvy mostů (drážka, pak čtverec), otvor zůstane průchozí; `size` pro imbusovou hlavu ISO 4762 | <img src="previews/holes/counterbore.png" width="160" alt="counterbore"><br><sub>"M3"</sub><br><img src="previews/holes/counterbore_m4.png" width="160" alt="counterbore_m4"><br><sub>"M4"</sub> |
| `countersink.scad` | `countersink_bed(d_head, d_hole, h_total, sink, fn, size)` | kuželové zahloubení 90° ze strany podložky (převis 45°); `size` pro zápustnou hlavu ISO 10642 | <img src="previews/holes/countersink.png" width="160" alt="countersink"><br><sub>"M3"</sub><br><img src="previews/holes/countersink_m4.png" width="160" alt="countersink_m4"><br><sub>"M4"</sub> |
| `bridged_hole.scad` | `bridged_hole(d, l, layer_h, k, center, style, size)` | vodorovný kulatý otvor s mostem jedné vrstvy nahoře; `size` místo `d` pro otvor pro šroub; `style = "tangent"` (výchozí, tečný: přímky 45° tečné ke kružnici, žádný převis plošší než 45°) nebo `"diamond"` (kosočtverec: užší most podle gregsaun, šířku řídí `k`) | <img src="previews/holes/bridged_hole_tangent.png" width="160" alt="bridged_hole_tangent"><br><sub>"tangent"</sub><br><img src="previews/holes/bridged_hole_diamond.png" width="160" alt="bridged_hole_diamond"><br><sub>"diamond"</sub><br><img src="previews/holes/bridged_hole_m4.png" width="160" alt="bridged_hole_m4"><br><sub>size = "M4"</sub> |
| `teardrop.scad` | `teardrop_hole(d, l, flat, center, size)` | vodorovný otvor jako kapka (špička 45° nahoře); `size` místo `d` pro otvor pro šroub | <img src="previews/holes/teardrop.png" width="160" alt="teardrop"><br><sub>flat = false</sub><br><img src="previews/holes/teardrop_flat.png" width="160" alt="teardrop_flat"><br><sub>flat = true</sub> |
| `nut_pockets.scad` | `nut_pocket(style, size, s, t, open_len, c, d, l, layer_h, orient)` | kapsa na matici s drážkou, matice se zasouvá drážkou; včetně otvoru pro šroub (`d`, délka `l`); `orient = "lying"` (výchozí, matice naležato, šroub svisle, drážka do boku, nad kapsou zavěšený otvor) nebo `"standing"` (matice nastojato, šroub vodorovně, matice se vkládá shora, otvor jako `bridged_hole`); `style = "hex"` (výchozí, šestihranná matice ISO 4032 / DIN 934) nebo `"square"` (čtvercová matice DIN 562); `size = "M3"` (výchozí) nebo `"M4"` volí velikost matice a otvoru pro šroub (tabulka níže); náběh `c` na ústí drážky (45°, volitelně, ve výchozím stavu vypnutý, např. `c = 0.5`; jen když se matice vkládá otvorem kolmým na plochu, ve které otvor je, na šikmé ploše nevypadá hezky); jiné velikosti přes `s`, `t` a `d`, které mají přednost před `size` | <img src="previews/holes/nut_pocket_hex_lying.png" width="160" alt="nut_pocket_hex_lying"><br><sub>"hex" naležato</sub><br><img src="previews/holes/nut_pocket_square_lying.png" width="160" alt="nut_pocket_square_lying"><br><sub>"square" naležato</sub><br><img src="previews/holes/nut_pocket_hex_standing.png" width="160" alt="nut_pocket_hex_standing"><br><sub>"hex" nastojato</sub><br><img src="previews/holes/nut_pocket_square_standing.png" width="160" alt="nut_pocket_square_standing"><br><sub>"square" nastojato</sub><br><img src="previews/holes/nut_pocket_square_standing_m4.png" width="160" alt="nut_pocket_square_standing_m4"><br><sub>"square", "M4"</sub> |
| `nut_pockets.scad` | `hex_nut_trap(style, size, af, h, c, d, l, layer_h)` | kapsa na šestihrannou matici zasouvanou ve směru šroubu, včetně otvoru pro šroub, `size = "M3"` (výchozí) nebo `"M4"` (zadané `af`, `h`, `d` mají přednost), náběh `c` (45°, volitelně, ve výchozím stavu vypnutý, např. `c = 0.5`; jen když se matice vkládá otvorem kolmým na plochu, ve které otvor je, na šikmé ploše nevypadá hezky); `style = "bottom"` (výchozí, ze strany podložky, nad kapsou zavěšený otvor), `"top"` (shora, bez mostů) nebo `"side"` (z boku, otvor pro šroub jako `bridged_hole`) | <img src="previews/holes/hex_nut_trap_bottom.png" width="160" alt="hex_nut_trap_bottom"><br><sub>"bottom"</sub><br><img src="previews/holes/hex_nut_trap_top.png" width="160" alt="hex_nut_trap_top"><br><sub>"top"</sub><br><img src="previews/holes/hex_nut_trap_side.png" width="160" alt="hex_nut_trap_side"><br><sub>"side"</sub><br><img src="previews/holes/hex_nut_trap_top_lead_in.png" width="160" alt="hex_nut_trap_top_lead_in"><br><sub>"top", c = 0.5</sub><br><img src="previews/holes/hex_nut_trap_bottom_m4.png" width="160" alt="hex_nut_trap_bottom_m4"><br><sub>"bottom", "M4"</sub> |
| `heat_set_insert.scad` | `heat_set_insert(size, l, length, d, depth, d_screw, span, layer_h, rot, fn)` | otvor pro zatavovací závitovou vložku, `size = "M2"` až `"M10"` (CNC Kitchen, výchozí `"M3"`; `length = "standard"`, `"short"` nebo `"voron"`, tabulka níže) s volnou dírou pro konec šroubu do délky `l`; `span` pro ústí ve stropu vybrání: dvě vrstvy mostů, bez podpěr a bez blány | <img src="previews/holes/heat_set_insert.png" width="160" alt="heat_set_insert"><br><sub>mouth up</sub><br><img src="previews/holes/heat_set_insert_hanging.png" width="160" alt="heat_set_insert_hanging"><br><sub>"span"</sub> |

Metrické velikosti (`holes/metric.scad`): každý modul otvorů má `size = "M3"` nebo `"M4"`
a doplní každý rozměr, který nezadáte (zadané hodnoty mají přednost). Moduly
matic mají výchozí `"M3"`; ostatní moduly potřebují `size` nebo rozměry.

| `size` | Otvor pro šroub `bolt_d` | Válcové zahloubení `socket_counterbore` (imbusová hlava ISO 4762) | Kuželové zahloubení `countersunk_d` (ISO 10642) |
|---|---|---|---|
| `"M3"` | 3,4 | průměr 6,2, hloubka 3,4 (hlava 5,5 x 3) | 6,6 (hlava 6,0) |
| `"M4"` | 4,5 | průměr 8,0, hloubka 4,4 (hlava 7 x 4) | 8,6 (hlava 8,0) |

Velikosti matic (`nut_dims(style, size)` vrací `[s, t, d]`, s vůlí pro tisk):

| `style` | `size` | Matice | `s` | `t` | `d` |
|---|---|---|---|---|---|
| `"hex"` | `"M3"` | ISO 4032 / DIN 934, 5,5 x 2,4 | 5,7 | 2,6 | 3,4 |
| `"hex"` | `"M4"` | ISO 4032 / DIN 934, 7 x 3,2 | 7,2 | 3,4 | 4,5 |
| `"square"` | `"M3"` | DIN 562, 5,5 x 1,8 | 5,8 | 2,2 | 3,4 |
| `"square"` | `"M4"` | DIN 562, 7 x 2,2 | 7,3 | 2,6 | 4,5 |

Zatavovací vložky (`insert_dims(size, length)` vrací `[L, D3, W]`; rozměry podle
doporučení CNC Kitchen pro metrické vložky). Výchozí hloubka díry je `L` + 1 mm;
kolem díry nechte aspoň stěnu `W`:

| `size` | `length` | Vložka | Délka `L` | Díra `D3` | Nejmenší stěna `W` | Otvor pro šroub `bolt_d` |
|---|---|---|---|---|---|---|
| `"M2"` | `"standard"` | M2 x 3 | 3,0 | 3,2 | 1,3 | 2,4 |
| `"M2.5"` | `"standard"` | M2,5 x 4 | 4,0 | 4,0 | 1,6 | 2,9 |
| `"M3"` | `"standard"` | M3 x 5,7 | 5,7 | 4,0 | 1,6 | 3,4 |
| `"M3"` | `"short"` | M3 x 3 | 3,0 | 4,0 | 1,6 | 3,4 |
| `"M3"` | `"voron"` | M3 x 5 x 4 Voron | 4,0 | 4,4 | 1,6 | 3,4 |
| `"M4"` | `"standard"` | M4 x 8,1 | 8,1 | 5,7 | 2,1 | 4,5 |
| `"M4"` | `"short"` | M4 x 4 | 4,0 | 5,7 | 2,1 | 4,5 |
| `"M5"` | `"standard"` | M5 x 9,5 | 9,5 | 6,5 | 2,6 | 5,5 |
| `"M5"` | `"short"` | M5 x 5,8 | 5,8 | 6,5 | 2,6 | 5,5 |
| `"M6"` | `"standard"` | M6 x 12,7 | 12,7 | 8,1 | 3,3 | 6,6 |
| `"M8"` | `"standard"` | M8 x 12,7 | 12,7 | 9,7 | 4,5 | 9,0 |
| `"M10"` | `"standard"` | M10 x 12,7 | 12,7 | 12,0 | 6,0 | 11,0 |

`layer_h` musí odpovídat výšce vrstvy ve sliceru a `h_large` musí být jejím
násobkem, aby mosty padly do vrstev.

`holes/demo.scad` má pro každý typ otvoru samostatnou zkušební kostku
s odstupem (otvory do boku míří dopředu): otevřete ho v OpenSCADu, nebo kostky
vytiskněte a podle nich doladíte vůle pro svou tiskárnu.

Před každou kostkou leží samostatný štítek s druhem otvoru, variantou a velikostí;
`labels = "none"` dá jen kostky.

![holes/demo.scad zepředu shora](previews/holes_demo_top.png)
![holes/demo.scad zespodu, strana podložky](previews/holes_demo_bottom.png)

Řezy `bridged_hole` (vlevo `"tangent"`, vpravo `"diamond"`) a `nut_pocket`
(`"hex"`, `"square"`): `orient = "lying"` ve výšce matice, matice se zasouvá
od horního okraje obrázku; `orient = "standing"` při pohledu ve směru šroubu,
řez maticí (vkládá se shora) a otvorem pro šroub vedle ní:

![řezy bridged_hole](previews/bridged_hole_sections.png)
![řezy nut_pocket](previews/nut_pocket_sections.png)

### Zkosení

| Soubor v `chamfers/` | Modul | Použití | Náhled |
|---|---|---|---|
| `extrude.scad` | `chamfered_extrude(h, c, c_bottom, angle, angle_bottom)` | vytáhne konvexní 2D tvar se zkosenými horními a spodními hranami; každé zkosení: `c = 2` (45°), `c = [dovnitř, dolů]` (dvě vzdálenosti) nebo `c = 3, angle = 30` (vzdálenost a úhel k ploše); `c_bottom = 0`: ostrá hrana na podložce | <img src="previews/chamfers/extrude.png" width="160" alt="extrude"> |
| `rect.scad` | `chamfered_rect(size, c, center)` | 2D obdélník se seříznutými rohy | <img src="previews/chamfers/rect.png" width="160" alt="rect"> |
| `cube.scad` | `chamfered_cube(size, c, c_bottom, center, angle, angle_bottom)` | kvádr se zkosenými hranami; horní a spodní zkosení jako výše, svislé hrany 45° | <img src="previews/chamfers/cube_45.png" width="160" alt="cube_45"><br><sub>45°</sub><br><img src="previews/chamfers/cube_two_distances.png" width="160" alt="cube_two_distances"><br><sub>dvě vzdálenosti</sub><br><img src="previews/chamfers/cube_angle.png" width="160" alt="cube_angle"><br><sub>vzdálenost a úhel</sub><br><img src="previews/chamfers/cube_sharp_bottom.png" width="160" alt="cube_sharp_bottom"><br><sub>ostrý spodek</sub> |
| `edge.scad` | `chamfer_edge(l, c)`, `chamfer_edge(l, d1 =, d2 =)`, `chamfer_edge(l, d =, angle =)` | negativ: zkosí jednu hranu hotového dílu; tři typy: 45° / stejné vzdálenosti `c`, nesouměrné (dvě vzdálenosti, `d1` po horní ploše, `d2` po boční), vzdálenost a úhel (`d` po horní ploše, `angle` k ní) | <img src="previews/chamfers/edge_45.png" width="160" alt="edge_45"><br><sub>45°</sub><br><img src="previews/chamfers/edge_two_distances.png" width="160" alt="edge_two_distances"><br><sub>dvě vzdálenosti</sub><br><img src="previews/chamfers/edge_angle.png" width="160" alt="edge_angle"><br><sub>vzdálenost a úhel</sub> |

Štítky v demu uvádějí modul, typ a velikost (`labels = false`: jen díly).

![chamfers/demo.scad](previews/chamfers_demo.png)

### Zaoblení

| Soubor v `fillets/` | Modul | Použití | Náhled |
|---|---|---|---|
| `extrude.scad` | `rounded_extrude(h, r, bottom)` | vytáhne konvexní 2D tvar se zaoblenými horními hranami; spodní hrany `"chamfer"` (výchozí, 45°, bez podpěr), `"tangent"` (zaoblené, spodní část je 45° sklon, bez podpěr), `"round"` nebo `"sharp"` | <img src="previews/fillets/extrude.png" width="160" alt="extrude"> |
| `rect.scad` | `rounded_rect(size, r, center)` | 2D obdélník se zaoblenými rohy | <img src="previews/fillets/rect.png" width="160" alt="rect"> |
| `cube.scad` | `rounded_cube(size, r, bottom, center)` | kvádr se zaoblenými hranami, spodek jako výše | <img src="previews/fillets/cube_chamfer.png" width="160" alt="cube_chamfer"><br><sub>spodek "chamfer"</sub><br><img src="previews/fillets/cube_tangent.png" width="160" alt="cube_tangent"><br><sub>spodek "tangent"</sub><br><img src="previews/fillets/cube_round.png" width="160" alt="cube_round"><br><sub>spodek "round"</sub><br><img src="previews/fillets/cube_sharp.png" width="160" alt="cube_sharp"><br><sub>spodek "sharp"</sub> |
| `edge.scad` | `fillet_edge(l, r, center)` | negativ: zaoblí jednu hranu hotového dílu (ne spodní hranu, tam `chamfer_edge`) | <img src="previews/fillets/edge.png" width="160" alt="edge"> |

Štítky v demu uvádějí modul, typ a velikost (`labels = false`: jen díly).

![fillets/demo.scad](previews/fillets_demo.png)

#### Zaoblená spodní hrana bez podpor (`bottom = "tangent"`)

Zaoblená hrana na straně podložky by vypadala nejpřirozeněji, jenže její
nejnižší část začíná skoro vodorovně: u podložky převisá oblouk mnohem
plošeji než 45°. Slicer pak podél celé hrany přidá tenké podpory (na obrázku
červeně), které se špatně odstraňují a nechávají hrubou hranu. Obyčejné
zkosení 45° se vytiskne čistě, ale už nevypadá zaobleně.

`bottom = "tangent"` spojuje obojí: zaoblení s poloměrem `r` jde dolů jen po
svůj bod 45° a odtud k podložce vede rovná šikmina 45°, tečná k oblouku.
Všechny převisy mají 45° nebo strměji, takže se díl tiskne bez podpor a hrana
přesto vypadá zaobleně. Rovná část je vysoká 0,29 r a podložky se dotkne
0,59 r od boční stěny (pro r = 2: výška 0,6 mm, 1,2 mm dovnitř).

![profily spodní hrany](previews/fillet_bottom_sections.png)

Použijte ho u zaoblených dílů, jejichž spodní hrany leží na podložce:
`rounded_cube([40, 30, 10], 2, bottom = "tangent")`, nebo
`rounded_extrude(h, r, bottom = "tangent")` pro konvexní 2D obrys. Výchozí
`"chamfer"` zůstává pro díly, kde zkosení nevadí; `"round"` jen tam, kde
podpory nevadí, `"sharp"` pro ostrou hranu.

Moduly pro vytažení používají `hull()`: dávejte jim konvexní tvary, nekonvexní
rozdělte na konvexní části. Negativy pro hrany leží podél osy X a materiál je
na straně -Y / -Z; natočte je a posuňte na hranu.

### Poděkování

`bridged_hole` ve tvaru `"diamond"` vychází z nápadu
[gregsaun/vertical_hole](https://github.com/gregsaun/vertical_hole)
(Grégoire Saunier, licence MIT), zde napsaný znovu.

`bridged_counterbore` používá techniku zavěšených děr („hanging holes“,
„sequential bridging“), starý trik z komunity, jak ji popsal nophead (Chris
Palmer) v článku
[Buried nuts and hanging holes](https://hydraraptor.blogspot.com/2014/03/buried-nuts-and-hanging-holes.html)
(2014) a Angus z Maker's Muse ve
[videu](https://www.youtube.com/watch?v=KBuWcT8XkhA) (2023), který ji převzal
z tištěných dílů tiskáren Prusa Research. Původního autora techniky neumím
určit.

## License

CC BY-NC-SA 4.0 (Creative Commons Attribution-NonCommercial-ShareAlike), see
`LICENSE`. Versions up to commit 9ee134c were released under the MIT License.

CC BY-NC-SA 4.0 (Creative Commons Uveďte původ-Neužívejte komerčně-Zachovejte
licenci), viz `LICENSE`. Verze do commitu 9ee134c vyšly pod licencí MIT.

## AI Disclosure

Knihovna a dokumentace vznikly s pomocí Claude Code (Anthropic).

Library and documentation were created with the help of Claude Code (Anthropic).

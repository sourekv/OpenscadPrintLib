# OpenscadPrintLib

[English](#english) | [Česky](#česky)

## English

OpenSCAD helpers for 3D printing. First part: modules for holes that print on an FDM printer without supports:
counterbores and countersinks opening on the bed side, horizontal holes,
nut pockets.

Each kind of helper has its own folder (now `holes/`); inside it, one file per
type, `all.scad` with everything and `demo.scad` as a test model.

### Install

Clone the repository next to your other projects and link it into the
OpenSCAD user library folder, so OpenSCAD finds it without a path. Windows
(PowerShell, run from the folder with the clone):

```
New-Item -ItemType Junction -Path "$([Environment]::GetFolderPath("MyDocuments"))\OpenSCAD\libraries\OpenscadPrintLib" -Target "$PWD\OpenscadPrintLib"
```

On Linux and macOS use `ln -s`. The library folder is:

- Windows: `Documents\OpenSCAD\libraries\OpenscadPrintLib`
- Linux: `~/.local/share/OpenSCAD/libraries/OpenscadPrintLib`
- macOS: `~/Documents/OpenSCAD/libraries/OpenscadPrintLib`

Then in any model attach only the hole types you use (one file each, see
the table), or all of them at once:

```
use <OpenscadPrintLib/holes/counterbore.scad>
use <OpenscadPrintLib/holes/all.scad>
```

Keep one clone of the library and link it; do not copy it into projects.

### Modules

All modules are negatives: subtract them with `difference()`.

| File in `holes/` | Module | Use |
|---|---|---|
| `counterbore.scad` | `bridged_counterbore(d_small, d_large, h_large, h_total, layer_h, rot)` | counterbore on the bed side; two bridge layers (slot, then square) above the wide bore, the hole stays open |
| `countersink.scad` | `countersink_bed(d_head, d_hole, h_total, sink)` | 90° countersink on the bed side (45° overhang) |
| `bridged_hole.scad` | `bridged_hole(d, l, layer_h, k)` | horizontal round hole with a one-layer bridge on top |
| `teardrop.scad` | `teardrop_hole(d, l, flat)` | horizontal hole as a teardrop (45° point on top) |
| `nut_pockets.scad` | `square_nut_pocket(s, t, open_len)` | pocket for a square nut (DIN 562), opening sideways |
| `nut_pockets.scad` | `hex_nut_trap(af, h)` | hex nut trap, vertical bolt |

`layer_h` must equal the slicer layer height, and `h_large` must be a multiple
of it, so the bridge layers fall on slicer layers.

`holes/demo.scad` is a test block with every hole type: open it in
OpenSCAD, or print it to tune the clearances for your printer.

### Credits

`bridged_hole` follows the idea of
[gregsaun/vertical_hole](https://github.com/gregsaun/vertical_hole)
(Grégoire Saunier, MIT License), reimplemented here.

## Česky

Pomůcky pro 3D tisk v OpenSCADu. První část: moduly na otvory, které se na FDM tiskárně vytisknou bez podpěr:
válcová a kuželová zahloubení ze strany podložky, vodorovné otvory, kapsy na matice.

Každý druh pomůcek má svou složku (zatím `holes/`); v ní jeden soubor na
každý typ, `all.scad` se vším a `demo.scad` jako zkušební model.

### Instalace

Repozitář naklonujte k ostatním projektům a do uživatelské složky knihoven
OpenSCADu na něj dejte odkaz, ať ho OpenSCAD najde bez cesty. Windows
(PowerShell, spustit ve složce s klonem):

```
New-Item -ItemType Junction -Path "$([Environment]::GetFolderPath("MyDocuments"))\OpenSCAD\libraries\OpenscadPrintLib" -Target "$PWD\OpenscadPrintLib"
```

Na Linuxu a macOS použijte `ln -s`. Složka knihoven je:

- Windows: `Dokumenty\OpenSCAD\libraries\OpenscadPrintLib`
- Linux: `~/.local/share/OpenSCAD/libraries/OpenscadPrintLib`
- macOS: `~/Documents/OpenSCAD/libraries/OpenscadPrintLib`

Pak v kterémkoli modelu připojte jen typy otvorů, které používáte (každý
má svůj soubor, viz tabulka), nebo všechny najednou:

```
use <OpenscadPrintLib/holes/counterbore.scad>
use <OpenscadPrintLib/holes/all.scad>
```

Knihovnu mějte jen v jednom klonu s odkazem, do projektů ji nekopírujte.

### Moduly

Všechny moduly jsou otvory: odečítají se přes `difference()`.

| Soubor v `holes/` | Modul | Použití |
|---|---|---|
| `counterbore.scad` | `bridged_counterbore(d_small, d_large, h_large, h_total, layer_h, rot)` | válcové zahloubení ze strany podložky; nad širokým otvorem dvě vrstvy mostů (drážka, pak čtverec), otvor zůstane průchozí |
| `countersink.scad` | `countersink_bed(d_head, d_hole, h_total, sink)` | kuželové zahloubení 90° ze strany podložky (převis 45°) |
| `bridged_hole.scad` | `bridged_hole(d, l, layer_h, k)` | vodorovný kulatý otvor s mostem jedné vrstvy nahoře |
| `teardrop.scad` | `teardrop_hole(d, l, flat)` | vodorovný otvor jako kapka (špička 45° nahoře) |
| `nut_pockets.scad` | `square_nut_pocket(s, t, open_len)` | kapsa na čtvercovou matici (DIN 562), otevřená do boku |
| `nut_pockets.scad` | `hex_nut_trap(af, h)` | kapsa na šestihrannou matici, svislý šroub |

`layer_h` musí odpovídat výšce vrstvy ve sliceru a `h_large` musí být jejím
násobkem, aby mosty padly do vrstev.

`holes/demo.scad` je zkušební blok se všemi typy otvorů: otevřete ho
v OpenSCADu, nebo ho vytiskněte a podle něj doladíte vůle pro svou tiskárnu.

### Poděkování

`bridged_hole` vychází z nápadu
[gregsaun/vertical_hole](https://github.com/gregsaun/vertical_hole)
(Grégoire Saunier, licence MIT), zde napsaný znovu.

## License

MIT, see `LICENSE`.

## AI Disclosure

Library and documentation were created with the help of Claude Code (Anthropic).

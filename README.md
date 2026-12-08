# OpenscadPrintLib

[English](#english) | [Česky](#česky)

## English

OpenSCAD helpers for 3D printing. First part: modules for holes that print on an FDM printer without supports:
counterbores and countersinks opening on the bed side, horizontal holes,
nut pockets.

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

Then in any model:

```
use <OpenscadPrintLib/holes.scad>
```

A project that goes to its own repository can add this library as a git
submodule in its folder, so it opens on other computers too.

### Modules

All modules are negatives: subtract them with `difference()`.

| Module | Use |
|---|---|
| `bridged_counterbore(d_small, d_large, h_large, h_total, layer_h, rot)` | counterbore on the bed side; two bridge layers (slot, then square) above the wide bore, the hole stays open |
| `countersink_bed(d_head, d_hole, h_total, sink)` | 90° countersink on the bed side (45° overhang) |
| `bridged_hole(d, l, layer_h, k)` | horizontal round hole with a one-layer bridge on top |
| `teardrop_hole(d, l, flat)` | horizontal hole as a teardrop (45° point on top) |
| `square_nut_pocket(s, t, open_len)` | pocket for a square nut (DIN 562), opening sideways |
| `hex_nut_trap(af, h)` | hex nut trap, vertical bolt |

`layer_h` must equal the slicer layer height, and `h_large` must be a multiple
of it, so the bridge layers fall on slicer layers.

`holes_demo.scad` is a test block with every hole type: open it in
OpenSCAD, or print it to tune the clearances for your printer.

### Credits

`bridged_hole` follows the idea of
[gregsaun/vertical_hole](https://github.com/gregsaun/vertical_hole)
(Grégoire Saunier, MIT License), reimplemented here.

## Česky

Pomůcky pro 3D tisk v OpenSCADu. První část: moduly na otvory, které se na FDM tiskárně vytisknou bez podpěr:
válcová a kuželová zahloubení ze strany podložky, vodorovné otvory, kapsy na matice.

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

Pak v kterémkoli modelu:

```
use <OpenscadPrintLib/holes.scad>
```

Projekt s vlastním repozitářem si může knihovnu přidat jako git submodule do
své složky, aby šel otevřít i na jiném počítači.

### Moduly

Všechny moduly jsou otvory: odečítají se přes `difference()`.

| Modul | Použití |
|---|---|
| `bridged_counterbore(d_small, d_large, h_large, h_total, layer_h, rot)` | válcové zahloubení ze strany podložky; nad širokým otvorem dvě vrstvy mostů (drážka, pak čtverec), otvor zůstane průchozí |
| `countersink_bed(d_head, d_hole, h_total, sink)` | kuželové zahloubení 90° ze strany podložky (převis 45°) |
| `bridged_hole(d, l, layer_h, k)` | vodorovný kulatý otvor s mostem jedné vrstvy nahoře |
| `teardrop_hole(d, l, flat)` | vodorovný otvor jako kapka (špička 45° nahoře) |
| `square_nut_pocket(s, t, open_len)` | kapsa na čtvercovou matici (DIN 562), otevřená do boku |
| `hex_nut_trap(af, h)` | kapsa na šestihrannou matici, svislý šroub |

`layer_h` musí odpovídat výšce vrstvy ve sliceru a `h_large` musí být jejím
násobkem, aby mosty padly do vrstev.

`holes_demo.scad` je zkušební blok se všemi typy otvorů: otevřete ho
v OpenSCADu, nebo ho vytiskněte a podle něj doladíte vůle pro svou tiskárnu.

### Poděkování

`bridged_hole` vychází z nápadu
[gregsaun/vertical_hole](https://github.com/gregsaun/vertical_hole)
(Grégoire Saunier, licence MIT), zde napsaný znovu.

## License

MIT, see `LICENSE`.

## AI Disclosure

Library and documentation were created with the help of Claude Code (Anthropic).

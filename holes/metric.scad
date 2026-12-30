// holes/metric.scad - metric bolt and nut sizes with print clearance (FDM)
// Units mm. Every hole module takes size = "M3" or "M4" and fills in each
// dimension not passed explicitly from these tables; explicit values win.
//     use <OpenscadPrintLib/holes/metric.scad>   (or any hole module file)
//
// size  bolt hole  socket head counterbore  countersunk head
//       (ISO 273   ISO 4762 head d x k:     ISO 10642 head d:
//        medium)   [d_large, h_large]       d_head
// M3    3.4        5.5 x 3   -> [6.2, 3.4]  6.0 -> 6.6
// M4    4.5        7.0 x 4   -> [8.0, 4.4]  8.0 -> 8.6
//
// bolt_d alone also knows M2 2.4, M2.5 2.9, M5 5.5, M6 6.6, M8 9 and M10 11
// (used by heat_set_insert).
//
// Nuts, nut_dims(style, size) = [s, t, d]:
//   s = across flats (hex) / side (square) + 0.2 (hex) or 0.3 (square)
//   t = nut height + 0.2 (hex) or 0.4 (square), d = bolt hole
//   hex    M3 ISO 4032 / DIN 934 (5.5 x 2.4): [5.7, 2.6, 3.4]
//   hex    M4 ISO 4032 / DIN 934 (7 x 3.2):   [7.2, 3.4, 4.5]
//   square M3 DIN 562 (5.5 x 1.8):            [5.8, 2.2, 3.4]
//   square M4 DIN 562 (7 x 2.2):              [7.3, 2.6, 4.5]

function metric_row(size) =
    let(t = [["M3", 3.4, [6.2, 3.4], 6.6], ["M4", 4.5, [8.0, 4.4], 8.6]],
        m = [for (r = t) if (r[0] == size) r])
    assert(len(m) == 1, str("no metric size \"", size, "\" (use \"M3\" or \"M4\")"))
    m[0];

// clearance hole (ISO 273 medium)
function bolt_d(size) =
    let(t = [["M2", 2.4], ["M2.5", 2.9], ["M3", 3.4], ["M4", 4.5], ["M5", 5.5],
             ["M6", 6.6], ["M8", 9.0], ["M10", 11.0]],
        m = [for (r = t) if (r[0] == size) r[1]])
    assert(len(m) == 1, str("bolt_d: no size \"", size, "\" (M2, M2.5, M3, M4, M5, M6, M8, M10)"))
    m[0];
function socket_counterbore(size) = metric_row(size)[2];  // [d_large, h_large]
function countersunk_d(size) = metric_row(size)[3];       // d_head at the surface

function nut_dims(style, size) =
    let(t = [["hex", "M3", [5.7, 2.6, 3.4]], ["hex", "M4", [7.2, 3.4, 4.5]],
             ["square", "M3", [5.8, 2.2, 3.4]], ["square", "M4", [7.3, 2.6, 4.5]]],
        m = [for (r = t) if (r[0] == style && r[1] == size) r[2]])
    assert(len(m) == 1, str("nut_dims: no size \"", size, "\" for style \"", style,
                            "\" (use \"M3\" or \"M4\")"))
    m[0];

// heat-set inserts, CNC Kitchen "Dimensions & Design Guidelines, metric size
// inserts": [insert length L, hole diameter D3, min. wall thickness W]
function insert_dims(size, length = "standard") =
    let(t = [["M2",   "standard", [ 3.0,  3.2, 1.3]],
             ["M2.5", "standard", [ 4.0,  4.0, 1.6]],
             ["M3",   "standard", [ 5.7,  4.0, 1.6]],
             ["M3",   "short",    [ 3.0,  4.0, 1.6]],
             ["M3",   "voron",    [ 4.0,  4.4, 1.6]],    // M3 x 5 x 4
             ["M4",   "standard", [ 8.1,  5.7, 2.1]],
             ["M4",   "short",    [ 4.0,  5.7, 2.1]],
             ["M5",   "standard", [ 9.5,  6.5, 2.6]],
             ["M5",   "short",    [ 5.8,  6.5, 2.6]],
             ["M6",   "standard", [12.7,  8.1, 3.3]],
             ["M8",   "standard", [12.7,  9.7, 4.5]],
             ["M10",  "standard", [12.7, 12.0, 6.0]]],
        m = [for (r = t) if (r[0] == size && r[1] == length) r[2]])
    assert(len(m) == 1, str("insert_dims: no ", length, " insert \"", size,
                            "\" (M2 to M10 \"standard\", M3 to M5 \"short\", M3 \"voron\")"))
    m[0];

// value v if given, else the table value from size; error if neither
function metric_pick(v, size, f, name) =
    !is_undef(v) ? v
    : assert(!is_undef(size), str(name, " missing: pass it or size = \"M3\" / \"M4\""))
      f(size);

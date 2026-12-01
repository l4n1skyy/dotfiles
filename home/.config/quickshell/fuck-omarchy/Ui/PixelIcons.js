.pragma library

// Pixel icons for the bar's Nerd Font icons, so every icon matches the pixel
// font (whatever the theme). Where Cozette has a glyph for the icon, its
// bitmap is used (the "cz-" art, copied from CozetteVector at its native 13 px;
// to add one, render the glyph with PIL ImageFont at size 13, fontmode "1");
// otherwise the art is drawn here. PixelIcon draws either at 2 device px per
// pixel (Cozette at 26 px). OpticalGlyph and WidgetButton look each glyph up
// here; anything not listed is drawn by the font as before.
//
// Art: one string per row, "#" = lit, "+" = dim, anything else = clear.
// A name ending in "-dim" is that art all dim (the "off" states).

var art = {
  // Pixel icon set (the user's, 11x11 from ~/Downloads/*-regular-pixel.svg;
  // blank rows kept so the set shares one box and centres alike)
  "bluetooth": ["..#..", "..##.", "#.#.#", ".###.", "..#..", ".###.", "#.#.#", "..##.", "..#.."],
  "bluetooth-connected": ["....#....", "....##...", "..#.#.#..", "...###...", "#...#...#", "...###...", "..#.#.#..", "....##...", "....#...."],
  "bluetooth-off": ["#...#....", ".#..##...", "..#.#.#..", "...#.#...", "....#....", "...#.#...", "..#.#.#..", "....##.#.", "....#...#"],
  "monitor": ["...........", ".#########.", "#.........#", "#.........#", "#.........#", "#.........#", "#.........#", ".#########.", ".....#.....", "...#####...", "..........."],
  "headphones": ["...#####...", "..#.....#..", ".#.......#.", "#.........#", "#.........#", "###.....###", "#.#.....#.#", "#.#.....#.#", ".##.....##."],
  "headset": ["...#####...", "..#.....#..", ".#.......#.", "#.........#", "#.........#", "###.....###", "#.#.....#.#", "#.#.....#.#", ".##.....##.", ".#.........", "..####....."],
  "speaker-3": ["....##......", "...#.#....#.", "..#..#..#..#", "##...#...#.#", "#....#...#.#", "##...#...#.#", "..#..#..#..#", "...#.#....#.", "....##......"],
  "speaker-2": ["....##......", "...#.#......", "..#..#..#...", "##...#......", "#....#......", "##...#......", "..#..#..#...", "...#.#......", "....##......"],
  "speaker-1": ["....##......", "...#.#......", "..#..#......", "##...#......", "#....#......", "##...#......", "..#..#......", "...#.#......", "....##......"],
  "speaker-mute": ["#...##......", ".#.#.#....#.", "..#..#..#..#", "##.#.#...#.#", "#...#....#.#", "##...#...#.#", "..#...#.#..#", "...#.#.#..#.", "....##..#..."],
  "moon": ["...........", "...##...#..", "..#.#..#.#.", ".#..#...#..", ".#..#......", ".#...#.....", ".#....####.", ".#.......#.", "..#.....#..", "...#####...", "..........."],
  "wifi-off": ["#..........", ".#.........", "..#.#####..", ".#.#.....#.", "#...#.##..#", "..#..#..#..", ".#..###..#.", "...#...#...", ".....#..#..", ".....#...#.", "..........#"],
  "cpu": ["...........", "...#.#.#...", "...#####...", ".##.....##.", "..#.###.#..", ".##.#.#.##.", "..#.###.#..", ".##.....##.", "...#####...", "...#.#.#...", "..........."],
  "alarm-clock": [".#.......#.", "#..#####..#", "..#..#..#..", ".#...#...#.", ".#...#...#.", ".#...###.#.", ".#.......#.", ".#.......#.", "..#.....#..", ".#.#####.#.", "..........."],
  "crop": ["...........", "...#.......", "...#.......", ".######....", ".......#...", "...#...#...", "...#...#...", "....##.###.", ".......#...", ".......#...", "..........."],
  "caret-up": ["...........", "...........", ".....#.....", "....#.#....", "...#...#...", "..#.....#..", "...........", "...........", "...........", "...........", "..........."],
  "caret-down": ["...........", "...........", "...........", "...........", "...........", "..#.....#..", "...#...#...", "....#.#....", ".....#.....", "...........", "..........."],
  "memory": ["############", "#..........#", "#.##.##.##.#", "..##.##.##..", "#..........#", "############", ".#.#.#..#.#."],
  "mic": ["....###....", "...#...#...", "...#...#...", "...#...#...", ".#.#...#.#.", ".#..###..#.", "..#.....#..", "...#####...", ".....#.....", "...#####...", "..........."],
  "mic-off": ["#...###....", ".#.#...#...", "..#....#...", "...#...#...", ".#..#..#.#.", ".#...#...#.", "..#...#.#..", "...###.#...", ".....#..#..", "...#####.#.", "..........#"],
  "rocket": [".....####", "....#####", "...###.##", ".########", "##.#####.", "....###..", "..#..#...", ".#..##...", "#...#...."],
  // Drawn at half size (1 device px per pixel at scale 1.5): finer art
  // whose strokes are 2 pixels thick, listed in `fine` below.
  "bell": ["......######", "......######", "....##......##", "....##......##", "..##..........##", "..##..........##", "..##..........##", "..##..........##", "..##..........##", "..##..........##", "..##..........##", "##..............##", "##..............##", "##################", "##################", ".", ".....##....##", ".....##....##", ".......####", ".......####"],
  "bell-off": ["##....######", "##....######", "..##........##", "..##........##", "..####........##", "..####........##", "..##..##......##", "..##..##......##", "..##....##....##", "..##....##....##", "..##......##", "##........##", "##..........##", "##############", "################", "..............##", ".....##....##...##", ".....##....##...##", ".......####", ".......####"],
  "bell-ring": ["..##....######....##", "..##....######....##", "##....##......##....##", "##....##......##....##", "....##..........##", "....##..........##", "....##..........##", "....##..........##", "....##..........##", "....##..........##", "....##..........##", "..##..............##", "..##..............##", "..##################", "..##################", ".", ".......##....##", ".......##....##", ".........####", ".........####"],
  "gpu": ["##", "##", "##################", "##################", "##................##", "##...##......##...##", "##...##......##...##", "##.##..##..##..##.##", "##.##..##..##..##.##", "##...##......##...##", "##...##......##...##", "##................##", "##################", "##################", "##....##......##", "##....##......##", "##......######", "##......######"],
  "coffee": [".########.", ".#######.#", ".#######.#", ".########.", ".#######..", "..#####...", "..........", "#########."],
  "rocket-off": [".....####", "....#...#", "...#..#.#", ".##.....#", "##.#...#.", "....#.#..", "..#..#...", ".#..##...", "#...#...."],
  "wifi": ["...........", "...........", "..1111111..", ".1.......1.", "1..22222..1", "..2.....2..", ".2..333..2.", "...3...3...", ".....4.....", ".....4.....", "..........."],
  // Cozette's own icons
  "cz-f111": ["..###..", ".#####.", "#######", "#######", "#######", ".#####.", "..###.."],
  "cz-f051f": ["#######", "#.....#", "#.###.#", ".#.#.#.", "..#.#..", "..#.#..", ".#...#.", "#.....#", "#.....#", "#######"],
  // drawn here
  "ethernet": [
    "..#####..",
    "..#...#..",
    "###...###",
    "#.......#",
    "#.#.#.#.#",
    "#.......#",
    "#########",
  ],
}

var glyphs = {
  // drawn here
  "\u{f0200}": "ethernet", "\u{f078}": "caret-down", "\u{f077}": "caret-up", "\u{f035b}": "cpu", "\u{f061a}": "memory", "\u{f0fb2}": "gpu",
  "\u{f050e}": "moon",
  // wifi by strength (unlit arcs dim)
  "\u{f092f}": "wifi-0", "\u{f091f}": "wifi-1", "\u{f0922}": "wifi-2", "\u{f0925}": "wifi-3",
  "\u{f0928}": "wifi-4", "\u{f092e}": "wifi-off",
  // bluetooth; the connected one has the side marks
  "\u{f00af}": "bluetooth", "\u{f00b1}": "bluetooth-connected", "\u{f00b2}": "bluetooth-off",
  // monitor
  "\u{f0379}": "monitor", "\u{f037a}": "monitor",
  // audio
  "\u{f02ce}": "headphones", "\u{f02d0}": "headphones", "\u{f02cb}": "headset",
  "\u{f028}": "speaker-3", "\u{f027}": "speaker-2", "\u{f026}": "speaker-1", "\u{eee8}": "speaker-mute",
  "\u{f036c}": "mic", "\u{f036d}": "mic-off",
  // indicators, command modules, skyypomoru
  "\u{f0ec2}": "cz-f111", "\u{f009a}": "bell", "\u{f009b}": "bell-off", "\u{f088c}": "bell-ring",
  "\u{f0176}": "coffee", "\u{f0f4}": "coffee", "\u{f017}": "alarm-clock", "\u{f051f}": "cz-f051f",
  "\u{25c9}": "rocket", "\u{25cb}": "rocket-off", "\u{f0e51}": "crop",
}

// Icons kept in the Nerd Font on purpose (the user prefers them): drawn as
// their own piece of text, so the taller icon font doesn't stretch the line
// box and push the text beside them off centre.
var fontIcons = {
  // (none at the moment)
}

// battery 10..100% and charging 10..100% (drawn: Cozette's are twice as tall
// as everything else)
;(function() {
  var plain = [0xf007a, 0xf007b, 0xf007c, 0xf007d, 0xf007e, 0xf007f, 0xf0080, 0xf0081, 0xf0082, 0xf0079]
  var charging = [0xf089c, 0xf0086, 0xf0087, 0xf0088, 0xf089d, 0xf0089, 0xf089e, 0xf008a, 0xf008b, 0xf0085]
  for (var i = 0; i < 10; i++) {
    var fill = Math.max(1, Math.round((i + 1) * 6 / 10))
    glyphs[String.fromCodePoint(plain[i])] = "battery-" + fill
    glyphs[String.fromCodePoint(charging[i])] = "battery-charging-" + fill
  }
  glyphs["\u{f0084}"] = "battery-charging-6"
})()

// Art drawn at half the pixel size (finer drawings, the same overall size).
var fine = { "bell": true, "bell-off": true, "bell-ring": true, "gpu": true }

// Device px to draw an icon lower than centred, where the user asked (its
// weight sits high). Keys match the name's start.
var nudgeDown = { "wifi": 1, "bluetooth": 1, "monitor": 1, "rocket": 1, "memory": 1, "cpu": 1, "gpu": 1 }

// Wifi at 0..4: the dot, then each arc outwards, lights up; the rest dim.
function wifiArt(level) {
  return art.wifi.map(function(row) {
    return row.replace(/[1-4]/g, function(g) { return (5 - Number(g)) <= level ? "#" : "+" })
  })
}

// A battery on its side, 7 rows like the other icons, `fill` of 6 columns
// full, with a bolt after it when charging.
function batteryArt(fill, charging) {
  var rows = ["##########.", "#........#.", "#.######.##", "#.######.##", "#.######.##", "#........#.", "##########."]
  rows = rows.map(function(row, y) {
    if (y < 2 || y > 4) return row
    return row.split("").map(function(c, x) { return x >= 2 && x <= 7 && x - 1 > fill ? "." : c }).join("")
  })
  if (!charging) return rows
  var bolt = ["...#", "..##", ".##.", "####", ".##.", "##..", "#..."]
  return rows.map(function(row, y) { return row + "." + bolt[y] })
}

function rowsFor(name) {
  if (art[name]) return art[name]
  var m = /^wifi-(\d)$/.exec(name)
  if (m) return wifiArt(Number(m[1]))
  m = /^battery-(charging-)?(\d)$/.exec(name)
  if (m) return batteryArt(Number(m[2]), !!m[1])
  m = /^(.*)-dim$/.exec(name)
  if (m && art[m[1]]) return art[m[1]].map(function(row) { return row.replace(/#/g, "+") })
  return null
}

var cache = {}

// { w, h, runs: [{ x, y, w, dim }] }: lit pixels merged into horizontal runs.
function build(name) {
  if (!name) return null
  if (cache[name] !== undefined) return cache[name]
  var rows = rowsFor(name)
  if (!rows) return (cache[name] = null)
  // Trimmed to the lit (or dim) pixels, so an icon is centred by what it
  // shows, not by the blank margin of its source canvas.
  var top = -1, bottom = -1, left = Infinity, right = -1
  for (var r = 0; r < rows.length; r++) {
    var m = /[#+]/.exec(rows[r])
    if (!m) continue
    if (top < 0) top = r
    bottom = r
    left = Math.min(left, m.index)
    right = Math.max(right, Math.max(rows[r].lastIndexOf("#"), rows[r].lastIndexOf("+")))
  }
  if (top < 0) return (cache[name] = null)
  rows = rows.slice(top, bottom + 1).map(function(row) { return row.slice(left, right + 1) })
  var w = 0, runs = []
  for (var y = 0; y < rows.length; y++) {
    var row = rows[y]
    w = Math.max(w, row.length)
    var x = 0
    while (x < row.length) {
      var c = row[x]
      if (c !== "#" && c !== "+") { x++; continue }
      var start = x
      while (x < row.length && row[x] === c) x++
      runs.push({ x: start, y: y, w: x - start, dim: c === "+" })
    }
  }
  var nudge = 0
  for (var key in nudgeDown) if (name.indexOf(key) === 0) nudge = nudgeDown[key]
  return (cache[name] = { w: w, h: rows.length, runs: runs, fine: !!fine[name.replace(/-dim$/, "")], nudge: nudge })
}

function iconName(glyph) {
  return glyphs[glyph] || ""
}

// The text split into plain-text and icon pieces ({ text, icon, fontIcon }),
// or null when it has no icon this file knows (then the caller draws the
// text as usual). fontIcon pieces are a Nerd Font glyph in `text`.
function segments(text) {
  if (!text) return null
  var out = [], buf = "", found = false
  for (var ch of String(text)) {
    var name = glyphs[ch]
    if (name || fontIcons[ch]) {
      if (buf) out.push({ text: buf, icon: "" })
      buf = ""
      out.push(name ? { text: "", icon: name } : { text: ch, icon: "", fontIcon: true })
      found = true
    } else {
      buf += ch
    }
  }
  if (buf) out.push({ text: buf, icon: "" })
  return found ? out : null
}

// How far (logical px, whole device pixels) a font's capitals sit below the
// middle of its line box; icons centred on a line move by this much to sit
// level with the text. Negative = the capitals ride high (Cozette).
function capsShift(ascent, descent, capTop, capHeight, dpr) {
  if (!(capHeight > 0)) return 0
  var capsMiddle = ascent + capTop + capHeight / 2     // capTop < 0: above the baseline
  var boxMiddle = (ascent + descent) / 2
  var d = Math.max(1, dpr || 1)
  return Math.round((capsMiddle - boxMiddle) * d) / d
}

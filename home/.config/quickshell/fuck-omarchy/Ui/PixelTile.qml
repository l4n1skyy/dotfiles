import QtQuick

// A pixel-art tile, for themes that ship apps/bar-tiles.conf (Blasphemous):
// the bar draws it in place of its solid background (behind the whole bar, a
// section or each module; double-click the bar for no background at all), and
// PopupCard behind a card given a pixelLook (the tray's drop-down).
//
// The tile is built from art pixels of `pixel` logical px (2 = 3 screen px at
// scale 1.5, the window frames' size), as plain unantialiased rectangles: a
// whole number of screen pixels wide each, so they come out hard-edged wherever
// the module lands. From the outside in: a dark outline with the corners
// nibbled off, a bevel row lit on the top and left and shaded on the bottom and
// right (short streaks of 2-4 pixels, one shade lighter or darker, like
// hand-placed pixel shading; seeded by the module's name so a tile keeps its
// pattern), and the translucent fill.
Item {
  id: tile

  // From Bar.parseTileLook: { pixel, inset, insetY, pad, fill, outline, lit[], shade[],
  // accent (or null), studs[] (may be empty) }
  property var look: null
  property string seed: ""
  // A picture drawn over the whole item in place of the generated pieces.
  property string art: ""
  readonly property bool pictured: art !== "" && picture.status !== Image.Error

  readonly property real px: look ? look.pixel : 2
  readonly property int cols: look ? Math.floor(width / px) - 2 * look.inset : 0
  readonly property int rows: look ? Math.floor(height / px) - 2 * look.insetY : 0
  readonly property bool drawn: look !== null && cols >= 5 && rows >= 5
  // Centred on whole art pixels.
  readonly property real originX: Math.round((width - cols * px) / 2 / px) * px
  readonly property real originY: Math.round((height - rows * px) / 2 / px) * px

  property var pieces: []

  function hash(a, b, c) {
    var h = 2166136261
    var parts = [a, b, c]
    for (var i = 0; i < parts.length; i++) {
      h ^= parts[i] & 0xffff
      h = Math.imul(h, 16777619)
      h ^= (parts[i] >>> 16)
      h = Math.imul(h, 16777619)
    }
    h ^= h >>> 15
    h = Math.imul(h, 2246822507)
    h ^= h >>> 13
    return h >>> 0
  }

  function seedNumber(text) {
    var h = 7
    for (var i = 0; i < text.length; i++) h = (Math.imul(h, 31) + text.charCodeAt(i)) >>> 0
    return h
  }

  // Streaks along one bevel run: `count` art pixels from (x, y) in direction
  // (dx, dy), each streak a colour from `ramp` around `base`.
  function streaks(out, s, edge, x, y, dx, dy, count, ramp, base) {
    var i = 0
    while (i < count) {
      var len = Math.min(count - i, 2 + hash(s, edge, i) % 3)
      var v = hash(s, edge * 7 + 1, i) % 6
      var idx = base + (v === 0 ? -1 : v === 1 ? 1 : 0)
      idx = Math.max(0, Math.min(ramp.length - 1, idx))
      if (v !== 5 || i === 0) {   // now and then a gap, where the fill shows
        out.push({
          x: originX + (x + dx * i) * px,
          y: originY + (y + dy * i) * px,
          w: (dx ? len : 1) * px,
          h: (dy ? len : 1) * px,
          c: ramp[idx]
        })
      }
      i += len
    }
  }

  function rebuild() {
    if (!drawn || pictured) { pieces = []; return }
    var L = look, C = cols, R = rows, s = seedNumber(seed)
    var out = []
    function rect(x, y, w, h, c) {
      out.push({ x: originX + x * px, y: originY + y * px, w: w * px, h: h * px, c: c })
    }
    // fill, inside the outline
    rect(1, 1, C - 2, R - 2, L.fill)
    // outline, corners left out
    rect(1, 0, C - 2, 1, L.outline)
    rect(1, R - 1, C - 2, 1, L.outline)
    rect(0, 1, 1, R - 2, L.outline)
    rect(C - 1, 1, 1, R - 2, L.outline)
    // the lit top and left, then the shaded bottom and right
    var mid = Math.floor(L.lit.length / 2)
    streaks(out, s, 1, 1, 1, 1, 0, C - 2, L.lit, mid)
    streaks(out, s, 2, 1, 2, 0, 1, R - 4, L.lit, Math.min(L.lit.length - 1, mid + 1))
    var smid = Math.floor(L.shade.length / 2)
    streaks(out, s, 3, 2, R - 2, 1, 0, C - 3, L.shade, smid)
    streaks(out, s, 4, C - 2, 2, 0, 1, R - 4, L.shade, Math.max(0, smid - 1))
    // a highlight at the lit corner, a dark notch at the shaded one
    rect(1, 1, 1, 1, L.lit[0])
    rect(C - 2, R - 2, 1, 1, L.shade[L.shade.length - 1])
    // optional: a line along the bottom, just inside the bevel
    if (L.accent) rect(2, R - 3, C - 4, 1, L.accent)
    // optional: a stud at each corner, a little cross like a reliquary's rivets
    if (L.studs && L.studs.length && C >= 9 && R >= 7) {
      var hi = L.studs[0], lo = L.studs[L.studs.length - 1]
      var corners = [[2, 2], [C - 3, 2], [2, R - 3], [C - 3, R - 3]]
      for (var k = 0; k < corners.length; k++) {
        var x = corners[k][0], y = corners[k][1]
        if (C >= 24) {   // small tiles (one icon) get just the stud's centre
          rect(x - 1, y, 1, 1, lo); rect(x + 1, y, 1, 1, lo)
          rect(x, y - 1, 1, 1, lo); rect(x, y + 1, 1, 1, lo)
        }
        rect(x, y, 1, 1, hi)
      }
    }
    pieces = out
  }

  // Rebuilt once the sizes have settled: a handler that ran straight away could
  // still see the old `drawn` and leave the tile empty.
  function scheduleRebuild() { Qt.callLater(rebuild) }
  onLookChanged: scheduleRebuild()
  onSeedChanged: scheduleRebuild()
  onPicturedChanged: scheduleRebuild()
  onColsChanged: scheduleRebuild()
  onRowsChanged: scheduleRebuild()
  onOriginXChanged: scheduleRebuild()
  onOriginYChanged: scheduleRebuild()
  onDrawnChanged: scheduleRebuild()
  Component.onCompleted: scheduleRebuild()

  Image {
    id: picture
    anchors.fill: parent
    visible: tile.pictured
    source: tile.art
    cache: false   // the path stays the same across theme switches
    smooth: false
  }

  Repeater {
    model: tile.visible ? tile.pieces : []

    Rectangle {
      required property var modelData
      x: modelData.x
      y: modelData.y
      width: modelData.w
      height: modelData.h
      color: modelData.c
      antialiasing: false
    }
  }
}

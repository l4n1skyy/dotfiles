import QtQuick
import QtQuick.Window
import Quickshell
import "PixelIcons.js" as PixelIcons

// A line of text whose icon glyphs (PixelIcons.js) are drawn as pixel art:
// the plain parts stay text in the given font, the icons sit level with its
// capitals. `segments` comes from PixelIcons.segments(text).
Row {
  id: root

  property var segments: []
  property color color: "white"
  property string fontFamily: "monospace"
  property real fontSize: 12
  // A window y (logical px) to centre the icons on, e.g. the bar's text axis,
  // so icons line up across modules whatever box each sits in. NaN: centre
  // on this line's own capitals.
  property real axisY: NaN
  // This line's place in the window, so icons can start on whole device
  // pixels (else some art rows and columns come out a pixel wider than
  // others). Layouts don't announce moves of ancestors, so it is re-read on
  // changes and four times a second.
  property real windowLeft: 0
  property real windowTop: 0
  function readWindowPos() {
    if (!visible) return
    var p = mapToItem(null, 0, 0)
    windowLeft = p.x
    windowTop = p.y
  }
  onXChanged: Qt.callLater(readWindowPos)
  onYChanged: Qt.callLater(readWindowPos)
  onWidthChanged: Qt.callLater(readWindowPos)
  onHeightChanged: Qt.callLater(readWindowPos)
  onVisibleChanged: Qt.callLater(readWindowPos)
  Component.onCompleted: Qt.callLater(readWindowPos)
  Timer { interval: 250; repeat: true; running: root.visible; onTriggered: root.readWindowPos() }
  function snapX(localX) { return Math.round((windowLeft + localX) * dpr) / dpr - windowLeft }
  function snapY(localY) { return Math.round((windowTop + localY) * dpr) / dpr - windowTop }
  // Top (relative to this line) for something `h` tall centred on the
  // axis, in whole device pixels of the window; leans down when it can't be
  // exact (icons riding high read as off centre more than low ones).
  function axisTop(h) { return Math.round(axisY * dpr - h * dpr / 2 + 0.01) / dpr - windowTop }
  // The window's own ratio (1.5 here): Screen's reports 2 under fractional
  // scaling, which would make every "whole device pixel" a fraction.
  readonly property real dpr: QsWindow.window && QsWindow.window.devicePixelRatio > 0 ? QsWindow.window.devicePixelRatio : Math.max(1, Screen.devicePixelRatio || 1)

  FontMetrics { id: metrics; font.family: root.fontFamily; font.pixelSize: Math.max(1, Math.round(root.fontSize)) }
  Text { id: lineBox; visible: false; text: "H"; font: metrics.font }
  TextMetrics { id: lineCaps; font: metrics.font; text: "H" }
  // Middle of the capitals, from the top of a line (logical px).
  readonly property real capsMiddle: lineBox.baselineOffset + lineCaps.tightBoundingRect.y + lineCaps.tightBoundingRect.height / 2

  Repeater {
    model: root.segments || []

    // Every piece is one text line tall (icons may reach past it), so the
    // line sits exactly where a plain label of the same text would.
    Item {
      id: piece
      required property var modelData
      required property int index
      readonly property bool isIcon: modelData.icon !== ""
      readonly property bool isFontIcon: modelData.fontIcon === true
      readonly property rect ink: inkMetrics.tightBoundingRect
      implicitWidth: isIcon ? icon.implicitWidth : label.implicitWidth
      implicitHeight: lineBox.implicitHeight
      width: implicitWidth
      height: implicitHeight

      TextMetrics { id: inkMetrics; font: metrics.font; text: piece.isFontIcon ? piece.modelData.text : "" }

      // Text; or a Nerd Font icon (fontIcon), its ink centred on the capitals.
      // Text right after an icon moves down with it (PixelIcons nudgeDown),
      // so a stat's number stays level with its icon.
      readonly property real textNudge: {
        var prev = index > 0 && root.segments ? root.segments[index - 1] : null
        var art = prev && prev.icon ? PixelIcons.build(prev.icon) : null
        return art ? art.nudge / root.dpr : 0
      }

      Text {
        id: label
        visible: !piece.isIcon
        y: !piece.isFontIcon ? piece.textNudge
          : (!isNaN(root.axisY) ? root.axisTop(piece.ink.height)
            : Math.floor((root.capsMiddle - piece.ink.height / 2) * root.dpr) / root.dpr)
            - label.baselineOffset - piece.ink.y
        textFormat: Text.PlainText
        text: piece.isIcon ? " " : piece.modelData.text
        color: root.color
        font: metrics.font
        renderType: Text.NativeRendering
      }

      PixelIcon {
        id: icon
        visible: piece.isIcon
        // Centred (by its lit pixels) on the axis or this line's capitals,
        // starting on a whole device pixel; a half pixel off leans down.
        x: root.snapX(piece.x + (piece.width - icon.width) / 2) - piece.x
        y: (!isNaN(root.axisY) ? root.axisTop(icon.height)
          : root.snapY(root.capsMiddle - icon.height / 2 + 0.01 / root.dpr))
          + (icon.art ? icon.art.nudge : 0) / root.dpr
        name: piece.modelData.icon
        color: root.color
      }
    }
  }
}

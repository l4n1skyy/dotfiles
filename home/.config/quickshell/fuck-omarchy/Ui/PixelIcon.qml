import QtQuick
import QtQuick.Window
import Quickshell
import "PixelIcons.js" as PixelIcons

// One icon from PixelIcons.js, drawn as unantialiased rectangles of whole
// device pixels (2 per art pixel at scale 1.25-1.5, like the pixel font's own
// pixels), so it stays hard-edged wherever it lands.
Item {
  id: root

  property string name: ""
  property color color: "white"
  property real dimOpacity: 0.3

  // The window's own ratio (1.5 here): Screen's reports 2 under fractional
  // scaling, which would make every "whole device pixel" a fraction.
  readonly property real dpr: QsWindow.window && QsWindow.window.devicePixelRatio > 0 ? QsWindow.window.devicePixelRatio : Math.max(1, Screen.devicePixelRatio || 1)
  readonly property var art: PixelIcons.build(name)
  // Device px per art pixel: 2 at scale 1.5 (the pixel font's own size);
  // half that for "fine" art (PixelIcons.fine), drawn with 2-pixel strokes.
  readonly property int dotDevice: Math.max(1, Math.round(dpr * 4 / 3))
  readonly property real dot: (art && art.fine ? Math.max(1, Math.round(dotDevice / 2)) : dotDevice) / dpr

  implicitWidth: art ? art.w * dot : 0
  implicitHeight: art ? art.h * dot : 0

  // Every art pixel is the same whole number of device pixels only when the
  // icon itself starts on a whole device pixel: PixelText places it so.

  Repeater {
    model: root.art ? root.art.runs : []

    Rectangle {
      required property var modelData
      x: modelData.x * root.dot
      y: modelData.y * root.dot
      width: modelData.w * root.dot
      height: root.dot
      color: root.color
      opacity: modelData.dim ? root.dimOpacity : 1
      antialiasing: false
    }
  }
}

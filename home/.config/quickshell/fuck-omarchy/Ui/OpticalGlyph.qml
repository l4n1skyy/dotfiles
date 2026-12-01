import QtQuick
import qs.Commons
import qs.Commons as Commons
import "PixelIcons.js" as PixelIcons

Item {
  id: root

  property string text: ""
  property string fontFamily: Style.font.family
  property real fontSize: Style.font.body
  property color color: Commons.Colors.foreground
  property bool debugBounds: false
  // Window y that pixel icons centre on (PixelText.axisY); NaN = their own line.
  property real axisY: NaN

  // Icons PixelIcons.js knows are drawn as pixel art instead of the font's glyph.
  readonly property var pixelSegments: PixelIcons.segments(text)
  readonly property int renderedFontSize: Math.max(1, Math.round(fontSize))
  readonly property real tightWidth: pixelSegments ? Math.max(1, pixelLine.implicitWidth) : Math.max(1, glyphMetrics.tightBoundingRect.width)
  readonly property real horizontalCorrection: glyph.implicitWidth / 2 - (glyphMetrics.tightBoundingRect.x + tightWidth / 2)
  readonly property real paintedCenterX: pixelSegments ? pixelLine.x + pixelLine.width / 2 : glyph.x + glyphMetrics.tightBoundingRect.x + tightWidth / 2
  readonly property real baselineY: glyph.y + glyph.baselineOffset

  TextMetrics {
    id: glyphMetrics
    font.family: root.fontFamily
    font.pixelSize: root.renderedFontSize
    text: root.text
  }

  PixelText {
    id: pixelLine
    visible: root.pixelSegments !== null
    anchors.centerIn: parent
    segments: root.pixelSegments || []
    axisY: root.axisY
    color: root.color
    fontFamily: root.fontFamily
    fontSize: root.renderedFontSize
  }

  Text {
    id: glyph
    visible: root.pixelSegments === null
    textFormat: Text.PlainText
    // Keep the shared line box and baseline intact. Correcting only the
    // horizontal painted bounds avoids per-glyph vertical drift.
    anchors.centerIn: parent
    anchors.horizontalCenterOffset: root.horizontalCorrection
    text: root.text
    color: root.color
    font.family: root.fontFamily
    font.pixelSize: root.renderedFontSize
    renderType: Text.NativeRendering
  }

  Rectangle {
    visible: root.debugBounds
    anchors.fill: parent
    color: "transparent"
    border.width: 1
    border.color: "#4488ff"
  }

  Rectangle {
    visible: root.debugBounds
    x: 0
    y: Math.round(root.baselineY)
    width: parent.width
    height: 1
    color: "#44ff88"
  }
}

import QtQuick
import qs.Ui

// A screenshot of the whole (focused) screen, saved and copied like the
// Print key's. Never "active": it shows when the indicators are revealed.
BarIndicator {
  id: root

  active: false
  activeText: "\u{f0e51}"
  inactiveText: "\u{f0e51}"
  activeTooltipText: "Screenshot"
  inactiveTooltipText: "Screenshot"

  onPressed: function() {
    if (root.bar) root.bar.run("fuck-omarchy-capture-screenshot fullscreen")
  }
}

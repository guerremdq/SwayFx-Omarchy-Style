import QtQuick
import Quickshell
import Quickshell.Wayland

// Sway has no focus-grab protocol. A clear sheet under the popup takes the
// click that dismisses it; it stops at the bar, which stays usable.
Scope {
  id: root
  property bool active: false
  property var windows: []
  signal cleared()

  Variants {
    model: root.active ? Quickshell.screens : []
    PanelWindow {
      required property var modelData
      screen: modelData
      color: "transparent"
      anchors { top: true; bottom: true; left: true; right: true }
      exclusionMode: ExclusionMode.Normal
      WlrLayershell.namespace: "omarchy-dismiss"
      WlrLayershell.layer: WlrLayer.Top
      MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: root.cleared()
      }
    }
  }
  Connections {
    target: Hyprland
    enabled: root.active
    function onRawEvent(event) {
      if (event.name === "workspacev2" || event.name === "openwindow") root.cleared()
    }
  }
}

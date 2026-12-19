import QtQuick
// Sway has no global shortcut protocol; Sway key bindings call omarchy-shell instead.
QtObject {
  property string appid: ""
  property string name: ""
  property string description: ""
  property string triggerDescription: ""
  signal pressed()
  signal released()
}

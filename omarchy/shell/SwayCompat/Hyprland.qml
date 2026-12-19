pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Stands in for Quickshell.Hyprland: same names, fed from Sway by sway/hyprctl.
Singleton {
  id: root

  signal rawEvent(var event)

  property var monitors: ({ values: [] })
  property var workspaces: ({ values: [] })
  property var toplevels: ({ values: [] })
  property var focusedMonitor: null
  property var focusedWorkspace: null
  property var activeToplevel: null
  property var _objects: ({})

  Component { id: monitorComponent
    QtObject {
      property int id: -1
      property string name: ""
      property string description: ""
      property int x: 0
      property int y: 0
      property int width: 0
      property int height: 0
      property real scale: 1
      property bool focused: false
      property var activeWorkspace: null
      property var lastIpcObject: ({})
    }
  }
  Component { id: workspaceComponent
    QtObject {
      property int id: -1
      property string name: ""
      property bool active: false
      property bool focused: false
      property bool urgent: false
      property bool hasFullscreen: false
      property var monitor: null
      property var toplevels: ({ values: [] })
      property var lastIpcObject: ({})
      function activate() { root.dispatch('hl.dsp.focus({ workspace = "' + id + '" })') }
    }
  }
  Component { id: toplevelComponent
    QtObject {
      property string address: ""
      property string title: ""
      property bool activated: false
      property bool urgent: false
      property var workspace: null
      property var monitor: null
      property var wayland: null
      property var lastIpcObject: ({})
    }
  }

  function monitorFor(screen) {
    if (!screen) return null
    for (var i = 0; i < monitors.values.length; i++)
      if (monitors.values[i].name === screen.name) return monitors.values[i]
    return null
  }

  function dispatch(expression) { Quickshell.execDetached(["hyprctl", "dispatch", String(expression)]) }
  // Sway pushes every change, so there is nothing to ask for.
  function refreshMonitors() { }
  function refreshWorkspaces() { }
  function refreshToplevels() { }

  // Reuse one object per thing, so bindings and Connections stay attached.
  function keep(seen, key, component) {
    var object = _objects[key] || component.createObject(root)
    seen[key] = object
    return object
  }

  function same(a, b) {
    if (a.length !== b.length) return false
    for (var i = 0; i < a.length; i++) if (a[i] !== b[i]) return false
    return true
  }

  // Sway's tree and the toplevel protocol share no id: match app id and title,
  // then app id alone, each handle used once.
  function bindWayland() {
    var handles = ToplevelManager.toplevels.values.slice()
    var list = toplevels.values
    var left = []
    function take(test) {
      for (var h = 0; h < handles.length; h++) if (test(handles[h])) return handles.splice(h, 1)[0]
      return null
    }
    for (var i = 0; i < list.length; i++) {
      var t = list[i], c = t.lastIpcObject["class"]
      var found = take(function(h) { return h.appId === c && h.title === t.title && h.activated === t.activated })
        || take(function(h) { return h.appId === c && h.title === t.title })
      if (found) { if (t.wayland !== found) t.wayland = found } else left.push(t)
    }
    for (var j = 0; j < left.length; j++) {
      var app = left[j].lastIpcObject["class"]
      var match = take(function(h) { return h.appId === app })
      if (left[j].wayland !== match) left[j].wayland = match
    }
  }

  Connections {
    target: ToplevelManager.toplevels
    function onValuesChanged() { bindTimer.restart() }
  }
  Timer { id: bindTimer; interval: 30; onTriggered: { root.bindWayland(); root.toplevels = { values: root.toplevels.values.slice() } } }

  function apply(state) {
    var seen = {}, mons = [], spaces = [], tops = [], i
    for (i = 0; i < state.monitors.length; i++) {
      var mi = state.monitors[i], m = keep(seen, "m" + mi.name, monitorComponent)
      m.id = mi.id; m.name = mi.name; m.description = mi.description; m.x = mi.x; m.y = mi.y
      m.width = mi.width; m.height = mi.height; m.scale = mi.scale; m.focused = mi.focused
      if (JSON.stringify(m.lastIpcObject) !== JSON.stringify(mi)) m.lastIpcObject = mi
      if (!mi.disabled) mons.push(m)
    }
    for (i = 0; i < state.workspaces.length; i++) {
      var wi = state.workspaces[i], w = keep(seen, "w" + wi.name, workspaceComponent)
      w.id = wi.id; w.name = wi.name; w.active = wi.visible; w.focused = wi.focused; w.urgent = wi.urgent
      w.hasFullscreen = wi.hasfullscreen; w.lastIpcObject = wi; w.monitor = seen["m" + wi.monitor] || null
      spaces.push(w)
    }
    if (_objects["hidden"] || state.clients.some(function(c) { return c.hidden })) {
      var h = keep(seen, "hidden", workspaceComponent); h.id = -98; h.name = "special:minimized"
    }
    var byWorkspace = {}
    for (i = 0; i < state.clients.length; i++) {
      var ci = state.clients[i], t = keep(seen, "c" + ci.address, toplevelComponent)
      t.address = ci.address.substring(2); t.title = ci.title; t.activated = ci.focused; t.urgent = ci.urgent
      t.lastIpcObject = ci; t.workspace = ci.hidden ? seen["hidden"] : seen["w" + ci.workspace.name] || null
      t.monitor = seen["m" + ci.output] || null
      tops.push(t)
      if (!ci.hidden) (byWorkspace[ci.workspace.name] = byWorkspace[ci.workspace.name] || []).push(t)
    }
    for (i = 0; i < spaces.length; i++) {
      var mine = byWorkspace[spaces[i].name] || []
      if (!same(spaces[i].toplevels.values, mine)) spaces[i].toplevels = { values: mine }
    }
    for (i = 0; i < mons.length; i++)
      mons[i].activeWorkspace = seen["w" + mons[i].lastIpcObject.activeWorkspace.name] || null

    var old = _objects; _objects = seen
    if (!same(monitors.values, mons)) monitors = { values: mons }
    workspaces = { values: spaces }
    toplevels = { values: tops }
    bindWayland()
    focusedMonitor = mons.find(function(x) { return x.focused }) || null
    focusedWorkspace = spaces.find(function(x) { return x.focused }) || null
    activeToplevel = tops.find(function(x) { return x.activated }) || null
    for (var key in old) if (!seen[key]) old[key].destroy(1000)
    for (i = 0; i < state.events.length; i++) rawEvent({ name: state.events[i][0], data: state.events[i][1] })
  }

  Process {
    id: bridge
    command: ["hyprctl", "bridge"]
    running: true
    stdout: SplitParser {
      onRead: function(line) {
        try { root.apply(JSON.parse(line)) } catch (e) { console.warn("sway bridge:", e) }
      }
    }
    onExited: restart.start()
  }
  Timer { id: restart; interval: 1000; onTriggered: bridge.running = true }
}

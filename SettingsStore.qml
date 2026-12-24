import QtQuick
import Quickshell
import Quickshell.Io

// Settings persisted in ~/.config/omarchy/webwall.json; the file is the single source of truth.
Item {
  id: root
  visible: false

  readonly property var bundled: ["bubbles-wallpaper", "webgl_points_waves", "webgl_lines_colors",
    "webgl_buffergeometry_drawrange", "webgl_geometry_terrain", "webgl_shader"]
  readonly property string userDir: Quickshell.env("HOME") + "/.config/omarchy/webwall"

  property bool enabled: true
  property string page: "bubbles-wallpaper"    // bundled name, or absolute path to an .html file
  property bool play: false                    // mouse and keyboard go to the page
  property bool sound: false
  property bool online: false                  // reset whenever the page changes
  readonly property string filePath: Quickshell.env("HOME") + "/.config/omarchy/webwall.json"

  readonly property string pageUrl: page.charAt(0) === "/"
    ? "file://" + page.split("/").map(encodeURIComponent).join("/")
    : Qt.resolvedUrl("web/examples/" + page + ".html").toString()

  function valid(p) { return bundled.indexOf(p) >= 0 || (p.charAt(0) === "/" && /\.html?$/i.test(p)) }

  function applyJson(text) {
    if (saveTimer.running) return
    var j
    try { j = JSON.parse(text) } catch (e) { return }
    if (typeof j !== "object" || j === null) return
    if (typeof j.enabled === "boolean") enabled = j.enabled
    if (typeof j.page === "string" && valid(j.page)) page = j.page
    if (typeof j.play === "boolean") play = j.play
    if (typeof j.sound === "boolean") sound = j.sound
    if (typeof j.online === "boolean") online = j.online
  }

  function snapshot() { return JSON.stringify({ enabled: enabled, page: page, play: play, sound: sound, online: online }, null, 2) + "\n" }
  function flip(key) { root[key] = !root[key]; save() }
  function save() { saveTimer.restart() }
  function toggle() { enabled = !enabled; save() }
  function setPage(p) {
    if (!valid(p)) return false
    if (p !== page) { online = false; play = false }
    page = p; enabled = true; save(); return true
  }
  function next() { setPage(bundled[(bundled.indexOf(page) + 1) % bundled.length]) }

  Timer { id: saveTimer; interval: 150; onTriggered: file.setText(root.snapshot()) }

  FileView {
    id: file
    path: root.filePath
    watchChanges: true
    printErrors: false
    atomicWrites: true
    onFileChanged: reload()
    onSaved: reload()
    onLoaded: root.applyJson(text())
    onLoadFailed: function(error) { if (error === FileViewError.FileNotFound) root.save() }
  }

  Component.onDestruction: saveTimer.stop()
}

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs.Commons

// Runs the renderer process while enabled and at least one monitor shows its desktop.
Item {
  id: root
  property var shell: null

  readonly property bool anyLit: {
    var s = Quickshell.screens
    for (var i = 0; i < s.length; i++) {
      var m = Hyprland.monitorFor(s[i])
      if (!m || !m.activeWorkspace || !m.activeWorkspace.hasFullscreen) return true
    }
    return false
  }
  // In play mode the process is kept alive, so a game is not lost behind a fullscreen window.
  readonly property bool wanted: store.enabled && (anyLit || store.play)
  readonly property string runKey: (store.online ? "online " : "offline ") + store.pageUrl
  readonly property string helper: Qt.resolvedUrl("helper/wallpaper.qml").toString().replace(/^file:\/\//, "")
  property int failures: 0

  // proc.running is only assigned imperatively, never bound.
  function sync() { failures = 0; apply.interval = 150; apply.restart() }
  onWantedChanged: sync()

  SettingsStore { id: store }
  onRunKeyChanged: sync()
  function reload() { proc.loaded = ""; sync() }

  Process {
    id: proc
    property bool stopping: false
    property string loaded: ""
    command: ["setpriv", "--pdeathsig", "TERM", "/usr/lib/qt6/bin/qml", root.helper, "--",
      store.filePath, store.online ? "online" : "offline", store.pageUrl]
    // Offline pages also get no name resolution, which covers WebSockets and the like.
    environment: ({
      QML_XHR_ALLOW_FILE_READ: "1",
      QTWEBENGINE_CHROMIUM_FLAGS: "--allow-file-access-from-files"
        + (store.online ? "" : " --host-resolver-rules=\"MAP * ~NOTFOUND\"")
    })
    onExited: {
      if (!stopping) root.failures++
      stopping = false
      if (root.wanted && root.failures < 3) { apply.interval = 1000; apply.restart() }
    }
  }

  Timer {
    id: apply
    interval: 150
    onTriggered: {
      if (proc.running) {
        if (!root.wanted || proc.loaded !== root.runKey) { proc.stopping = true; proc.running = false }
      } else if (root.wanted) {
        proc.loaded = root.runKey
        proc.running = true
      }
    }
  }

  ShellIpc {
    target: "webwall"

    function toggle(): void { store.toggle() }
    function next(): void { store.next() }
    function setPage(value: string): void { store.setPage(value) }
    function play(): void { store.flip("play") }
    function sound(): void { store.flip("sound") }
    function online(): void { store.flip("online") }
    function reload(): void { root.reload() }
    function status(): string { return store.snapshot() }
  }

  Component.onCompleted: sync()
  Component.onDestruction: { apply.stop(); proc.running = false }
}

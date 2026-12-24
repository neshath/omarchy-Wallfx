// Webwall renderer: one click-through web view per monitor on the layer-shell
// "background" layer, above Omarchy's own wallpaper and below every widget. Runs in its own process so a heavy page cannot take the
// Omarchy shell down. Last three arguments: settings file, "online"/"offline", page URL.
// Play mode and sound are re-read from the settings file, so they switch without a reload.
import QtQuick
import QtQuick.Window
import QtQml.Models
import QtWebEngine
import org.kde.layershell as LayerShell

QtObject {
  id: root
  readonly property var args: Qt.application.arguments.slice(-3)
  readonly property string settingsFile: args[0]
  readonly property bool online: args[1] === "online"
  readonly property string page: args[2]
  readonly property bool bundledPage: page.indexOf("/web/examples/") >= 0
  property bool play: false      // mouse and keyboard go to the page
  property bool sound: false

  function readSettings() {
    var x = new XMLHttpRequest()
    x.onreadystatechange = function() {
      if (x.readyState !== XMLHttpRequest.DONE) return
      try {
        var j = JSON.parse(x.responseText)
        root.play = j.play === true
        root.sound = j.sound === true
      } catch (e) {}
    }
    x.open("GET", "file://" + encodeURI(root.settingsFile))
    x.send()
  }
  property Timer poll: Timer { interval: 400; repeat: true; running: true; triggeredOnStart: true; onTriggered: root.readSettings() }

  // Persistent storage, so games keep their saves (localStorage, IndexedDB).
  property WebEngineProfile profile: WebEngineProfile {
    storageName: "webwall"
    offTheRecord: false
    onDownloadRequested: function(download) { if (root.play) download.accept(); else download.cancel() }
  }

  // Hide demo chrome (titles, control panels, FPS meters) that makes no sense on a wallpaper.
  readonly property string tidy: "(function(){var s=document.createElement('style');" +
    "s.textContent='#info,.lil-gui,div[style*=\"z-index: 10000\"]{display:none!important}';" +
    "document.head.appendChild(s)})()"

  property Instantiator views: Instantiator {
    model: Qt.application.screens
    delegate: Window {
      id: win
      required property var modelData
      screen: modelData
      width: modelData.width
      height: modelData.height
      visible: true
      color: "black"
      flags: root.play ? Qt.FramelessWindowHint
        : Qt.FramelessWindowHint | Qt.WindowTransparentForInput | Qt.WindowDoesNotAcceptFocus

      LayerShell.Window.scope: "webwall"
      LayerShell.Window.layer: LayerShell.Window.LayerBackground
      LayerShell.Window.anchors: LayerShell.Window.AnchorTop | LayerShell.Window.AnchorBottom
        | LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorRight
      LayerShell.Window.exclusionZone: -1
      LayerShell.Window.keyboardInteractivity: root.play
        ? LayerShell.Window.KeyboardInteractivityOnDemand : LayerShell.Window.KeyboardInteractivityNone

      WebEngineView {
        id: view
        anchors.fill: parent
        profile: root.profile
        focus: root.play
        url: root.page
        backgroundColor: "black"
        audioMuted: !root.sound || win.modelData !== Qt.application.screens[0]
        settings.localContentCanAccessRemoteUrls: root.online
        settings.playbackRequiresUserGesture: false
        onLoadingChanged: function(info) {
          if (info.status === WebEngineView.LoadSucceededStatus && root.bundledPage) runJavaScript(root.tidy)
          console.log("webwall load status", info.status, info.errorString)
        }
        onJavaScriptConsoleMessage: function(level, message) { if (level >= 2) console.warn("page:", message) }
      }
    }
  }
}

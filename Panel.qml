import QtQuick
import Quickshell
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import Qt.labs.folderlistmodel

Panel {
  id: root
  moduleName: "io.github.neshath.webwall"
  manageIpc: false

  property var anchorItem: null
  property var hostWidget: null
  readonly property var barIdentity: hostWidget || root

  function open() { root.controller.show() }
  function openFromHotkey() { root.controller.show() }
  function close() { root.controller.hide() }
  function toggle() { root.opened ? root.close() : root.open() }

  SettingsStore { id: store }
  FolderListModel { id: mine; folder: "file://" + store.userDir; nameFilters: ["*.html", "*.htm"]; showDirs: false }

  readonly property var names: ({ "bubbles-wallpaper": "Bubbles", "webgl_points_waves": "Particle waves",
    "webgl_lines_colors": "Colour curves", "webgl_buffergeometry_drawrange": "Linked points",
    "webgl_geometry_terrain": "Foggy terrain", "webgl_shader": "Shader swirl" })

  readonly property color fg: Commons.Color.popups.text
  readonly property color accent: Commons.Color.accent

  component Choice: Rectangle {
    id: choice
    property string label: ""
    property bool selected: false
    signal picked()
    height: Style.space(30)
    radius: Style.cornerRadius > 0 ? Style.space(6) : 0
    color: selected ? Qt.alpha(root.accent, 0.28) : Qt.alpha(root.fg, area.containsMouse ? 0.12 : 0.06)
    border.width: 1
    border.color: selected ? root.accent : "transparent"
    Text {
      anchors.centerIn: parent
      text: choice.label
      color: root.fg
      font.family: Style.font.family
      font.pixelSize: Style.font.body
    }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: choice.picked() }
  }

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    centerOnBar: false
    focusTarget: panel.loadedContent
    contentWidth: panel.fittedContentWidth(Style.space(300))
    contentHeight: panel.fittedContentHeight(panel.loadedContentHeight)

    content: PanelKeyCatcher {
      id: body
      implicitHeight: column.implicitHeight
      onCloseRequested: root.close()

      Column {
        id: column
        width: parent.width
        spacing: Style.space(10)

        Text {
          text: "Webwall"
          color: root.fg
          font.family: Style.font.family
          font.pixelSize: Style.font.title
          font.bold: true
        }
        Choice { width: parent.width; label: store.enabled ? "Wallpaper on" : "Wallpaper off"; selected: store.enabled; onPicked: store.toggle() }
        Choice {
          width: parent.width
          label: store.play ? "Play mode on: click the desktop" : "Play mode (mouse and keyboard)"
          selected: store.play
          onPicked: { store.flip("play"); if (store.play) root.close() }
        }
        Row {
          width: parent.width
          spacing: Style.space(6)
          Choice { width: (column.width - Style.space(12)) / 3; label: "Sound"; selected: store.sound; onPicked: store.flip("sound") }
          Choice { width: (column.width - Style.space(12)) / 3; label: "Internet"; selected: store.online; onPicked: store.flip("online") }
          Choice { width: (column.width - Style.space(12)) / 3; label: "Restart"; onPicked: Quickshell.execDetached(["omarchy-shell", "webwall", "reload"]) }
        }
        Grid {
          width: parent.width
          columns: 2
          spacing: Style.space(6)
          Repeater {
            model: store.bundled
            Choice {
              required property string modelData
              width: (column.width - Style.space(6)) / 2
              label: root.names[modelData]
              selected: store.page === modelData
              onPicked: store.setPage(modelData)
            }
          }
        }
        Repeater {
          model: mine
          Choice {
            required property string fileName
            required property string filePath
            width: column.width
            label: fileName
            selected: store.page === filePath
            onPicked: store.setPage(filePath)
          }
        }
        Text {
          width: parent.width
          wrapMode: Text.WordWrap
          text: "Add your own .html files to ~/.config/omarchy/webwall/. Internet lets a page send data out; use it only for pages you trust."
          color: Qt.alpha(root.fg, 0.55)
          font.family: Style.font.family
          font.pixelSize: Style.font.body
        }
        Choice { width: parent.width; label: "Open my wallpaper folder"; onPicked: { Quickshell.execDetached(["sh", "-c", "mkdir -p \"$1\" && xdg-open \"$1\"", "sh", store.userDir]); root.close() } }
      }
    }
  }
}

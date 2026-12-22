import QtQuick
import QtQuick.Controls.impl as ControlsImpl
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "pstr.menu"

  readonly property var focused: ToplevelManager.activeToplevel
  readonly property string appId: focused ? (focused.appId || "") : ""
  readonly property string appName: {
    if (!appId) return ""
    var entry = DesktopEntries.heuristicLookup(appId)
    if (entry && entry.name) return entry.name
    var name = appId.replace(/\.desktop$/, "").split(".").pop().replace(/[-_]+/g, " ")
    return name.charAt(0).toUpperCase() + name.slice(1)
  }

  // The icon slot has more built-in padding than the first workspace slot.
  readonly property int workspaceMargin: Style.space(10)
  implicitWidth: button.implicitWidth + (label.visible ? label.width + label.anchors.leftMargin + workspaceMargin : 0)
  implicitHeight: button.implicitHeight

  BarIconButton {
    id: button
    anchors.left: parent.left
    anchors.verticalCenter: parent.verticalCenter
    width: implicitWidth
    height: parent.height
    bar: root.bar
    // Icons8 Material Rounded Arch Linux, transparent version.
    iconComponent: Component {
      ControlsImpl.IconImage {
        source: Qt.resolvedUrl("../arch-linux.png")
        sourceSize: Qt.size(96, 96)
        fillMode: Image.PreserveAspectFit
        color: button.foreground
        mipmap: true
      }
    }
    onPressed: function(button) {
      if (!root.bar) return
      if (button === Qt.RightButton) root.bar.run("xdg-terminal-exec")
      else if (!root.bar.shell || typeof root.bar.shell.toggle !== "function" || !root.bar.shell.toggle("omarchy.menu", JSON.stringify({ menu: "root" })))
        root.bar.run("omarchy-shell shell toggle omarchy.menu '{\"menu\":\"root\"}'")
    }
  }

  Text {
    id: label
    anchors.left: button.right
    anchors.leftMargin: Style.space(4)
    anchors.verticalCenter: parent.verticalCenter
    visible: !root.vertical && text.length > 0
    text: root.appName
    textFormat: Text.PlainText
    font.family: "sans-serif"
    font.pixelSize: Style.font.body
    font.bold: true
    color: button.foreground
    width: Math.min(implicitWidth, Style.space(200))
    elide: Text.ElideRight
  }
}

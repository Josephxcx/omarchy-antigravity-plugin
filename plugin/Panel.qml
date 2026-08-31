import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

Panel {
  id: root
  moduleName: "joseph.pi-usage"
  ipcTarget: "joseph.pi-usage"
  manageIpc: false

  property var anchorItem: null
  property var hostWidget: null
  readonly property var barIdentity: hostWidget || root

  property string provider: "Google AI Pro (g1-pro-tier)"
  property string formattedText: ""
  property string updatedAt: ""
  property var groups: []
  property bool refreshing: false

  readonly property color foreground: bar ? bar.foreground : Color.foreground
  readonly property color dim: Qt.darker(foreground, 1.55)
  readonly property string fontFamily: bar ? bar.fontFamily : Style.font.family
  readonly property color urgent: bar ? bar.urgent : Color.urgent
  readonly property color track: Style.selectedFillFor(foreground, Color.accent)

  function close() {
    root.controller.hide()
  }

  function toggle() {
    if (root.opened) root.close()
    else root.open()
  }

  function refresh() {
    if (hostWidget && typeof hostWidget.refresh === "function") {
      hostWidget.refresh(true)
    }
  }

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    centerOnBar: false
    focusTarget: keyCatcher
    contentWidth: panel.fittedContentWidth(Style.space(480))
    contentHeight: panel.fittedContentHeight(contentColumn.implicitHeight + Style.space(24))

    PanelKeyCatcher {
      id: keyCatcher
      anchors.fill: parent
      onCloseRequested: root.close()
      onTextKey: function(t) {
        if (t === "r" || t === "R") root.refresh()
      }

      Column {
        id: contentColumn
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Style.space(16)
        spacing: Style.space(14)

        // Header Row
        RowLayout {
          width: parent.width
          spacing: Style.space(10)

          Text {
            text: "π"
            color: Color.accent
            font.family: root.fontFamily
            font.bold: true
            font.pixelSize: Style.font.title
          }

          ColumnLayout {
            Layout.fillWidth: true
            spacing: Style.space(2)

            Text {
              text: root.provider
              color: root.foreground
              font.family: root.fontFamily
              font.bold: true
              font.pixelSize: Style.font.body
              elide: Text.ElideRight
              Layout.fillWidth: true
            }

            Text {
              text: root.updatedAt ? ("Updated " + Qt.formatDateTime(new Date(root.updatedAt), "HH:mm:ss")) : "Live quota tracking"
              color: root.dim
              font.family: root.fontFamily
              font.pixelSize: Style.font.caption
            }
          }

          Rectangle {
            id: refreshBtn
            width: Style.space(28)
            height: Style.space(28)
            radius: Style.space(4)
            color: refreshMouse.containsMouse ? Style.hoverFillFor(root.foreground, Color.accent) : "transparent"
            border.color: refreshMouse.containsMouse ? Color.accent : Qt.rgba(root.foreground.r, root.foreground.g, root.foreground.b, 0.2)
            border.width: 1

            Text {
              anchors.centerIn: parent
              text: root.refreshing ? "…" : "↻"
              color: refreshMouse.containsMouse ? Color.accent : root.foreground
              font.family: root.fontFamily
              font.pixelSize: Style.font.body
            }

            MouseArea {
              id: refreshMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: root.refresh()
            }
          }
        }

        PanelSeparator {
          Layout.fillWidth: true
        }

        // Formatted Text View Container
        Repeater {
          model: root.groups

          Column {
            width: parent.width
            spacing: Style.space(12)

            PanelSectionHeader {
              width: parent.width
              text: modelData.name ? modelData.name.toUpperCase() : "MODELS"
              foreground: root.foreground
              fontFamily: root.fontFamily
            }

            // Weekly Limit
            Column {
              visible: !!modelData.weekly
              width: parent.width
              spacing: Style.space(6)

              readonly property real remainingFrac: modelData.weekly ? Number(modelData.weekly.remainingFraction) : -1
              readonly property bool alarming: remainingFrac >= 0 && remainingFrac <= 0.1

              Item {
                width: parent.width
                implicitHeight: Math.max(weekLabel.implicitHeight, weekValue.implicitHeight)

                Text {
                  id: weekLabel
                  textFormat: Text.PlainText
                  text: "Weekly Limit Remaining"
                  color: root.foreground
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.body
                  elide: Text.ElideRight
                  anchors.left: parent.left
                  anchors.right: weekValue.left
                  anchors.rightMargin: Style.spacing.sm
                  anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                  id: weekValue
                  textFormat: Text.PlainText
                  text: modelData.weekly ? (modelData.weekly.percentage + "% left") : "—"
                  color: parent.parent.alarming ? root.urgent : root.foreground
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.caption
                  anchors.right: parent.right
                  anchors.verticalCenter: parent.verticalCenter
                }
              }

              Item {
                width: parent.width
                implicitHeight: Math.max(Style.space(4), Math.round(Style.spacing.controlHeight * 0.14))

                Rectangle {
                  anchors.fill: parent
                  radius: height / 2
                  color: root.track
                }

                Rectangle {
                  height: parent.height
                  radius: height / 2
                  width: parent.parent.remainingFrac >= 0 ? parent.width * Math.max(0, Math.min(1, parent.parent.remainingFrac)) : 0
                  color: parent.parent.alarming ? root.urgent : Color.accent
                }
              }

              Text {
                textFormat: Text.PlainText
                width: parent.width
                text: {
                  if (!modelData.weekly || !modelData.weekly.resetsIn) return ""
                  var t = modelData.weekly.resetTime ? Qt.formatDateTime(new Date(modelData.weekly.resetTime), "h:mm AP") : ""
                  return "Resets in " + modelData.weekly.resetsIn + (t ? " · " + t : "")
                }
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
              }
            }

            // Five Hour Limit
            Column {
              visible: !!modelData.fiveHour
              width: parent.width
              spacing: Style.space(6)

              readonly property real remainingFrac: modelData.fiveHour ? Number(modelData.fiveHour.remainingFraction) : -1
              readonly property bool alarming: remainingFrac >= 0 && remainingFrac <= 0.1

              Item {
                width: parent.width
                implicitHeight: Math.max(fiveLabel.implicitHeight, fiveValue.implicitHeight)

                Text {
                  id: fiveLabel
                  textFormat: Text.PlainText
                  text: "Five Hour Limit Remaining"
                  color: root.foreground
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.body
                  elide: Text.ElideRight
                  anchors.left: parent.left
                  anchors.right: fiveValue.left
                  anchors.rightMargin: Style.spacing.sm
                  anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                  id: fiveValue
                  textFormat: Text.PlainText
                  text: modelData.fiveHour ? (modelData.fiveHour.percentage + "% left") : "—"
                  color: parent.parent.alarming ? root.urgent : root.foreground
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.caption
                  anchors.right: parent.right
                  anchors.verticalCenter: parent.verticalCenter
                }
              }

              Item {
                width: parent.width
                implicitHeight: Math.max(Style.space(4), Math.round(Style.spacing.controlHeight * 0.14))

                Rectangle {
                  anchors.fill: parent
                  radius: height / 2
                  color: root.track
                }

                Rectangle {
                  height: parent.height
                  radius: height / 2
                  width: parent.parent.remainingFrac >= 0 ? parent.width * Math.max(0, Math.min(1, parent.parent.remainingFrac)) : 0
                  color: parent.parent.alarming ? root.urgent : Color.accent
                }
              }

              Text {
                textFormat: Text.PlainText
                width: parent.width
                text: {
                  if (!modelData.fiveHour || !modelData.fiveHour.resetsIn) return ""
                  var t = modelData.fiveHour.resetTime ? Qt.formatDateTime(new Date(modelData.fiveHour.resetTime), "h:mm AP") : ""
                  return "Resets in " + modelData.fiveHour.resetsIn + (t ? " · " + t : "")
                }
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
              }
            }
          }
        }
      }
    }
  }
}

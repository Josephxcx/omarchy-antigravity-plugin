import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "joseph.pi-usage"

  property string provider: "Google AI Pro (g1-pro-tier)"
  property string formattedText: ""
  property string updatedAt: ""
  property string barSummary: "π ..."
  property var groups: []
  property bool refreshing: false

  readonly property string homeDir: Quickshell.env("HOME") || ""
  readonly property string fetcherBin: homeDir + "/.local/bin/omarchy-pi-usage-fetch"
  readonly property string usageStatePath: homeDir + "/.local/state/omarchy/pi-usage/usage.json"

  readonly property real openPanelIndicatorWidth: button.labelWidth
  readonly property real openPanelIndicatorHeight: Math.max(Style.space(10), Math.round(Style.bar.iconSlot * 0.55))

  readonly property bool opened: panelLoader.item ? panelLoader.item.opened === true : false
  readonly property bool popoutSwitchClosing: panelLoader.item ? panelLoader.item.popoutSwitchClosing === true : false

  function open() {
    if (panelLoader.item && panelLoader.item.open) panelLoader.item.open()
  }

  function close() {
    if (panelLoader.item && panelLoader.item.close) panelLoader.item.close()
  }

  function togglePanel() {
    if (panelLoader.item && panelLoader.item.toggle) panelLoader.item.toggle()
  }

  function closeForPopoutSwitch() {
    if (panelLoader.item && panelLoader.item.closeForPopoutSwitch)
      panelLoader.item.closeForPopoutSwitch()
  }

  function injectPanel() {
    var target = panelLoader.item
    if (!target) return
    if ("bar" in target) target.bar = root.bar
    if ("settings" in target) target.settings = root.settings
    if ("anchorItem" in target) target.anchorItem = button
    if ("hostWidget" in target) target.hostWidget = root
    if ("provider" in target) target.provider = root.provider
    if ("formattedText" in target) target.formattedText = root.formattedText
    if ("updatedAt" in target) target.updatedAt = root.updatedAt
    if ("groups" in target) target.groups = root.groups
    if ("refreshing" in target) target.refreshing = root.refreshing
  }

  function refresh(force) {
    if (fetchProc.running) return
    root.refreshing = true
    if (force) {
      fetchProc.command = [root.fetcherBin, "--refresh", "--json"]
    } else {
      fetchProc.command = [root.fetcherBin, "--json"]
    }
    fetchProc.running = true
  }

  function parseJson(raw) {
    if (!raw || raw.trim() === "") return
    try {
      var data = JSON.parse(raw)
      if (data.provider) root.provider = data.provider
      if (data.formattedText) root.formattedText = data.formattedText
      if (data.updatedAt) root.updatedAt = data.updatedAt
      if (data.barSummary) root.barSummary = data.barSummary
      if (data.groups) root.groups = data.groups
      root.injectPanel()
    } catch (e) {
      console.warn("Failed to parse Pi usage state:", e)
    }
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight
  visible: true

  onBarChanged: injectPanel()
  onSettingsChanged: injectPanel()

  FileView {
    id: usageWatcher
    path: root.usageStatePath
    watchChanges: true
    printErrors: false
    onLoaded: root.parseJson(text())
    onFileChanged: root.parseJson(text())
  }

  Process {
    id: fetchProc
    running: false
    command: [root.fetcherBin, "--json"]

    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        root.refreshing = false
        root.parseJson(text)
      }
    }

    onExited: function(code) {
      root.refreshing = false
    }
  }

  Timer {
    id: pollTimer
    interval: 60000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.refresh(false)
  }

  Loader {
    id: panelLoader
    active: true
    source: Qt.resolvedUrl("Panel.qml")
    visible: false
    onLoaded: {
      root.injectPanel()
      Qt.callLater(root.injectPanel)
    }
  }

  IpcHandler {
    target: "joseph.pi-usage"

    function open(): void { root.open() }
    function close(): void { root.close() }
    function show(): void { root.open() }
    function hide(): void { root.close() }
    function toggle(): void { root.togglePanel() }
    function refresh(): void { root.refresh(true) }
  }

  WidgetButton {
    id: button
    bar: root.bar
    text: root.vertical ? "" : root.barSummary
    labelVisible: !root.vertical
    hasVisualContent: true
    horizontalMargin: 8.5
    verticalPadding: 6
    tooltipText: root.provider + "\nClick to view Pi model usage quotas"

    onPressed: function(b) {
      if (b === Qt.RightButton) root.refresh(true)
      else root.togglePanel()
    }
  }
}

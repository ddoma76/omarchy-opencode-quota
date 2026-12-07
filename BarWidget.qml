import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

// Local estimate only: OpenCode publishes no free-tier remaining-messages counter.
// The bundled script counts successful free `opencode` assistant steps in this
// machine's local OpenCode DB since the last known reset boundary.
BarWidget {
  id: root
  moduleName: "ddoma.opencode-quota"

  property string label: "OC …"
  property string tip: "OpenCode free models (local estimate)"
  property bool warn: false

  readonly property string scriptPath: Qt.resolvedUrl("oc-free").toString().replace(/^file:\/\//, "")

  function shellQuote(value) {
    return "'" + String(value).replace(/'/g, "'\"'\"'") + "'"
  }

  function refresh() {
    if (!proc.running) proc.running = true
  }

  visible: label !== ""
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Process {
    id: proc
    command: ["python3", root.scriptPath, "--bar"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var raw = String(text || "").trim()
        if (raw === "") return
        try {
          var data = JSON.parse(raw)
          root.label = data.text || "OC ?"
          root.tip = data.tooltip || "OpenCode free models"
          root.warn = data.class === "active"
        } catch (e) {
          root.label = "OC ?"
          root.tip = raw
          root.warn = false
        }
      }
    }
  }

  Timer {
    interval: 30000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.refresh()
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.label
    tooltipText: root.tip
    active: root.warn
    fontSize: Style.font.heading
    horizontalMargin: 9
    onPressed: function(b) {
      if (!root.bar) return
      if (b === Qt.MiddleButton) {
        root.refresh()
      } else {
        // Show the full local summary in a floating terminal.
        root.bar.run("omarchy-launch-floating-terminal-with-presentation " + root.shellQuote(root.scriptPath) + " --hold")
      }
    }
  }
}

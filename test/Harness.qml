import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "../package/contents/ui"

// Renders the panel tiles (all styles, two panel heights) and the popup body outside plasmashell.
// Run: qml6 test/Harness.qml -- <out.png>
Window {
    id: win
    width: 560; height: 720; visible: true

    // Kirigami.Theme on a Window does not follow the Plasma colors, so paint the background from an Item.
    Rectangle { anchors.fill: parent; color: Kirigami.Theme.backgroundColor }

    Stats { id: stats }

    ColumnLayout {
        id: col
        anchors.fill: parent; anchors.margins: 12; spacing: 10
        Repeater {
            model: [["graph", 44], ["bars", 44], ["text", 44], ["graph", 28], ["bars", 28]]
            delegate: Rectangle {
                required property var modelData
                Layout.preferredHeight: modelData[1]; Layout.fillWidth: true
                color: Qt.darker(Kirigami.Theme.backgroundColor, 1.15)
                Row {
                    anchors.fill: parent; anchors.margins: 2; spacing: Kirigami.Units.smallSpacing
                    Repeater {
                        model: stats.tiles
                        delegate: StatTile {
                            required property var modelData
                            width: implicitWidth; height: parent.height
                            label: modelData.label; accent: modelData.accent; widestValue: modelData.widest
                            valueText: stats.tileText(modelData.key, modelData.source)
                            fraction: modelData.source.fraction; history: modelData.source.history
                            scaleMax: modelData.source.currentScale; capacity: stats.capacity
                            hot: modelData.source.scaleMax > 0 && modelData.source.fraction >= 0.9
                            style: parent.parent.modelData[0]
                        }
                    }
                }
            }
        }
        DetailRow { Layout.fillWidth: true; label: "CPU"; accent: Kirigami.Theme.highlightColor; valueText: stats.percent(stats.cpu); detailText: stats.shown(stats.cpuFreq) + " · " + stats.shown(stats.cpuTemp); history: stats.cpu.history; scaleMax: 100 }
        DetailRow { Layout.fillWidth: true; label: "RAM"; accent: Kirigami.Theme.visitedLinkColor; valueText: stats.percent(stats.ram); detailText: stats.shown(stats.ramUsed) + " / " + stats.shown(stats.ramTotal); history: stats.ram.history; scaleMax: 100 }
        DetailRow { Layout.fillWidth: true; label: "GPU"; accent: Kirigami.Theme.neutralTextColor; valueText: stats.percent(stats.gpu); detailText: stats.shown(stats.gpuTemp) + " · " + stats.shown(stats.gpuPower) + " · VRAM " + stats.shown(stats.gpuVram); history: stats.gpu.history; scaleMax: 100 }
        DetailRow { Layout.fillWidth: true; label: "NET"; accent: Kirigami.Theme.positiveTextColor; valueText: "↓" + stats.shortRate(stats.netDown.value) + " ↑" + stats.shortRate(stats.netUp.value); detailText: "Disk R " + stats.shown(stats.diskRead) + " · W " + stats.shown(stats.diskWrite); history: stats.netDown.history; secondaryHistory: stats.netUp.history; scaleMax: stats.netScale }
        StorageRow { Layout.fillWidth: true; source: stats }
        Item { Layout.fillHeight: true }
    }

    // With a .png path after "--", save a screenshot after 12 s and quit. Without one, stay open as a live preview.
    readonly property string outPath: {
        const last = Qt.application.arguments[Qt.application.arguments.length - 1]
        return last.endsWith(".png") ? last : ""
    }

    Timer {
        interval: 12000; running: win.outPath !== ""
        onTriggered: {
            console.log("cpu", stats.cpu.value, stats.cpu.unit, "gpu", stats.gpu.value, "net", stats.netDown.value, "disk", stats.storage.value, "free", stats.storageFree.formattedValue, "hist", stats.storage.history.length)
            win.contentItem.grabToImage(r => { r.saveToFile(win.outPath); Qt.quit() })
        }
    }
}

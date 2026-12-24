import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    readonly property string style: Plasmoid.configuration.style
    readonly property var styleOrder: ["graph", "bars", "text"]

    function cycleStyle() {
        Plasmoid.configuration.style = styleOrder[(styleOrder.indexOf(style) + 1) % styleOrder.length]
    }

    Stats {
        id: stats
        showCpu: Plasmoid.configuration.showCpu
        showRam: Plasmoid.configuration.showRam
        showGpu: Plasmoid.configuration.showGpu
        showNet: Plasmoid.configuration.showNet
        showStorage: Plasmoid.configuration.showStorage
    }

    toolTipMainText: i18n("System")
    toolTipSubText: i18n("CPU %1 · RAM %2 · GPU %3 · Disk %4\nMiddle-click to change style",
                         stats.percent(stats.cpu), stats.percent(stats.ram), stats.percent(stats.gpu), stats.percent(stats.storage))

    compactRepresentation: MouseArea {
        id: compact

        readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

        Layout.minimumWidth: vertical ? 0 : grid.implicitWidth
        Layout.preferredWidth: Layout.minimumWidth
        Layout.minimumHeight: vertical ? grid.implicitHeight : 0
        Layout.preferredHeight: Layout.minimumHeight

        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        hoverEnabled: true
        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton)
                root.cycleStyle()
            else
                root.expanded = !root.expanded
        }

        GridLayout {
            id: grid
            anchors.fill: parent
            columns: compact.vertical ? 1 : stats.tiles.length
            rowSpacing: Kirigami.Units.smallSpacing
            columnSpacing: Kirigami.Units.smallSpacing

            Repeater {
                model: stats.tiles
                delegate: StatTile {
                    required property var modelData
                    Layout.fillHeight: !compact.vertical
                    Layout.fillWidth: compact.vertical
                    label: modelData.label
                    accent: modelData.accent
                    widestValue: modelData.widest
                    valueText: stats.tileText(modelData.key, modelData.source)
                    fraction: modelData.source.fraction
                    history: modelData.source.history
                    scaleMax: modelData.source.currentScale
                    capacity: stats.capacity
                    hot: modelData.source.scaleMax > 0 && modelData.source.fraction >= 0.9
                    style: root.style
                }
            }
        }
    }

    fullRepresentation: PlasmaExtras.Representation {
        Layout.preferredWidth: Kirigami.Units.gridUnit * 22
        Layout.minimumWidth: Kirigami.Units.gridUnit * 18
        Layout.preferredHeight: details.implicitHeight + Kirigami.Units.largeSpacing * 2

        ColumnLayout {
            id: details
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.largeSpacing

            DetailRow {
                Layout.fillWidth: true
                label: "CPU"
                accent: Kirigami.Theme.highlightColor
                valueText: stats.percent(stats.cpu)
                detailText: stats.shown(stats.cpuFreq) + " · " + stats.shown(stats.cpuTemp)
                history: stats.cpu.history
                scaleMax: 100
                capacity: stats.capacity
            }
            DetailRow {
                Layout.fillWidth: true
                label: "RAM"
                accent: Kirigami.Theme.visitedLinkColor
                valueText: stats.percent(stats.ram)
                detailText: stats.shown(stats.ramUsed) + " / " + stats.shown(stats.ramTotal)
                history: stats.ram.history
                scaleMax: 100
                capacity: stats.capacity
            }
            DetailRow {
                Layout.fillWidth: true
                label: "GPU"
                accent: Kirigami.Theme.neutralTextColor
                valueText: stats.percent(stats.gpu)
                detailText: stats.shown(stats.gpuTemp) + " · " + stats.shown(stats.gpuPower) + " · VRAM " + stats.shown(stats.gpuVram)
                history: stats.gpu.history
                scaleMax: 100
                capacity: stats.capacity
            }
            DetailRow {
                Layout.fillWidth: true
                label: "NET"
                accent: Kirigami.Theme.positiveTextColor
                valueText: "↓" + stats.shortRate(stats.netDown.value) + " ↑" + stats.shortRate(stats.netUp.value)
                detailText: i18n("Disk R %1 · W %2", stats.shown(stats.diskRead), stats.shown(stats.diskWrite))
                history: stats.netDown.history
                secondaryHistory: stats.netUp.history
                scaleMax: stats.netScale
                capacity: stats.capacity
            }
            StorageRow {
                Layout.fillWidth: true
                source: stats
            }
        }
    }
}

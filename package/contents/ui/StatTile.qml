import QtQuick
import org.kde.kirigami as Kirigami

// One panel cell. Every style keeps one line of text so the tile fits thin panels.
Item {
    id: tile

    property string label
    property string valueText
    // Widest value this tile can show; fixes the tile width so the panel does not jitter.
    property string widestValue: "100%"
    property real fraction
    property var history: []
    property real scaleMax: 1
    property int capacity: 40
    property color accent: Kirigami.Theme.highlightColor
    property bool hot: false
    property string style: "graph"

    readonly property real pad: Kirigami.Units.smallSpacing

    implicitWidth: labelMetrics.advanceWidth + valueMetrics.advanceWidth + pad * 3
    implicitHeight: Math.round(Kirigami.Theme.defaultFont.pixelSize * 1.9)

    TextMetrics { id: labelMetrics; font: labelText.font; text: tile.label }
    TextMetrics { id: valueMetrics; font: valueText.font; text: tile.widestValue }

    Rectangle {
        anchors.fill: parent
        visible: tile.style === "graph"
        radius: Kirigami.Units.cornerRadius
        color: Qt.rgba(tile.accent.r, tile.accent.g, tile.accent.b, 0.08)
        clip: true

        Sparkline {
            anchors.fill: parent
            values: tile.history
            scaleMax: tile.scaleMax
            capacity: tile.capacity
            color: tile.accent
            fillOpacity: 0.28
        }
    }

    Rectangle {
        visible: tile.style === "bars"
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: tile.pad }
        height: Math.max(3, Math.round(parent.height * 0.12))
        radius: height / 2
        color: Qt.rgba(tile.accent.r, tile.accent.g, tile.accent.b, 0.2)

        Rectangle {
            width: parent.width * tile.fraction
            height: parent.height
            radius: parent.radius
            color: tile.hot ? Kirigami.Theme.negativeTextColor : tile.accent
            Behavior on width { NumberAnimation { duration: Kirigami.Units.shortDuration } }
        }
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: tile.style === "bars" ? -tile.pad : 0
        x: tile.pad
        spacing: tile.pad

        Text {
            id: labelText
            text: tile.label
            color: tile.accent
            font.pixelSize: Math.round(Kirigami.Theme.defaultFont.pixelSize * 0.8)
            font.weight: Font.Bold
            anchors.baseline: valueText.baseline
        }
        Text {
            id: valueText
            width: valueMetrics.advanceWidth
            horizontalAlignment: Text.AlignRight
            text: tile.valueText
            color: tile.hot ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
            font.family: "monospace"
            font.pixelSize: Kirigami.Theme.defaultFont.pixelSize
            font.weight: Font.DemiBold
        }
    }
}

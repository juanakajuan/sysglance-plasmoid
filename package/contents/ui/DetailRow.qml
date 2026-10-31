import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// One section of the popup: title, big value, detail line, larger graph.
ColumnLayout {
    id: row

    property string label
    property string valueText
    property string detailText
    property color accent
    property var history: []
    property var secondaryHistory: []
    property color secondaryColor: Kirigami.Theme.linkColor
    property real scaleMax: 1
    property int capacity: 40

    spacing: Kirigami.Units.smallSpacing

    RowLayout {
        Layout.fillWidth: true
        Text {
            text: row.label
            color: row.accent
            font.weight: Font.Bold
        }
        Text {
            Layout.fillWidth: true
            text: row.detailText
            color: Kirigami.Theme.disabledTextColor
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
        }
        Text {
            text: row.valueText
            color: Kirigami.Theme.textColor
            font.family: "monospace"
            font.weight: Font.DemiBold
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: Kirigami.Units.gridUnit * 2.5
        radius: Kirigami.Units.cornerRadius
        color: Qt.rgba(row.accent.r, row.accent.g, row.accent.b, 0.08)
        clip: true

        Sparkline {
            anchors.fill: parent
            values: row.history
            scaleMax: row.scaleMax
            capacity: row.capacity
            color: row.accent
        }
        Sparkline {
            anchors.fill: parent
            visible: row.secondaryHistory.length > 0
            values: row.secondaryHistory
            scaleMax: row.scaleMax
            capacity: row.capacity
            color: row.secondaryColor
            fillOpacity: 0.15
        }
    }
}

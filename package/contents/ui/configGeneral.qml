import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property string cfg_style
    property alias cfg_showCpu: cpuBox.checked
    property alias cfg_showRam: ramBox.checked
    property alias cfg_showGpu: gpuBox.checked
    property alias cfg_showNet: netBox.checked
    property alias cfg_showStorage: storageBox.checked

    readonly property var styles: [
        { value: "graph", text: i18n("Graph behind value") },
        { value: "bars", text: i18n("Bar under value") },
        { value: "text", text: i18n("Text only") }
    ]

    Kirigami.FormLayout {
        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("Panel style:")
            model: styles
            textRole: "text"
            valueRole: "value"
            currentIndex: Math.max(0, styles.findIndex(s => s.value === cfg_style))
            onActivated: cfg_style = currentValue
        }
        QQC2.CheckBox { id: cpuBox; Kirigami.FormData.label: i18n("Show:"); text: i18n("CPU") }
        QQC2.CheckBox { id: ramBox; text: i18n("Memory") }
        QQC2.CheckBox { id: gpuBox; text: i18n("GPU") }
        QQC2.CheckBox { id: netBox; text: i18n("Network") }
        QQC2.CheckBox { id: storageBox; text: i18n("Storage") }
    }
}

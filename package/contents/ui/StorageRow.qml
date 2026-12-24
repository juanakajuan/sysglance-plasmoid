import QtQuick
import org.kde.kirigami as Kirigami

DetailRow {
    required property Stats source

    label: "DISK"
    accent: Kirigami.Theme.linkColor
    valueText: source.percent(source.storage)
    detailText: qsTr("%1 / %2 · %3 free").arg(source.shown(source.storageUsed))
                                         .arg(source.shown(source.storageTotal))
                                         .arg(source.shown(source.storageFree))
    history: source.storage.history
    scaleMax: 100
    capacity: source.capacity
}

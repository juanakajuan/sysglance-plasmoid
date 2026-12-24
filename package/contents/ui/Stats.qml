import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors

// All sensor state lives here so the panel and the popup share one history.
Item {
    id: stats

    property bool showCpu: true
    property bool showRam: true
    property bool showGpu: true
    property bool showNet: true
    property bool showStorage: true
    readonly property int capacity: 40

    StatSource { id: cpu; sensorId: "cpu/all/usage"; scaleMax: 100 }
    StatSource { id: ram; sensorId: "memory/physical/usedPercent"; scaleMax: 100 }
    StatSource { id: gpu; sensorId: "gpu/all/usage"; scaleMax: 100 }
    StatSource { id: netDown; sensorId: "network/all/download"; autoScaleFloor: 64 * 1024 }
    StatSource { id: netUp; sensorId: "network/all/upload"; autoScaleFloor: 64 * 1024 }

    readonly property StatSource storage: StatSource { sensorId: "disk/all/usedPercent"; scaleMax: 100 }

    property alias cpu: cpu
    property alias ram: ram
    property alias gpu: gpu
    property alias netDown: netDown
    property alias netUp: netUp

    readonly property Sensors.Sensor cpuTemp: Sensors.Sensor { sensorId: "cpu/all/averageTemperature" }
    readonly property Sensors.Sensor cpuFreq: Sensors.Sensor { sensorId: "cpu/all/averageFrequency" }
    readonly property Sensors.Sensor ramUsed: Sensors.Sensor { sensorId: "memory/physical/used" }
    readonly property Sensors.Sensor ramTotal: Sensors.Sensor { sensorId: "memory/physical/total" }
    readonly property Sensors.Sensor gpuTemp: Sensors.Sensor { sensorId: "gpu/gpu0/temperature" }
    readonly property Sensors.Sensor gpuVram: Sensors.Sensor { sensorId: "gpu/all/usedVram" }
    readonly property Sensors.Sensor gpuPower: Sensors.Sensor { sensorId: "gpu/gpu0/power1" }
    readonly property Sensors.Sensor storageUsed: Sensors.Sensor { sensorId: "disk/all/used" }
    readonly property Sensors.Sensor storageTotal: Sensors.Sensor { sensorId: "disk/all/total" }
    readonly property Sensors.Sensor storageFree: Sensors.Sensor { sensorId: "disk/all/free" }
    readonly property Sensors.Sensor diskRead: Sensors.Sensor { sensorId: "disk/all/read" }
    readonly property Sensors.Sensor diskWrite: Sensors.Sensor { sensorId: "disk/all/write" }

    readonly property real netScale: Math.max(netDown.currentScale, netUp.currentScale)

    // Static per-tile description. Live values are read from `source` in the delegate,
    // so this list only changes when the config does and delegates are not rebuilt each tick.
    readonly property var tiles: [
        { key: "cpu", label: "CPU", source: cpu, accent: Kirigami.Theme.highlightColor, widest: "100%", show: showCpu },
        { key: "ram", label: "RAM", source: ram, accent: Kirigami.Theme.visitedLinkColor, widest: "100%", show: showRam },
        { key: "gpu", label: "GPU", source: gpu, accent: Kirigami.Theme.neutralTextColor, widest: "100%", show: showGpu },
        { key: "net", label: "NET", source: netDown, accent: Kirigami.Theme.positiveTextColor, widest: "↓999K", show: showNet },
        { key: "storage", label: "DISK", source: storage, accent: Kirigami.Theme.linkColor, widest: "100%", show: showStorage }
    ].filter(t => t.show)

    function percent(s: StatSource): string {
        if (s.status !== Sensors.Sensor.Ready || !Number.isFinite(s.value))
            return "–"
        return Math.round(s.value) + "%"
    }

    function shortRate(bytes) {
        const units = ["B", "K", "M", "G"]
        let v = Number(bytes) || 0
        let i = 0
        while (v >= 1000 && i < units.length - 1) {
            v /= 1024
            i++
        }
        return (v < 10 && i > 0 ? v.toFixed(1) : Math.round(v)) + units[i]
    }

    function tileText(key: string, s: StatSource): string {
        return key === "net" ? "↓" + shortRate(s.value) : percent(s)
    }

    function shown(s: Sensors.Sensor): string {
        return s.formattedValue || "–"
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: [cpu, ram, gpu, netDown, netUp, storage].forEach(s => s.sample(stats.capacity))
    }
}

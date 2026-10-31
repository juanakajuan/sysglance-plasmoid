import QtQuick
import org.kde.ksysguard.sensors as Sensors

Sensors.Sensor {
    // 0 means auto-scale to the recent peak (used for rates such as network).
    property real scaleMax: 0
    property real autoScaleFloor: 1
    property var history: []

    readonly property real currentScale: scaleMax > 0 ? scaleMax : Math.max(autoScaleFloor, ...history)
    readonly property real fraction: Math.min(1, (Number(value) || 0) / currentScale)

    updateRateLimit: 1000

    function sample(capacity) {
        // Skip until the first real reading so graphs do not start with a false zero.
        if (status !== Sensors.Sensor.Ready || value === undefined)
            return
        history = history.concat([Number(value) || 0]).slice(-capacity)
    }
}

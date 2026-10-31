import QtQuick

Canvas {
    id: canvas

    property var values: []
    property real scaleMax: 1
    property int capacity: 40
    property color color: "white"
    property real fillOpacity: 0.3

    onValuesChanged: requestPaint()
    onScaleMaxChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onColorChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        if (values.length < 2 || width <= 0 || height <= 0)
            return

        const step = width / (capacity - 1)
        const x0 = width - (values.length - 1) * step
        const yOf = v => height - Math.min(1, v / scaleMax) * (height - 1)

        ctx.beginPath()
        ctx.moveTo(x0, height)
        values.forEach((v, i) => ctx.lineTo(x0 + i * step, yOf(v)))
        ctx.lineTo(width, height)
        ctx.closePath()
        ctx.fillStyle = Qt.rgba(color.r, color.g, color.b, fillOpacity)
        ctx.fill()

        ctx.beginPath()
        values.forEach((v, i) => i === 0 ? ctx.moveTo(x0, yOf(v)) : ctx.lineTo(x0 + i * step, yOf(v)))
        ctx.strokeStyle = color
        ctx.lineWidth = 1.5
        ctx.lineJoin = "round"
        ctx.stroke()
    }
}

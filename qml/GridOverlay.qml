import QtQuick

// Framing guides drawn over the visible part of the preview.
// mode: 0 none, 1 rule of thirds, 2 square, 3 crosshair
Canvas {
    id: canvas

    property int mode: 0

    visible: mode !== 0
    opacity: 0.75
    renderStrategy: Canvas.Cooperative

    onModeChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    function line(ctx, x1, y1, x2, y2) {
        ctx.beginPath()
        ctx.moveTo(x1, y1)
        ctx.lineTo(x2, y2)
        ctx.stroke()
    }

    function strokeAll(ctx, draw) {
        // Dark halo first so the guides stay visible on bright scenes
        ctx.strokeStyle = "rgba(0, 0, 0, 0.35)"
        ctx.lineWidth = 3
        draw()
        ctx.strokeStyle = "rgba(255, 255, 255, 0.9)"
        ctx.lineWidth = 1
        draw()
    }

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        if (mode === 0 || width <= 0 || height <= 0)
            return
        const w = width, h = height
        const px = (v) => Math.round(v) + 0.5

        if (mode === 1) {
            strokeAll(ctx, () => {
                line(ctx, px(w / 3), 0, px(w / 3), h)
                line(ctx, px(2 * w / 3), 0, px(2 * w / 3), h)
                line(ctx, 0, px(h / 3), w, px(h / 3))
                line(ctx, 0, px(2 * h / 3), w, px(2 * h / 3))
            })
        } else if (mode === 2) {
            const side = Math.min(w, h)
            const x = (w - side) / 2, y = (h - side) / 2
            // Dim the area outside the square
            ctx.fillStyle = "rgba(0, 0, 0, 0.35)"
            ctx.fillRect(0, 0, x, h)
            ctx.fillRect(x + side, 0, w - x - side, h)
            ctx.fillRect(x, 0, side, y)
            ctx.fillRect(x, y + side, side, h - y - side)
            strokeAll(ctx, () => {
                ctx.strokeRect(px(x), px(y), Math.round(side) - 1, Math.round(side) - 1)
            })
        } else if (mode === 3) {
            const cx = px(w / 2), cy = px(h / 2)
            const arm = Math.min(w, h) * 0.05
            strokeAll(ctx, () => {
                line(ctx, cx - arm, cy, cx + arm, cy)
                line(ctx, cx, cy - arm, cx, cy + arm)
            })
        }
    }
}

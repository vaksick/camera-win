import QtQuick
import QtQuick.Controls.Basic

ToolTip {
    id: control
    delay: 600
    timeout: 5000
    padding: 8
    topPadding: 6
    bottomPadding: 6
    font.pixelSize: Theme.fontCaption

    contentItem: Text {
        text: control.text
        font: control.font
        color: Theme.textPrimary
        wrapMode: Text.Wrap
    }

    background: Rectangle {
        color: "#2C2C2C"
        radius: Theme.controlRadius
        border.color: Theme.strokeStrong
    }
}

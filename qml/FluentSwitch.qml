import QtQuick
import QtQuick.Controls.Basic

// Fluent toggle switch (40x20 track, sliding knob).
Switch {
    id: control

    hoverEnabled: true
    spacing: 12
    font.pixelSize: Theme.fontBody

    indicator: Rectangle {
        implicitWidth: 40
        implicitHeight: 20
        x: control.mirrored ? control.width - width - control.rightPadding : control.leftPadding
        y: control.topPadding + (control.availableHeight - height) / 2
        radius: height / 2
        color: control.checked ? (control.hovered ? Theme.accentHover : Theme.accent) : "transparent"
        border.width: control.checked ? 0 : 1
        border.color: Theme.textSecondary
        Behavior on color { ColorAnimation { duration: Theme.durationFast } }

        Rectangle {
            readonly property int knob: control.pressed ? 14 : (control.hovered ? 14 : 12)
            width: control.pressed ? knob + 3 : knob
            height: knob
            radius: knob / 2
            y: (parent.height - height) / 2
            x: control.checked ? parent.width - width - 4 : 4
            color: control.checked ? Theme.textOnAccent : Theme.textSecondary
            Behavior on x { NumberAnimation { duration: Theme.durationNormal; easing.type: Easing.OutCubic } }
            Behavior on width { NumberAnimation { duration: 100 } }
        }
    }

    contentItem: Text {
        leftPadding: control.indicator.width + (control.text.length > 0 ? control.spacing : 0)
        text: control.text
        font: control.font
        color: Theme.textPrimary
        verticalAlignment: Text.AlignVCenter
    }
}

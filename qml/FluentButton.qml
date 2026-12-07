import QtQuick
import QtQuick.Controls.Basic

// Standard / accent button following the Fluent control metrics.
Button {
    id: control

    property bool accent: false
    property string iconName

    implicitHeight: 32
    leftPadding: 12
    rightPadding: 12
    spacing: 8
    hoverEnabled: true
    focusPolicy: Qt.TabFocus
    font.pixelSize: Theme.fontBody

    contentItem: Row {
        spacing: control.spacing
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            width: 16
            height: 16
            visible: control.iconName.length > 0
            iconName: control.iconName
            color: textItem.color
        }
        Text {
            id: textItem
            anchors.verticalCenter: parent.verticalCenter
            text: control.text
            font: control.font
            color: !control.enabled ? Theme.textDisabled
                 : control.accent ? Theme.textOnAccent : Theme.textPrimary
        }
    }

    background: Rectangle {
        implicitWidth: 96
        radius: Theme.controlRadius
        color: control.accent
               ? (control.pressed ? Theme.accentPressed : control.hovered ? Theme.accentHover : Theme.accent)
               : (control.pressed ? Theme.controlPressed : control.hovered ? Theme.controlHover : Theme.control)
        border.color: control.accent ? "transparent" : Theme.stroke
        opacity: control.enabled ? 1 : 0.6
        Behavior on color { ColorAnimation { duration: 100 } }

        Rectangle {
            anchors.fill: parent
            anchors.margins: -3
            radius: Theme.controlRadius + 3
            color: "transparent"
            border.width: 2
            border.color: Theme.textPrimary
            visible: control.visualFocus
        }
    }
}

import QtQuick
import QtQuick.Controls.Basic

// Flat circular icon button used on the overlays and the control rail.
AbstractButton {
    id: control

    property string iconName
    property color iconColor: Theme.textPrimary
    property int size: 40
    property int iconSize: 20
    property string toolTipText
    property bool highlighted: false

    implicitWidth: size
    implicitHeight: size
    hoverEnabled: true
    focusPolicy: Qt.NoFocus
    opacity: enabled ? 1.0 : 0.4

    Accessible.name: toolTipText

    contentItem: Item {
        Icon {
            anchors.centerIn: parent
            width: control.iconSize
            height: control.iconSize
            iconName: control.iconName
            color: control.highlighted ? Theme.accent : control.iconColor
            Behavior on color { ColorAnimation { duration: Theme.durationFast } }
        }
    }

    background: Rectangle {
        radius: width / 2
        color: control.pressed ? Theme.subtlePressed
             : control.hovered ? Theme.subtleHover
             : "transparent"
        Behavior on color { ColorAnimation { duration: 100 } }
    }

    FluentToolTip {
        visible: control.hovered && control.toolTipText.length > 0
        text: control.toolTipText
    }
}

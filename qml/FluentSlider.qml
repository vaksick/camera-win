import QtQuick
import QtQuick.Controls.Basic

// Fluent slider (horizontal or vertical) with an accent track and ringed thumb.
Slider {
    id: control

    hoverEnabled: true
    readonly property bool isVertical: orientation === Qt.Vertical

    background: Item {
        x: control.leftPadding + (control.isVertical ? (control.availableWidth - width) / 2 : 0)
        y: control.topPadding + (control.isVertical ? 0 : (control.availableHeight - height) / 2)
        implicitWidth: control.isVertical ? 4 : 160
        implicitHeight: control.isVertical ? 160 : 4
        width: control.isVertical ? 4 : control.availableWidth
        height: control.isVertical ? control.availableHeight : 4

        Rectangle {
            anchors.fill: parent
            radius: 2
            color: Theme.strokeStrong
        }
        Rectangle {
            radius: 2
            color: control.enabled ? Theme.accent : Theme.textDisabled
            x: 0
            y: control.isVertical ? control.visualPosition * parent.height : 0
            width: control.isVertical ? parent.width : control.visualPosition * parent.width
            height: control.isVertical ? parent.height - y : parent.height
        }
    }

    handle: Rectangle {
        x: control.leftPadding + (control.isVertical ? (control.availableWidth - width) / 2
                                                   : control.visualPosition * (control.availableWidth - width))
        y: control.topPadding + (control.isVertical ? control.visualPosition * (control.availableHeight - height)
                                                  : (control.availableHeight - height) / 2)
        implicitWidth: 20
        implicitHeight: 20
        radius: 10
        color: "#454545"
        border.color: Theme.strokeStrong

        Rectangle {
            anchors.centerIn: parent
            width: control.pressed ? 10 : control.hovered ? 14 : 12
            height: width
            radius: width / 2
            color: control.enabled ? Theme.accent : Theme.textDisabled
            Behavior on width { NumberAnimation { duration: 100 } }
        }
    }
}

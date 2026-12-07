import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// Vertical exposure-compensation slider that pops out below the top bar.
Popup {
    id: root

    property real value: 0
    property bool supported: true
    signal moved(real value)

    width: 64
    height: 240
    padding: 10
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

    enter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.durationFast }
            NumberAnimation { property: "scale"; from: 0.92; to: 1; duration: Theme.durationNormal; easing.type: Easing.OutCubic }
        }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; to: 0; duration: 100 }
    }

    background: Rectangle {
        color: Theme.surface
        radius: Theme.radius
        border.color: Theme.strokeStrong
    }

    contentItem: ColumnLayout {
        spacing: 6

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: (root.value > 0 ? "+" : "") + root.value.toFixed(1)
            color: Theme.textPrimary
            font.pixelSize: Theme.fontCaption
            font.features: { "tnum": 1 }
        }

        FluentSlider {
            Layout.alignment: Qt.AlignHCenter
            Layout.fillHeight: true
            orientation: Qt.Vertical
            enabled: root.supported
            from: -2
            to: 2
            stepSize: 0.1
            value: root.value
            onMoved: root.moved(value)
        }

        RoundIconButton {
            Layout.alignment: Qt.AlignHCenter
            size: 32
            iconSize: 16
            iconName: "brightness"
            toolTipText: root.supported ? qsTr("Reset brightness") : qsTr("Not supported by this camera")
            onClicked: root.moved(0)
        }
    }
}

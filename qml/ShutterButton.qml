import QtQuick
import QtQuick.Controls.Basic

// Large circular shutter: white ring + filled centre. The centre turns red in
// video mode and morphs into a rounded "stop" square while recording.
AbstractButton {
    id: control

    property bool videoMode: false
    property bool recording: false
    property bool counting: false

    implicitWidth: 64
    implicitHeight: 64
    hoverEnabled: true
    focusPolicy: Qt.NoFocus
    opacity: enabled ? 1.0 : 0.5

    Accessible.name: recording ? qsTr("Stop recording")
                   : videoMode ? qsTr("Start recording") : qsTr("Take photo")

    scale: pressed ? 0.88 : (hovered ? 1.04 : 1.0)
    Behavior on scale { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }

    background: Item {}

    contentItem: Item {
        Rectangle {
            id: ring
            anchors.fill: parent
            radius: width / 2
            color: "transparent"
            border.width: 3
            border.color: control.recording ? Theme.recording : Theme.textPrimary
            Behavior on border.color { ColorAnimation { duration: Theme.durationNormal } }
        }

        Rectangle {
            id: core
            anchors.centerIn: parent
            width: control.recording ? 24 : parent.width - 14
            height: width
            radius: control.recording ? 5 : width / 2
            color: (control.recording || control.videoMode) ? Theme.recording
                 : control.pressed ? "#DADADA" : "#FFFFFF"
            opacity: control.counting ? 0.55 : 1.0

            Behavior on width { NumberAnimation { duration: Theme.durationNormal; easing.type: Easing.OutCubic } }
            Behavior on radius { NumberAnimation { duration: Theme.durationNormal; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: Theme.durationSlow } }
            Behavior on opacity { NumberAnimation { duration: Theme.durationFast } }
        }
    }
}

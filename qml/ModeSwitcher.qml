pragma ComponentBehavior: Bound

import QtQuick

// Vertical Photo / Video switcher; the active mode is highlighted with the accent colour.
Item {
    id: root

    property int mode: 0
    signal modeRequested(int mode)

    implicitWidth: 48
    implicitHeight: column.implicitHeight

    readonly property var modes: [
        { icon: "photo", label: qsTr("Photo") },
        { icon: "video", label: qsTr("Video") }
    ]

    // Sliding accent pill behind the active mode
    Rectangle {
        width: 40
        height: 40
        radius: 20
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.mode * (40 + column.spacing)
        color: Qt.rgba(76 / 255, 194 / 255, 1, 0.16)
        border.color: Qt.rgba(76 / 255, 194 / 255, 1, 0.45)
        Behavior on y { NumberAnimation { duration: Theme.durationNormal; easing.type: Easing.OutCubic } }
    }

    Column {
        id: column
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 8

        Repeater {
            model: root.modes
            delegate: RoundIconButton {
                required property var modelData
                required property int index
                iconName: modelData.icon
                toolTipText: modelData.label
                highlighted: root.mode === index
                iconColor: Theme.textSecondary
                onClicked: root.modeRequested(index)
            }
        }
    }
}

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Effects

// Round thumbnail of the last capture; clicking opens it.
AbstractButton {
    id: control

    property url imageSource
    property bool isVideo: false
    property bool hasCapture: false

    implicitWidth: 48
    implicitHeight: 48
    hoverEnabled: true
    focusPolicy: Qt.NoFocus
    enabled: hasCapture

    Accessible.name: qsTr("Open last capture")

    // Small pop animation whenever a new capture arrives
    function pop() { popAnim.restart() }

    SequentialAnimation {
        id: popAnim
        NumberAnimation { target: control; property: "scale"; from: 0.6; to: 1.08; duration: 180; easing.type: Easing.OutCubic }
        NumberAnimation { target: control; property: "scale"; to: 1.0; duration: 120; easing.type: Easing.InOutQuad }
    }

    background: Rectangle {
        radius: width / 2
        color: "#2B2B2B"
        border.width: 2
        border.color: control.hovered ? Theme.textPrimary : Theme.strokeStrong
        Behavior on border.color { ColorAnimation { duration: Theme.durationFast } }
    }

    contentItem: Item {
        Image {
            id: picture
            anchors.fill: parent
            anchors.margins: 2
            source: control.imageSource
            // Item-grabber URLs (video thumbnails) are already small and reject sourceSize
            sourceSize: String(control.imageSource).startsWith("itemgrabber:") ? Qt.size(-1, -1) : Qt.size(128, 128)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: false
            layer.enabled: true
        }

        Item {
            id: mask
            anchors.fill: picture
            visible: false
            layer.enabled: true
            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: "black"
            }
        }

        MultiEffect {
            anchors.fill: picture
            source: picture
            maskEnabled: true
            maskSource: mask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1.0
            visible: picture.status === Image.Ready
        }

        Icon {
            anchors.centerIn: parent
            width: 18
            height: 18
            iconName: control.isVideo ? "video" : "photo"
            color: Theme.textPrimary
            visible: control.hasCapture && (control.isVideo || picture.status !== Image.Ready)
            opacity: picture.status === Image.Ready ? 0.9 : 0.6
        }
    }

    FluentToolTip {
        visible: control.hovered
        text: qsTr("Open last capture")
    }
}

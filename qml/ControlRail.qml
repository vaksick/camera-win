import QtQuick
import QtQuick.Effects

// Right-hand vertical control strip with an acrylic-like blurred backdrop.
Item {
    id: root

    property Item backdropSource
    property bool showSwitchCamera: false
    property int mode: 0
    property bool recording: false
    property bool counting: false
    property bool shutterEnabled: true
    property string recordingTime: "00:00"
    property url thumbnailSource
    property bool thumbnailIsVideo: false
    property bool hasCapture: false

    signal switchCameraClicked()
    signal shutterClicked()
    signal modeRequested(int mode)
    signal thumbnailClicked()

    function popThumbnail() { thumbnail.pop() }

    width: Theme.railWidth

    // Acrylic: blurred copy of the live preview behind the rail plus a dark tint
    ShaderEffectSource {
        id: backdrop
        anchors.fill: parent
        sourceItem: root.backdropSource
        sourceRect: root.backdropSource
                    ? root.mapToItem(root.backdropSource, 0, 0, root.width, root.height)
                    : Qt.rect(0, 0, 0, 0)
        visible: false
        live: true
        recursive: false
    }
    MultiEffect {
        anchors.fill: parent
        source: backdrop
        visible: root.backdropSource !== null
        blurEnabled: true
        blurMax: 48
        blur: 1.0
        saturation: 0.2
    }
    Rectangle {
        anchors.fill: parent
        color: Theme.rail
    }
    Rectangle {
        anchors.left: parent.left
        width: 1
        height: parent.height
        color: Theme.stroke
    }

    RoundIconButton {
        id: switchButton
        anchors.top: parent.top
        anchors.topMargin: 16
        anchors.horizontalCenter: parent.horizontalCenter
        iconName: "switch-camera"
        toolTipText: qsTr("Change camera")
        visible: root.showSwitchCamera
        enabled: !root.recording
        onClicked: root.switchCameraClicked()
    }

    Column {
        anchors.centerIn: parent
        spacing: 14

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.recordingTime
            color: Theme.textPrimary
            font.pixelSize: Theme.fontCaption
            font.weight: Font.DemiBold
            font.features: { "tnum": 1 }
            opacity: root.recording ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.durationFast } }
        }

        ShutterButton {
            anchors.horizontalCenter: parent.horizontalCenter
            videoMode: root.mode === 1
            recording: root.recording
            counting: root.counting
            enabled: root.shutterEnabled
            onClicked: root.shutterClicked()
        }

        ModeSwitcher {
            anchors.horizontalCenter: parent.horizontalCenter
            mode: root.mode
            enabled: !root.recording
            opacity: enabled ? 1 : 0.4
            onModeRequested: (m) => root.modeRequested(m)
        }
    }

    ThumbnailButton {
        id: thumbnail
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 20
        anchors.horizontalCenter: parent.horizontalCenter
        imageSource: root.thumbnailSource
        isVideo: root.thumbnailIsVideo
        hasCapture: root.hasCapture
        onClicked: root.thumbnailClicked()
    }
}

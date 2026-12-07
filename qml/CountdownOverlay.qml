import QtQuick

// Big centred self-timer digits that pulse on every tick.
Item {
    id: root

    property int remaining: 0
    property bool active: false

    visible: opacity > 0
    opacity: active ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: Theme.durationFast } }

    onRemainingChanged: if (active) tick.restart()

    Text {
        id: digits
        anchors.centerIn: parent
        text: root.remaining
        color: Theme.textPrimary
        font.pixelSize: Math.min(root.width, root.height) * 0.28
        font.weight: Font.Light
        style: Text.Raised
        styleColor: Qt.rgba(0, 0, 0, 0.45)
    }

    ParallelAnimation {
        id: tick
        NumberAnimation { target: digits; property: "scale"; from: 1.25; to: 1.0; duration: 350; easing.type: Easing.OutCubic }
        NumberAnimation { target: digits; property: "opacity"; from: 0.2; to: 1.0; duration: 250; easing.type: Easing.OutCubic }
    }
}

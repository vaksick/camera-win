import QtQuick
import QtQuick.Layouts

// Fluent-style InfoBar shown at the top for permission / busy / capture errors.
Rectangle {
    id: root

    property string severity: "info"   // "info" | "warning" | "error"
    property string title
    property string message
    property bool open: false

    function show(sev: string, titleText: string, messageText: string, autoHideMs: int) {
        severity = sev
        title = titleText
        message = messageText
        open = true
        if (autoHideMs > 0) {
            hideTimer.interval = autoHideMs
            hideTimer.restart()
        } else {
            hideTimer.stop()
        }
    }
    function hide() { open = false }

    implicitHeight: Math.max(48, layout.implicitHeight + 20)
    radius: Theme.radius
    color: severity === "error" ? Theme.errorBackground
         : severity === "warning" ? Theme.warningBackground
         : Theme.infoBackground
    border.color: Theme.stroke

    visible: opacity > 0
    opacity: open ? 1 : 0
    transform: Translate { y: root.open ? 0 : -12; Behavior on y { NumberAnimation { duration: Theme.durationNormal; easing.type: Easing.OutCubic } } }
    Behavior on opacity { NumberAnimation { duration: Theme.durationNormal; easing.type: Easing.OutCubic } }

    Timer {
        id: hideTimer
        onTriggered: root.open = false
    }

    RowLayout {
        id: layout
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 6
        spacing: 12

        Icon {
            Layout.alignment: Qt.AlignVCenter
            iconName: root.severity === "info" ? "info" : "error"
            color: root.severity === "error" ? Theme.errorIcon
                 : root.severity === "warning" ? Theme.warningIcon
                 : Theme.accent
        }

        Text {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            textFormat: Text.StyledText
            text: "<b>" + root.title + "</b>&nbsp;&nbsp;" + root.message
            color: Theme.textPrimary
            font.pixelSize: Theme.fontBody
            wrapMode: Text.Wrap
        }

        RoundIconButton {
            Layout.alignment: Qt.AlignVCenter
            size: 36
            iconSize: 16
            iconName: "close"
            toolTipText: qsTr("Close")
            onClicked: root.hide()
        }
    }
}

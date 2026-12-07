import QtQuick
import QtQuick.Layouts

// Shown when no camera exists or the camera cannot be opened.
Item {
    id: root

    property string title: qsTr("We can't find your camera")
    property string detail: qsTr("Check that it's connected and installed properly, and that it isn't being used by another app.")
    property bool showRetry: false

    signal retryClicked()

    ColumnLayout {
        anchors.centerIn: parent
        width: Math.min(root.width - 48, 460)
        spacing: 12

        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: 8
            implicitWidth: 88
            implicitHeight: 88
            radius: 44
            color: "#1C1C1C"
            border.color: Theme.stroke
            Icon {
                anchors.centerIn: parent
                width: 40
                height: 40
                iconName: "no-camera"
                color: Theme.textSecondary
            }
        }

        Text {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: root.title
            color: Theme.textPrimary
            font.pixelSize: Theme.fontSubtitle
            font.weight: Font.DemiBold
            wrapMode: Text.Wrap
        }

        Text {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: root.detail
            color: Theme.textSecondary
            font.pixelSize: Theme.fontBody
            wrapMode: Text.Wrap
            lineHeight: 1.15
        }

        FluentButton {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 8
            visible: root.showRetry
            accent: true
            text: qsTr("Try again")
            onClicked: root.retryClicked()
        }
    }
}

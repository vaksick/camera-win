import QtQuick
import QtQuick.Layouts

// Fluent "settings card": rounded 8 px tile with icon, title, description and
// an arbitrary control placed below the header.
Rectangle {
    id: root

    property string iconName
    property string title
    property string description
    default property alias content: contentColumn.data

    Layout.fillWidth: true
    implicitHeight: layout.implicitHeight + 28
    radius: Theme.radius
    color: Theme.card
    border.color: Theme.stroke

    ColumnLayout {
        id: layout
        anchors.fill: parent
        anchors.margins: 14
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Icon {
                Layout.alignment: Qt.AlignTop
                visible: root.iconName.length > 0
                iconName: root.iconName
                color: Theme.textPrimary
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    Layout.fillWidth: true
                    text: root.title
                    color: Theme.textPrimary
                    font.pixelSize: Theme.fontBody
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    visible: text.length > 0
                    text: root.description
                    color: Theme.textSecondary
                    font.pixelSize: Theme.fontCaption
                    wrapMode: Text.Wrap
                }
            }
        }

        ColumnLayout {
            id: contentColumn
            Layout.fillWidth: true
            spacing: 8
        }
    }
}

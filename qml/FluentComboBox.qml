pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic

// Dark Fluent ComboBox. Bind `selectedIndex` to the persisted value and react
// to `picked(index)`; the binding is restored after each user selection.
ComboBox {
    id: control

    property int selectedIndex: -1
    signal picked(int index)

    currentIndex: selectedIndex
    onActivated: (index) => {
        picked(index)
        currentIndex = Qt.binding(() => control.selectedIndex)
    }

    implicitHeight: 32
    hoverEnabled: true
    font.pixelSize: Theme.fontBody
    leftPadding: 11
    rightPadding: 34

    delegate: ItemDelegate {
        id: delegate
        required property int index
        required property var model

        width: ListView.view ? ListView.view.width : implicitWidth
        height: 34
        hoverEnabled: true
        highlighted: control.highlightedIndex === index

        contentItem: Text {
            leftPadding: 8
            text: delegate.model[control.textRole] !== undefined ? delegate.model[control.textRole] : delegate.model.modelData
            color: Theme.textPrimary
            font: control.font
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }

        background: Rectangle {
            anchors.fill: parent
            anchors.leftMargin: 4
            anchors.rightMargin: 4
            anchors.topMargin: 1
            anchors.bottomMargin: 1
            radius: Theme.controlRadius
            color: delegate.highlighted ? Theme.subtleHover : "transparent"

            // Accent pill marking the current item
            Rectangle {
                width: 3
                height: 16
                radius: 1.5
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.accent
                visible: control.currentIndex === delegate.index
            }
        }
    }

    indicator: Icon {
        x: control.width - width - 11
        y: (control.height - height) / 2
        width: 14
        height: 14
        iconName: "chevron-down"
        color: Theme.textSecondary
    }

    contentItem: Text {
        text: control.displayText
        font: control.font
        color: control.enabled ? Theme.textPrimary : Theme.textDisabled
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    background: Rectangle {
        implicitWidth: 160
        radius: Theme.controlRadius
        color: control.pressed ? Theme.controlPressed : control.hovered ? Theme.controlHover : Theme.control
        border.color: Theme.stroke
        Behavior on color { ColorAnimation { duration: 100 } }
    }

    popup: Popup {
        y: control.height + 2
        width: control.width
        implicitHeight: Math.min(contentItem.implicitHeight + topPadding + bottomPadding, 320)
        topPadding: 4
        bottomPadding: 4
        leftPadding: 0
        rightPadding: 0

        enter: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.durationFast }
            NumberAnimation { property: "y"; from: control.height - 6; to: control.height + 2; duration: Theme.durationNormal; easing.type: Easing.OutCubic }
        }
        exit: Transition {
            NumberAnimation { property: "opacity"; to: 0; duration: 100 }
        }

        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: control.delegateModel
            currentIndex: control.highlightedIndex
            boundsBehavior: Flickable.StopAtBounds
            ScrollIndicator.vertical: ScrollIndicator {}
        }

        background: Rectangle {
            color: "#2C2C2C"
            radius: Theme.radius
            border.color: Theme.strokeStrong
        }
    }
}

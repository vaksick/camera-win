import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Dialogs
import QtQuick.Layouts
import CameraApp

// Slide-in settings panel (from the left, under the gear button).
Popup {
    id: root

    // Inputs supplied by Main.qml
    property var cameraModel: []          // [{ text, id }]
    property int cameraIndex: -1
    property var photoResolutions: []     // [{ label, width, height }]
    property int photoResolutionIndex: -1
    property var videoResolutions: []
    property int videoResolutionIndex: -1
    property var frameRates: []           // [int]
    property int frameRateIndex: -1
    property bool recording: false

    component SectionHeader: Text {
        Layout.fillWidth: true
        Layout.topMargin: 14
        Layout.bottomMargin: 2
        color: Theme.textPrimary
        font.pixelSize: Theme.fontBody
        font.weight: Font.DemiBold
    }

    readonly property int panelWidth: Math.min(380, (parent ? parent.width : 400) - Theme.railWidth - 24)

    x: 12
    y: 12
    width: panelWidth
    height: (parent ? parent.height : 600) - 24
    padding: 0
    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    Overlay.modal: Rectangle { color: Qt.rgba(0, 0, 0, 0.25) }

    enter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "x"; from: -root.panelWidth; to: 12; duration: Theme.durationSlow; easing.type: Easing.OutCubic }
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.durationNormal; easing.type: Easing.OutCubic }
        }
    }
    exit: Transition {
        ParallelAnimation {
            NumberAnimation { property: "x"; from: 12; to: -root.panelWidth; duration: Theme.durationNormal; easing.type: Easing.OutCubic }
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Theme.durationNormal; easing.type: Easing.OutCubic }
        }
    }

    background: Rectangle {
        color: Theme.surface
        radius: Theme.radius
        border.color: Theme.strokeStrong
    }

    FolderDialog {
        id: folderDialog
        title: qsTr("Choose where to save photos and videos")
        currentFolder: CameraBackend.outputFolderUrl
        onAccepted: CameraBackend.setOutputFolderUrl(selectedFolder)
    }

    contentItem: ColumnLayout {
        spacing: 0

        // Header
        RowLayout {
            Layout.fillWidth: true
            Layout.margins: 16
            Layout.bottomMargin: 8
            Text {
                Layout.fillWidth: true
                text: qsTr("Settings")
                color: Theme.textPrimary
                font.pixelSize: Theme.fontSubtitle
                font.weight: Font.DemiBold
            }
            RoundIconButton {
                size: 32
                iconSize: 16
                iconName: "close"
                toolTipText: qsTr("Close (Esc)")
                onClicked: root.close()
            }
        }

        ScrollView {
            id: scroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: availableWidth
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            ColumnLayout {
                width: scroll.availableWidth
                spacing: 6

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 16
                    Layout.rightMargin: 16
                    Layout.bottomMargin: 16
                    spacing: 6

                    SectionHeader { Layout.topMargin: 0; text: qsTr("General") }

                    SettingsCard {
                        iconName: "language"
                        title: qsTr("Language")
                        FluentComboBox {
                            Layout.fillWidth: true
                            model: CameraBackend.availableLanguages
                            textRole: "text"
                            selectedIndex: Math.max(0, CameraBackend.availableLanguages
                                                    .findIndex(l => l.code === CameraBackend.language))
                            onPicked: (index) => CameraBackend.language = CameraBackend.availableLanguages[index].code
                        }
                    }

                    SectionHeader { text: qsTr("Camera") }

                    SettingsCard {
                        iconName: "switch-camera"
                        title: qsTr("Camera device")
                        description: root.cameraModel.length === 0 ? qsTr("No camera detected") : ""
                        FluentComboBox {
                            Layout.fillWidth: true
                            enabled: root.cameraModel.length > 1 && !root.recording
                            model: root.cameraModel
                            textRole: "text"
                            selectedIndex: root.cameraIndex
                            onPicked: (index) => CameraBackend.cameraId = root.cameraModel[index].id
                        }
                    }

                    SettingsCard {
                        iconName: "brightness"
                        title: qsTr("Preview")
                        description: qsTr("Fill the window by cropping the preview (double-click the preview to toggle).")
                        FluentSwitch {
                            text: CameraBackend.cropPreview ? qsTr("Fill (crop)") : qsTr("Fit (letterbox)")
                            checked: CameraBackend.cropPreview
                            onToggled: CameraBackend.cropPreview = checked
                        }
                    }

                    SectionHeader { text: qsTr("Photo settings") }

                    SettingsCard {
                        iconName: "photo"
                        title: qsTr("Photo resolution")
                        FluentComboBox {
                            Layout.fillWidth: true
                            enabled: root.photoResolutions.length > 0 && !root.recording
                            model: root.photoResolutions
                            textRole: "label"
                            selectedIndex: root.photoResolutionIndex
                            onPicked: (index) => {
                                const r = root.photoResolutions[index]
                                CameraBackend.photoResolution = Qt.size(r.width, r.height)
                            }
                        }
                    }

                    SettingsCard {
                        iconName: "photo"
                        title: qsTr("Photo quality")
                        description: qsTr("Higher quality means larger JPEG files.")
                        FluentComboBox {
                            Layout.fillWidth: true
                            model: [qsTr("Very low"), qsTr("Low"), qsTr("Normal"), qsTr("High"), qsTr("Very high")]
                            selectedIndex: CameraBackend.photoQuality
                            onPicked: (index) => CameraBackend.photoQuality = index
                        }
                    }

                    SectionHeader { text: qsTr("Video settings") }

                    SettingsCard {
                        iconName: "video"
                        title: qsTr("Video resolution")
                        FluentComboBox {
                            Layout.fillWidth: true
                            enabled: root.videoResolutions.length > 0 && !root.recording
                            model: root.videoResolutions
                            textRole: "label"
                            selectedIndex: root.videoResolutionIndex
                            onPicked: (index) => {
                                const r = root.videoResolutions[index]
                                CameraBackend.videoResolution = Qt.size(r.width, r.height)
                                CameraBackend.videoFrameRate = 0
                            }
                        }
                    }

                    SettingsCard {
                        iconName: "video"
                        title: qsTr("Frame rate")
                        FluentComboBox {
                            Layout.fillWidth: true
                            enabled: root.frameRates.length > 0 && !root.recording
                            model: root.frameRates.map(fps => qsTr("%1 fps").arg(fps))
                            selectedIndex: root.frameRateIndex
                            onPicked: (index) => CameraBackend.videoFrameRate = root.frameRates[index]
                        }
                    }

                    SectionHeader { text: qsTr("Capture") }

                    SettingsCard {
                        iconName: "grid"
                        title: qsTr("Framing grid")
                        FluentComboBox {
                            Layout.fillWidth: true
                            model: [qsTr("None"), qsTr("Rule of thirds"), qsTr("Square"), qsTr("Crosshair")]
                            selectedIndex: CameraBackend.gridMode
                            onPicked: (index) => CameraBackend.gridMode = index
                        }
                    }

                    SettingsCard {
                        iconName: "timer"
                        title: qsTr("Self-timer")
                        FluentComboBox {
                            Layout.fillWidth: true
                            model: [qsTr("Off"), qsTr("2 seconds"), qsTr("5 seconds"), qsTr("10 seconds")]
                            selectedIndex: Math.max(0, [0, 2, 5, 10].indexOf(CameraBackend.selfTimer))
                            onPicked: (index) => CameraBackend.selfTimer = [0, 2, 5, 10][index]
                        }
                    }

                    SectionHeader { text: qsTr("Storage") }

                    SettingsCard {
                        iconName: "folder"
                        title: qsTr("Save photos and videos to")
                        description: CameraBackend.outputFolder

                        Flow {
                            Layout.fillWidth: true
                            spacing: 8
                            FluentButton {
                                text: qsTr("Change folder")
                                accent: true
                                onClicked: folderDialog.open()
                            }
                            FluentButton {
                                text: qsTr("Open")
                                iconName: "open-external"
                                onClicked: CameraBackend.openOutputFolder()
                            }
                            FluentButton {
                                text: qsTr("Reset")
                                visible: CameraBackend.outputFolder !== CameraBackend.defaultOutputFolder
                                onClicked: CameraBackend.resetOutputFolder()
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.topMargin: 12
                        horizontalAlignment: Text.AlignHCenter
                        text: qsTr("Camera %1  ·  Space: capture  ·  Ctrl+,: settings  ·  Esc: close / stop")
                              .arg(CameraBackend.appVersion)
                        color: Theme.textSecondary
                        font.pixelSize: Theme.fontCaption
                        wrapMode: Text.Wrap
                    }
                }
            }
        }
    }
}

import QtQuick
import QtQuick.Controls.Basic
import QtMultimedia
import CameraApp

ApplicationWindow {
    id: window

    width: 1280
    height: 760
    minimumWidth: 640
    minimumHeight: 420
    visible: true
    title: qsTr("Camera")
    color: Theme.background

    // ---- Device / state model --------------------------------------------

    readonly property var cameras: mediaDevices.videoInputs
    readonly property bool hasCamera: cameras.length > 0
    readonly property int cameraIndex: indexForCameraId(CameraBackend.cameraId, cameras)
    readonly property bool videoMode: CameraBackend.mode === CameraBackend.VideoMode
    readonly property bool recording: recorder.recorderState !== MediaRecorder.StoppedState
    readonly property bool counting: countdownTimer.running
    property bool cameraFailed: false
    property url videoThumbnail: ""

    readonly property var cameraModel: {
        const list = []
        for (let i = 0; i < cameras.length; ++i)
            list.push({ text: cameras[i].description, id: CameraBackend.deviceId(cameras[i]) })
        return list
    }

    // Labels come from C++ tr(); depend on the language so they are rebuilt on switch
    readonly property var photoResolutions: CameraBackend.language !== undefined && hasCamera
                                            ? CameraBackend.resolutions(camera.cameraDevice) : []
    readonly property int photoResolutionIndex: Math.max(0, indexOfSize(photoResolutions, CameraBackend.photoResolution))

    readonly property var videoResolutions: photoResolutions
    readonly property int videoResolutionIndex: {
        const idx = indexOfSize(videoResolutions, CameraBackend.videoResolution)
        if (idx >= 0)
            return idx
        // Default: the largest resolution that still records at >= 25 fps
        for (let i = 0; i < videoResolutions.length; ++i) {
            const r = videoResolutions[i]
            const rates = CameraBackend.frameRates(camera.cameraDevice, Qt.size(r.width, r.height))
            if (rates.length > 0 && rates[0] >= 25)
                return i
        }
        return 0
    }
    readonly property size effectiveVideoResolution: videoResolutions.length > 0
        ? Qt.size(videoResolutions[videoResolutionIndex].width, videoResolutions[videoResolutionIndex].height)
        : Qt.size(-1, -1)
    readonly property var frameRates: hasCamera ? CameraBackend.frameRates(camera.cameraDevice, effectiveVideoResolution) : []
    readonly property int frameRateIndex: Math.max(0, frameRates.indexOf(CameraBackend.videoFrameRate))

    function indexForCameraId(id, list) {
        for (let i = 0; i < list.length; ++i)
            if (CameraBackend.deviceId(list[i]) === id)
                return i
        for (let j = 0; j < list.length; ++j)
            if (list[j].isDefault)
                return j
        return list.length > 0 ? 0 : -1
    }

    function indexOfSize(list, size) {
        if (!size || size.width <= 0)
            return -1
        for (let i = 0; i < list.length; ++i)
            if (list[i].width === size.width && list[i].height === size.height)
                return i
        return -1
    }

    function applyCameraFormat() {
        if (!hasCamera || recording)
            return
        const format = videoMode
            ? CameraBackend.bestFormat(camera.cameraDevice, effectiveVideoResolution,
                                       frameRates.length > 0 ? frameRates[frameRateIndex] : 0)
            : CameraBackend.bestFormat(camera.cameraDevice, CameraBackend.photoResolution, 0)
        if (format.resolution.width <= 0)
            return
        const current = camera.cameraFormat
        if (format.resolution.width !== current.resolution.width
                || format.resolution.height !== current.resolution.height
                || format.maxFrameRate !== current.maxFrameRate
                || format.pixelFormat !== current.pixelFormat)
            camera.cameraFormat = format
    }

    // Coalesce bursts of setting changes into one format switch
    Timer {
        id: formatTimer
        interval: 0
        onTriggered: window.applyCameraFormat()
    }
    Connections {
        target: CameraBackend
        function onModeChanged() { formatTimer.restart(); modeFade.restart() }
        function onPhotoResolutionChanged() { formatTimer.restart() }
        function onVideoResolutionChanged() { formatTimer.restart() }
        function onVideoFrameRateChanged() { formatTimer.restart() }
        function onLastCaptureChanged() { rail.popThumbnail() }
    }

    // ---- Actions ----------------------------------------------------------

    function shutter() {
        if (!hasCamera || settings.opened)
            return
        if (counting) {
            cancelCountdown()
            return
        }
        if (recording) {
            recorder.stop()
            return
        }
        if (CameraBackend.selfTimer > 0) {
            countdownOverlay.remaining = CameraBackend.selfTimer
            countdownTimer.start()
            return
        }
        captureNow()
    }

    function captureNow() {
        if (videoMode) {
            recorder.outputLocation = CameraBackend.newVideoUrl()
            preview.grabToImage(result => window.videoThumbnail = result.url, Qt.size(160, 90))
            recorder.record()
        } else {
            if (!imageCapture.readyForCapture) {
                infoBar.show("warning", qsTr("Camera busy."), qsTr("Please try again in a moment."), 3000)
                return
            }
            imageCapture.captureToFile(CameraBackend.newPhotoPath())
            flash.restart()
        }
    }

    function cancelCountdown() {
        countdownTimer.stop()
    }

    function switchCamera() {
        if (cameras.length < 2 || recording)
            return
        const next = (cameraIndex + 1) % cameras.length
        CameraBackend.cameraId = CameraBackend.deviceId(cameras[next])
    }

    function cycleTimer() {
        const values = [0, 2, 5, 10]
        const i = values.indexOf(CameraBackend.selfTimer)
        CameraBackend.selfTimer = values[(i + 1) % values.length]
    }

    function retryCamera() {
        cameraFailed = false
        infoBar.hide()
        camera.stop()
        camera.start()
    }

    // ---- Multimedia pipeline ----------------------------------------------

    MediaDevices { id: mediaDevices }

    CaptureSession {
        id: session
        camera: Camera {
            id: camera
            cameraDevice: window.hasCamera && window.cameraIndex >= 0
                          ? window.cameras[window.cameraIndex] : mediaDevices.defaultVideoInput
            active: window.hasCamera && !window.cameraFailed
            exposureCompensation: 0

            onCameraDeviceChanged: {
                window.cameraFailed = false
                formatTimer.restart()
            }
            onErrorOccurred: (error, errorString) => {
                window.cameraFailed = true
                infoBar.show("error", qsTr("Can't start the camera."),
                             (errorString.length > 0 ? errorString + " " : "")
                             + qsTr("It may be in use by another app, or access was denied."), 0)
            }
        }
        imageCapture: ImageCapture {
            id: imageCapture
            fileFormat: ImageCapture.JPEG
            quality: CameraBackend.photoQuality
            onImageSaved: (requestId, path) => CameraBackend.setLastCapture(path)
            onErrorOccurred: (requestId, error, message) =>
                infoBar.show("error", qsTr("Couldn't save the photo."), message, 6000)
        }
        recorder: MediaRecorder {
            id: recorder
            mediaFormat {
                fileFormat: MediaFormat.MPEG4
                videoCodec: MediaFormat.VideoCodec.H264
                audioCodec: MediaFormat.AudioCodec.AAC
            }
            quality: MediaRecorder.HighQuality
            onRecorderStateChanged: {
                if (recorderState === MediaRecorder.StoppedState && actualLocation.toString().length > 0)
                    CameraBackend.setLastCapture(actualLocation.toString())
            }
            onErrorOccurred: (error, errorString) =>
                infoBar.show("error", qsTr("Recording failed."), errorString, 8000)
        }
        audioInput: AudioInput {}
        videoOutput: preview
    }

    // ---- Preview ----------------------------------------------------------

    Item {
        id: stage
        anchors.fill: parent

        VideoOutput {
            id: preview
            anchors.fill: parent
            fillMode: CameraBackend.cropPreview ? VideoOutput.PreserveAspectCrop : VideoOutput.PreserveAspectFit
            visible: window.hasCamera && !window.cameraFailed
        }

        GridOverlay {
            // Only the visible part of the picture (contentRect may exceed the window in crop mode)
            x: Math.max(0, preview.contentRect.x)
            y: Math.max(0, preview.contentRect.y)
            width: Math.min(stage.width, preview.contentRect.x + preview.contentRect.width) - x
            height: Math.min(stage.height, preview.contentRect.y + preview.contentRect.height) - y
            mode: preview.visible ? CameraBackend.gridMode : 0
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton
            onDoubleClicked: CameraBackend.cropPreview = !CameraBackend.cropPreview
        }

        // Mode switch cross-fade
        Rectangle {
            id: modeVeil
            anchors.fill: parent
            color: "black"
            opacity: 0
        }
        SequentialAnimation {
            id: modeFade
            NumberAnimation { target: modeVeil; property: "opacity"; to: 0.6; duration: 110; easing.type: Easing.OutCubic }
            NumberAnimation { target: modeVeil; property: "opacity"; to: 0; duration: Theme.durationSlow; easing.type: Easing.OutCubic }
        }

        // Mode name toast shown during the cross-fade
        Rectangle {
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: -Theme.railWidth / 2
            width: modeLabel.implicitWidth + 32
            height: 36
            radius: 18
            color: Theme.rail
            opacity: modeVeil.opacity > 0 ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.durationNormal } }
            Text {
                id: modeLabel
                anchors.centerIn: parent
                text: window.videoMode ? qsTr("Video") : qsTr("Photo")
                color: Theme.textPrimary
                font.pixelSize: Theme.fontBody
                font.weight: Font.DemiBold
            }
        }

        // White flash on photo capture
        Rectangle {
            id: flashRect
            anchors.fill: parent
            color: "white"
            opacity: 0
        }
        SequentialAnimation {
            id: flash
            NumberAnimation { target: flashRect; property: "opacity"; to: 0.85; duration: 40 }
            NumberAnimation { target: flashRect; property: "opacity"; to: 0; duration: 260; easing.type: Easing.OutCubic }
        }

        CountdownOverlay {
            id: countdownOverlay
            anchors.fill: parent
            anchors.rightMargin: Theme.railWidth
            active: window.counting
        }

        NoCameraPlaceholder {
            anchors.fill: parent
            anchors.rightMargin: Theme.railWidth
            visible: !window.hasCamera || window.cameraFailed
            title: window.hasCamera ? qsTr("Can't start your camera") : qsTr("We can't find your camera")
            showRetry: window.hasCamera
            onRetryClicked: window.retryCamera()
        }
    }

    Timer {
        id: countdownTimer
        interval: 1000
        repeat: true
        onTriggered: {
            if (countdownOverlay.remaining <= 1) {
                stop()
                window.captureNow()
            } else {
                countdownOverlay.remaining -= 1
            }
        }
    }

    // ---- Overlays ---------------------------------------------------------

    // Top-left overlay bar: settings, self-timer, grid, brightness
    Rectangle {
        id: topBar
        x: 12
        y: 12
        height: 44
        width: topRow.implicitWidth + 8
        radius: 22
        color: Theme.rail
        border.color: Theme.stroke

        Row {
            id: topRow
            anchors.centerIn: parent
            spacing: 2

            RoundIconButton {
                iconName: "settings"
                toolTipText: qsTr("Settings (Ctrl+,)")
                onClicked: settings.opened ? settings.close() : settings.open()
            }

            RoundIconButton {
                id: timerButton
                iconName: "timer"
                highlighted: CameraBackend.selfTimer > 0
                toolTipText: CameraBackend.selfTimer > 0
                             ? qsTr("Self-timer: %1 s").arg(CameraBackend.selfTimer) : qsTr("Self-timer: off")
                enabled: !window.counting && !window.recording
                onClicked: window.cycleTimer()

                Rectangle {
                    visible: CameraBackend.selfTimer > 0
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.rightMargin: 1
                    anchors.topMargin: 2
                    width: Math.max(16, badge.implicitWidth + 6)
                    height: 16
                    radius: 8
                    color: Theme.accent
                    Text {
                        id: badge
                        anchors.centerIn: parent
                        text: CameraBackend.selfTimer
                        color: Theme.textOnAccent
                        font.pixelSize: 10
                        font.weight: Font.Bold
                    }
                }
            }

            RoundIconButton {
                iconName: "grid"
                highlighted: CameraBackend.gridMode !== 0
                toolTipText: [qsTr("Framing grid: off"), qsTr("Framing grid: rule of thirds"),
                              qsTr("Framing grid: square"), qsTr("Framing grid: crosshair")][CameraBackend.gridMode]
                onClicked: CameraBackend.gridMode = (CameraBackend.gridMode + 1) % 4
            }

            RoundIconButton {
                id: brightnessButton
                iconName: "brightness"
                highlighted: brightnessPopup.opened || camera.exposureCompensation !== 0
                toolTipText: qsTr("Brightness")
                enabled: window.hasCamera
                onClicked: brightnessPopup.opened ? brightnessPopup.close() : brightnessPopup.open()

                BrightnessPopup {
                    id: brightnessPopup
                    x: (brightnessButton.width - width) / 2
                    y: brightnessButton.height + 14
                    value: camera.exposureCompensation
                    supported: (camera.supportedFeatures & Camera.ExposureCompensation) !== 0
                    onMoved: (v) => camera.exposureCompensation = v
                }
            }
        }
    }

    // Recording indicator pill (top centre)
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -Theme.railWidth / 2
        y: 16
        width: recRow.implicitWidth + 24
        height: 32
        radius: 16
        color: Theme.rail
        border.color: Theme.stroke
        visible: opacity > 0
        opacity: window.recording && !infoBar.open ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durationNormal } }

        Row {
            id: recRow
            anchors.centerIn: parent
            spacing: 8
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 10
                height: 10
                radius: 5
                color: Theme.recording
                SequentialAnimation on opacity {
                    running: window.recording
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.25; duration: 600; easing.type: Easing.InOutQuad }
                    NumberAnimation { to: 1.0; duration: 600; easing.type: Easing.InOutQuad }
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: CameraBackend.formatDuration(recorder.duration)
                color: Theme.textPrimary
                font.pixelSize: Theme.fontBody
                font.features: { "tnum": 1 }
            }
        }
    }

    InfoBar {
        id: infoBar
        x: topBar.x + topBar.width + 12
        y: 12
        width: Math.min(560, window.width - x - Theme.railWidth - 12)
    }

    ControlRail {
        id: rail
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        backdropSource: preview.visible ? preview : null
        showSwitchCamera: window.cameras.length > 1
        mode: CameraBackend.mode
        recording: window.recording
        counting: window.counting
        shutterEnabled: window.hasCamera && !window.cameraFailed
        recordingTime: CameraBackend.formatDuration(recorder.duration)
        hasCapture: CameraBackend.hasLastCapture
        thumbnailIsVideo: CameraBackend.lastCaptureIsVideo
        thumbnailSource: CameraBackend.lastCaptureIsVideo ? window.videoThumbnail : CameraBackend.lastCaptureUrl

        onShutterClicked: window.shutter()
        onSwitchCameraClicked: window.switchCamera()
        onModeRequested: (m) => { if (!window.recording) CameraBackend.mode = m }
        onThumbnailClicked: CameraBackend.openLastCapture()
    }

    SettingsFlyout {
        id: settings
        cameraModel: window.cameraModel
        cameraIndex: window.cameraIndex
        photoResolutions: window.photoResolutions
        photoResolutionIndex: window.photoResolutionIndex
        videoResolutions: window.videoResolutions
        videoResolutionIndex: window.videoResolutionIndex
        frameRates: window.frameRates
        frameRateIndex: window.frameRateIndex
        recording: window.recording
    }

    // ---- Keyboard ---------------------------------------------------------

    Shortcut {
        sequences: ["Space", "Return", "Enter"]
        onActivated: window.shutter()
    }
    Shortcut {
        sequence: "Ctrl+,"
        onActivated: settings.opened ? settings.close() : settings.open()
    }
    Shortcut {
        sequence: "Esc"
        onActivated: {
            if (settings.opened)
                settings.close()
            else if (brightnessPopup.opened)
                brightnessPopup.close()
            else if (window.recording)
                recorder.stop()
            else if (window.counting)
                window.cancelCountdown()
            else if (infoBar.open)
                infoBar.hide()
        }
    }

    Component.onCompleted: formatTimer.restart()
}

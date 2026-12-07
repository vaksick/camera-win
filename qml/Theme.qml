pragma Singleton
import QtQuick

// Central design tokens modelled on the Windows 11 (Fluent) dark theme.
QtObject {
    readonly property color background: "#000000"
    readonly property color rail: Qt.rgba(0x20 / 255, 0x20 / 255, 0x20 / 255, 0.70)
    readonly property color surface: Qt.rgba(0x20 / 255, 0x20 / 255, 0x20 / 255, 0.96)
    readonly property color card: "#2B2B2B"
    readonly property color cardHover: "#323232"
    readonly property color stroke: Qt.rgba(1, 1, 1, 0.08)
    readonly property color strokeStrong: Qt.rgba(1, 1, 1, 0.16)
    readonly property color control: Qt.rgba(1, 1, 1, 0.06)
    readonly property color controlHover: Qt.rgba(1, 1, 1, 0.09)
    readonly property color controlPressed: Qt.rgba(1, 1, 1, 0.04)
    readonly property color subtleHover: Qt.rgba(1, 1, 1, 0.10)
    readonly property color subtlePressed: Qt.rgba(1, 1, 1, 0.06)

    readonly property color textPrimary: "#FFFFFF"
    readonly property color textSecondary: "#C5C5C5"
    readonly property color textDisabled: "#787878"

    readonly property color accent: "#4CC2FF"
    readonly property color accentHover: "#47B1E8"
    readonly property color accentPressed: "#42A1D2"
    readonly property color textOnAccent: "#000000"

    readonly property color recording: "#E5383B"

    // InfoBar severities (Windows 11 dark palette)
    readonly property color infoBackground: "#2B2B2B"
    readonly property color errorBackground: "#442726"
    readonly property color errorIcon: "#FF99A4"
    readonly property color warningBackground: "#433519"
    readonly property color warningIcon: "#FCE100"

    readonly property int radius: 8
    readonly property int controlRadius: 4
    readonly property int railWidth: 88

    readonly property int durationFast: 150
    readonly property int durationNormal: 200
    readonly property int durationSlow: 250

    readonly property int fontCaption: 12
    readonly property int fontBody: 14
    readonly property int fontSubtitle: 20

    function icon(name: string): string {
        return "qrc:/qt/qml/CameraApp/icons/" + name + ".svg"
    }
}

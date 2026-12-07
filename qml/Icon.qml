import QtQuick
import QtQuick.Controls.impl

// Tintable monochrome SVG icon from the bundled icon set.
IconImage {
    property string iconName
    width: 20
    height: 20
    sourceSize: Qt.size(width, height)
    source: iconName.length > 0 ? Theme.icon(iconName) : ""
    color: Theme.textPrimary
}

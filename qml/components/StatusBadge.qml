import QtQuick
import org.deepin.dtk 1.0 as D
import ".."

Rectangle {
    id: root

    property string text: ""
    property color fillColor: Theme.accentSoft
    property color textColor: Theme.accentForeground

    radius: Theme.radiusPill
    color: fillColor
    implicitHeight: 24
    implicitWidth: label.implicitWidth + 18

    D.Label {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: root.textColor
        font.pixelSize: Theme.captionSize
        font.bold: true
    }
}

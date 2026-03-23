import QtQuick
import ".."

Item {
    id: root

    property int iconSize: 20
    property color fillColor: Theme.accentBackground
    property color iconColor: Theme.inverseText

    implicitWidth: 40
    implicitHeight: 40

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: root.fillColor
    }

    SvgIcon {
        anchors.centerIn: parent
        width: root.iconSize
        height: root.iconSize
        source: "qrc:/qml/assets/icons/shield-check.svg"
        color: root.iconColor
    }
}

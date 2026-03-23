import QtQuick
import ".."

Item {
    id: root

    property url source: ""
    property url fallbackSource: ""
    property int iconSize: 26
    property int radius: 14
    property color backgroundColor: Theme.surfaceRaised
    property color fallbackColor: Theme.iconStrong

    implicitWidth: 42
    implicitHeight: 42

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.backgroundColor
    }

    Image {
        id: iconImage

        anchors.centerIn: parent
        width: root.iconSize
        height: root.iconSize
        source: root.source
        sourceSize.width: Math.max(32, width * 2)
        sourceSize.height: Math.max(32, height * 2)
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        smooth: true
        mipmap: true
        visible: status === Image.Ready
    }

    SvgIcon {
        visible: !iconImage.visible && root.fallbackSource.toString().length > 0
        anchors.centerIn: parent
        width: Math.min(root.iconSize, 20)
        height: Math.min(root.iconSize, 20)
        source: root.fallbackSource
        color: root.fallbackColor
    }
}

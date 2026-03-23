import QtQuick
import Qt5Compat.GraphicalEffects
import ".."

Item {
    id: root

    property url source: ""
    property color color: Theme.iconNormal

    implicitWidth: 16
    implicitHeight: 16

    Image {
        id: iconImage
        anchors.fill: parent
        source: root.source
        sourceSize.width: Math.max(16, width * 2)
        sourceSize.height: Math.max(16, height * 2)
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
        visible: false
    }

    ColorOverlay {
        anchors.fill: parent
        source: iconImage
        color: root.color
    }
}

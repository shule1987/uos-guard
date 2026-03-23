import QtQuick
import ".."

Rectangle {
    id: root

    default property alias contentData: contentColumn.data
    property alias overlayData: overlayHost.data

    property int padding: Theme.spacingL
    property int spacing: Theme.spacingL
    property color fillColor: Theme.cardBg
    property color outlineColor: Theme.border
    property int outlineWidth: 1

    color: fillColor
    radius: Theme.radiusMd
    border.color: outlineColor
    border.width: outlineWidth
    implicitWidth: 320
    implicitHeight: Math.max(0, contentColumn.implicitHeight) + padding * 2

    Item {
        id: overlayHost
        anchors.fill: parent
        z: 2
    }

    Column {
        id: contentColumn
        x: root.padding
        y: root.padding
        width: Math.max(0, root.width - root.padding * 2)
        spacing: root.spacing
        z: 1
    }
}

import QtQuick
import org.deepin.dtk 1.0 as D
import ".."

Item {
    id: root

    default property alias contentData: contentColumn.data

    property int maxContentWidth: 1140
    property int sidePadding: Theme.spacingXL
    property int verticalPadding: Theme.spacingXL
    property alias scrollView: scrollView

    Rectangle {
        anchors.fill: parent
        color: Theme.panelBg
    }

    D.ScrollView {
        id: scrollView
        anchors.fill: parent
        clip: true

        contentWidth: availableWidth
        contentHeight: contentRoot.implicitHeight

        Item {
            id: contentRoot
            width: scrollView.availableWidth
            implicitHeight: contentColumn.implicitHeight + root.verticalPadding * 2

            Column {
                id: contentColumn
                width: Math.min(root.maxContentWidth, Math.max(320, contentRoot.width - root.sidePadding * 2))
                x: Math.round((contentRoot.width - width) / 2)
                y: root.verticalPadding
                spacing: Theme.spacingL
            }
        }
    }
}

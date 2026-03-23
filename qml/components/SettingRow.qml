import QtQuick
import QtQuick.Layouts
import org.deepin.dtk 1.0 as D
import ".."

Item {
    id: root

    default property alias controlData: controlSlot.data

    property Component leading
    property string title: ""
    property string description: ""
    property int leadingWidth: 0
    property int controlWidth: 220
    property bool showDivider: true

    implicitWidth: 800
    implicitHeight: Math.max(72, rowLayout.implicitHeight + 20)

    RowLayout {
        id: rowLayout
        anchors.fill: parent
        spacing: Theme.spacingM

        Item {
            visible: root.leading !== null && root.leadingWidth > 0
            Layout.preferredWidth: visible ? root.leadingWidth : 0
            Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
            implicitHeight: leadingLoader.implicitHeight

            Loader {
                id: leadingLoader
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                sourceComponent: root.leading
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingXS

            D.Label {
                text: root.title
                font.pixelSize: Theme.labelSize
                font.bold: true
                color: Theme.textPrimary
            }

            D.Label {
                visible: text.length > 0
                Layout.fillWidth: true
                text: root.description
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
                font.pixelSize: Theme.captionSize + 1
                color: Theme.textSecondary
            }
        }

        Item {
            Layout.preferredWidth: root.controlWidth
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            implicitHeight: controlSlot.childrenRect.height

            Item {
                id: controlSlot
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: childrenRect.width
                height: childrenRect.height
            }
        }
    }

    Rectangle {
        visible: root.showDivider
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 1
        color: Theme.divider
    }
}

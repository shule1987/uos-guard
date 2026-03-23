import QtQuick
import QtQuick.Layouts
import org.deepin.dtk 1.0 as D
import ".."

Item {
    id: root

    default property alias actionData: actionRow.data

    property string title: ""
    property string subtitle: ""

    implicitHeight: Math.max(identityRow.implicitHeight, actionRow.implicitHeight)

    RowLayout {
        id: headerRow
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacingL

        RowLayout {
            id: identityRow
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 0

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: Theme.spacingXS

                D.Label {
                    text: root.title
                    font.pixelSize: Theme.sectionTitleSize + 2
                    font.weight: Font.Normal
                    color: Theme.textStrong
                }

                D.Label {
                    visible: text.length > 0
                    text: root.subtitle
                    font.pixelSize: Theme.captionSize + 2
                    color: Theme.textSecondary
                }
            }
        }

        RowLayout {
            id: actionRow
            spacing: Theme.spacingM
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
        }
    }
}

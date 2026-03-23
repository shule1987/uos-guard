import QtQuick
import QtQuick.Layouts
import org.deepin.dtk 1.0 as D
import ".."

Rectangle {
    id: root

    property url iconSource: ""
    property color iconTint: Theme.accentBackground
    property string title: ""
    property string description: ""
    property string actionText: ""

    signal actionTriggered()

    radius: Theme.radiusMd
    color: Theme.surfaceRaised
    border.color: Theme.border
    implicitHeight: contentColumn.implicitHeight + Theme.spacingM * 2

    ColumnLayout {
        id: contentColumn

        anchors.fill: parent
        anchors.margins: Theme.spacingM
        spacing: Theme.spacingM

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingM

            Rectangle {
                Layout.preferredWidth: 34
                Layout.preferredHeight: 34
                radius: 12
                color: Theme.accentSoft

                SvgIcon {
                    anchors.centerIn: parent
                    width: 16
                    height: 16
                    source: root.iconSource
                    color: root.iconTint
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingXS

                D.Label {
                    Layout.fillWidth: true
                    text: root.title
                    color: Theme.textStrong
                    font.pixelSize: Theme.labelSize
                }

                D.Label {
                    visible: text.length > 0
                    Layout.fillWidth: true
                    text: root.description
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    color: Theme.textSecondary
                    font.pixelSize: Theme.captionSize + 1
                }
            }
        }

        D.Button {
            visible: text.length > 0
            Layout.fillWidth: true
            Layout.maximumWidth: contentColumn.width
            text: root.actionText
            onClicked: root.actionTriggered()
        }
    }
}

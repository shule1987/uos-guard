import QtQuick
import QtQuick.Layouts
import org.deepin.dtk 1.0 as D
import ".."

SectionCard {
    id: root

    property url iconSource: ""
    property color iconFillColor: Theme.accentBackground
    property color iconColor: Theme.inverseText
    property string title: ""
    property string subtitle: ""
    property string valueText: ""
    property real progress: 0
    property bool clickable: false
    property bool hovered: false

    signal clicked()

    fillColor: hovered && clickable ? Theme.surfaceHover : Theme.cardBg
    implicitHeight: 128

    overlayData: MouseArea {
        anchors.fill: parent
        enabled: root.clickable
        hoverEnabled: true
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onEntered: root.hovered = true
        onExited: root.hovered = false
        onClicked: root.clicked()
    }

    ColumnLayout {
        width: parent.width
        spacing: Theme.spacingM

        RowLayout {
            width: parent.width
            spacing: Theme.spacingM

            Rectangle {
                width: 36
                height: 36
                radius: 12
                color: root.iconFillColor

                SvgIcon {
                    anchors.centerIn: parent
                    width: 18
                    height: 18
                    source: root.iconSource
                    color: root.iconColor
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
                    Layout.fillWidth: true
                    text: root.subtitle
                    elide: Text.ElideRight
                    color: Theme.textSecondary
                    font.pixelSize: Theme.captionSize + 1
                }
            }

            MetricValueLabel {
                valueText: root.valueText
                valueSize: 28
                textColor: Theme.textStrong
            }
        }

        D.ProgressBar {
            Layout.fillWidth: true
            Layout.preferredHeight: 12
            Layout.maximumHeight: 12
            value: Math.max(0, Math.min(1, root.progress))
        }
    }
}

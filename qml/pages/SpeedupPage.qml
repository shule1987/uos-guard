import QtQuick
import QtQuick.Layouts
import org.deepin.dtk 1.0 as D
import ".."
import "../components"

Item {
    id: root

    ContentPage {
        anchors.fill: parent

        PageHeader {
            width: parent.width
            title: "系统加速"
            subtitle: "优化启动项和服务，释放系统内存"

            actionData: [
                D.RecommandButton {
                    text: AppStore.speedBoostRunning ? "加速中..." : "一键加速"
                    enabled: !AppStore.speedBoostRunning
                    onClicked: AppStore.startSpeedBoost()
                }
            ]
        }

        SectionCard {
            width: parent.width
            spacing: Theme.spacingL

            RowLayout {
                width: parent.width
                spacing: Theme.spacingXL

                CircularScore {
                    Layout.preferredWidth: 220
                    Layout.preferredHeight: 220
                    value: AppStore.effectiveMemoryUsage
                    tone: Theme.metricColor(AppStore.effectiveMemoryUsage)
                    primaryText: Math.round(AppStore.effectiveMemoryUsage) + "%"
                    secondaryText: "内存占用"
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spacingM

                    RowLayout {
                        spacing: Theme.spacingM

                        D.Label {
                            text: "已用"
                            font.pixelSize: Theme.labelSize
                            color: Theme.textSecondary
                        }

                        MetricValueLabel {
                            valueText: SystemBackend.memoryUsedText
                            valueSize: Theme.sectionTitleSize
                            textColor: Theme.textStrong
                        }
                    }

                    D.Label {
                        text: "空闲 " + SystemBackend.memoryFreeText + " / 总量 " + SystemBackend.memoryTotalText
                        color: Theme.textSecondary
                        font.pixelSize: Theme.labelSize
                    }

                    D.Label {
                        text: AppStore.speedBoostRunning ? "正在执行一键加速，请稍候..." : "调整启动项和执行内存回收后，可缓解系统卡顿。"
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                        color: Theme.textSecondary
                        font.pixelSize: Theme.labelSize
                    }
                }
            }
        }

        SectionCard {
            width: parent.width
            padding: 10
            Column {
                id: startupSection
                width: parent.width
                spacing: Theme.spacingM

                D.Label {
                    width: parent.width
                    text: "开机启动项与服务管理"
                    font.pixelSize: Theme.sectionTitleSize
                    font.weight: Font.Normal
                    color: Theme.textStrong
                }

                Column {
                    width: parent.width
                    spacing: Theme.spacingS

                    Repeater {
                        model: AppStore.startupItemsModel

                        Rectangle {
                            required property int index
                            property var startupEntry: AppStore.startupItemsModel.get(index)

                            width: parent.width
                            radius: Theme.radiusSm
                            color: Theme.surface
                            implicitHeight: startupRow.implicitHeight + Theme.spacingM * 2

                            RowLayout {
                                id: startupRow

                                anchors.fill: parent
                                anchors.margins: Theme.spacingM
                                spacing: Theme.spacingM

                                Rectangle {
                                    Layout.alignment: Qt.AlignVCenter
                                    width: 40
                                    height: 40
                                    radius: 12
                                    color: Theme.navItemIconBg

                                    SvgIcon {
                                        anchors.centerIn: parent
                                        width: 18
                                        height: 18
                                        source: startupEntry.iconSource
                                        color: Theme.iconNormal
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.alignment: Qt.AlignVCenter
                                    spacing: Theme.spacingXS

                                    D.Label {
                                        Layout.fillWidth: true
                                        text: startupEntry.title
                                        color: Theme.textStrong
                                        font.pixelSize: Theme.labelSize
                                        font.weight: Font.Medium
                                        elide: Text.ElideRight
                                    }

                                    D.Label {
                                        Layout.fillWidth: true
                                        text: startupEntry.description
                                        color: Theme.textSecondary
                                        font.pixelSize: Theme.captionSize + 1
                                        elide: Text.ElideRight
                                    }
                                }

                                Item {
                                    id: controlColumn

                                    Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                                    implicitWidth: controlRow.implicitWidth
                                    implicitHeight: controlRow.implicitHeight

                                    RowLayout {
                                        id: controlRow

                                        anchors.centerIn: parent
                                        spacing: Theme.spacingS

                                        StatusBadge {
                                            visible: startupEntry.critical
                                            text: "系统关键"
                                            fillColor: Theme.dangerSoft
                                            textColor: Theme.danger
                                        }

                                        D.Label {
                                            text: startupEntry.enabled ? "已启用" : "已禁用"
                                            color: startupEntry.critical ? Theme.danger : (startupEntry.enabled ? Theme.success : Theme.textSecondary)
                                            font.pixelSize: Theme.captionSize + 1
                                        }

                                        D.Switch {
                                            checked: startupEntry.enabled
                                            enabled: !startupEntry.critical
                                            onClicked: AppStore.toggleStartupItem(index)
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                visible: index < AppStore.startupItemsModel.count - 1
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                height: 1
                                color: Theme.divider
                            }
                        }
                    }
                }
            }
        }
    }
}

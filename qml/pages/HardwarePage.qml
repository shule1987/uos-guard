import QtQuick
import QtQuick.Layouts
import org.deepin.dtk 1.0 as D
import ".."
import "../components"

Item {
    id: root

    function exportReport() {
        var reportPath = SystemBackend.exportHardwareReport()
        if (reportPath.length > 0)
            AppStore.toastRequested("报告已导出至 " + reportPath, "checked", 4000)
        else
            AppStore.toastRequested("报告导出失败，请检查写入权限", "dialog-error", 4000)
    }

    ContentPage {
        anchors.fill: parent
        maxContentWidth: 1180

        PageHeader {
            width: parent.width
            title: "硬件信息"
            subtitle: "查看系统硬件规格与实时状态"

            actionData: [
                D.RecommandButton {
                    text: "导出报告"
                    onClicked: root.exportReport()
                }
            ]
        }

        GridLayout {
            width: parent.width
            columns: width >= 1080 ? 4 : (width >= 760 ? 2 : 1)
            columnSpacing: Theme.spacingL
            rowSpacing: Theme.spacingL

            Repeater {
                model: [
                    { iconSource: "qrc:/qml/assets/icons/cpu.svg", color: Theme.accentBackground, title: "处理器", value: SystemBackend.cpuModel, extra: SystemBackend.cpuCores + " 核" },
                    { iconSource: "qrc:/qml/assets/icons/apps.svg", color: Theme.warning, title: "内存", value: SystemBackend.memoryTotalText, extra: "已用 " + SystemBackend.memoryUsedText },
                    { iconSource: "qrc:/qml/assets/icons/hard-drive.svg", color: Theme.storageColor(SystemBackend.storageFreePercent), title: "存储", value: SystemBackend.storageTotalText, extra: "健康度 " + SystemBackend.storageHealth },
                    { iconSource: "qrc:/qml/assets/icons/activity.svg", color: Theme.success, title: "显卡", value: SystemBackend.gpuModel, extra: "实时监控已启用" }
                ]

                SectionCard {
                    required property var modelData

                    Layout.fillWidth: true
                    implicitHeight: 124
                    outlineColor: AppStore.hardwareFocusSection.length > 0 && (
                                      (AppStore.hardwareFocusSection === "cpu" && modelData.title === "处理器")
                                      || (AppStore.hardwareFocusSection === "memory" && modelData.title === "内存")) ? Theme.accentBackground : Theme.border
                    outlineWidth: AppStore.hardwareFocusSection.length > 0 && (
                                      (AppStore.hardwareFocusSection === "cpu" && modelData.title === "处理器")
                                      || (AppStore.hardwareFocusSection === "memory" && modelData.title === "内存")) ? 2 : 1

                    RowLayout {
                        width: parent.width
                        spacing: Theme.spacingM

                        Rectangle {
                            width: 40
                            height: 40
                            radius: 14
                            color: modelData.color

                            SvgIcon {
                                anchors.centerIn: parent
                                width: 18
                                height: 18
                                source: modelData.iconSource
                                color: Theme.inverseText
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: Theme.spacingXS

                            D.Label {
                                text: modelData.title
                                font.pixelSize: Theme.labelSize
                                font.bold: true
                                color: Theme.textStrong
                            }

                            D.Label {
                                Layout.fillWidth: true
                                text: modelData.value
                                elide: Text.ElideRight
                                color: Theme.textPrimary
                            }

                            D.Label {
                                Layout.fillWidth: true
                                text: modelData.extra
                                elide: Text.ElideRight
                                color: Theme.textSecondary
                                font.pixelSize: Theme.captionSize + 1
                            }
                        }
                    }
                }
            }
        }

        PerformanceChart {
            width: parent.width
            cpuSeries: AppStore.cpuHistory
            memorySeries: AppStore.memoryHistory
        }

        SectionCard {
            width: parent.width
            Item {
                width: parent.width
                implicitHeight: detailSection.implicitHeight

                Column {
                    id: detailSection
                    width: parent.width
                    spacing: Theme.spacingL

                    D.Label {
                        width: parent.width
                        text: "详细规格"
                        font.pixelSize: Theme.sectionTitleSize
                        font.weight: Font.Normal
                        color: Theme.textStrong
                    }

                    GridLayout {
                        width: parent.width
                        columns: 2
                        columnSpacing: Theme.spacingXL
                        rowSpacing: Theme.spacingM

                        Repeater {
                            model: [
                                { label: "主板型号", value: SystemBackend.motherboardModel },
                                { label: "BIOS 版本", value: SystemBackend.biosVersion },
                                { label: "网卡信息", value: SystemBackend.networkCardInfo },
                                { label: "声卡信息", value: SystemBackend.soundCardInfo }
                            ]

                            Rectangle {
                                required property var modelData

                                Layout.fillWidth: true
                                implicitHeight: 74
                                radius: Theme.radiusSm
                                color: Theme.surfaceRaised

                                Column {
                                    anchors.fill: parent
                                    anchors.leftMargin: Theme.spacingM
                                    anchors.rightMargin: Theme.spacingM
                                    anchors.topMargin: Theme.spacingM
                                    spacing: Theme.spacingXS

                                    D.Label {
                                        text: modelData.label
                                        font.pixelSize: Theme.captionSize + 1
                                        color: Theme.textMuted
                                    }

                                    D.Label {
                                        width: parent.width
                                        text: modelData.value
                                        wrapMode: Text.WordWrap
                                        maximumLineCount: 2
                                        elide: Text.ElideRight
                                        color: Theme.textPrimary
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

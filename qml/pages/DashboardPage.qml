import QtQuick
import QtQuick.Layouts
import org.deepin.dtk 1.0 as D
import ".."
import "../components"

Item {
    id: root

    ContentPage {
        anchors.fill: parent
        maxContentWidth: 1180

        PageHeader {
            width: parent.width
            title: "系统概览"
            subtitle: "上次扫描时间: " + AppStore.lastScanTime

            actionData: [
                D.RecommandButton {
                    text: AppStore.optimizeRunning ? "优化中..." : AppStore.healthScore >= 100 ? "已优化" : "一键优化"
                    enabled: !AppStore.optimizeRunning && AppStore.healthScore < 100
                    onClicked: AppStore.startOptimize()
                }
            ]
        }

        GridLayout {
            id: overviewGrid

            width: parent.width
            columns: width >= 980 ? 2 : 1
            columnSpacing: Theme.spacingL
            rowSpacing: Theme.spacingL

            SectionCard {
                Layout.fillWidth: true
                Layout.preferredWidth: overviewGrid.columns === 1 ? overviewGrid.width : 410
                padding: 0
                spacing: 0

                Rectangle {
                    width: parent.width
                    implicitHeight: heroColumn.implicitHeight + Theme.spacingXL * 2
                    radius: Theme.radiusMd
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Theme.dashboardHeroStart }
                        GradientStop { position: 1.0; color: Theme.dashboardHeroEnd }
                    }

                    ColumnLayout {
                        id: heroColumn

                        anchors.fill: parent
                        anchors.margins: Theme.spacingXL
                        spacing: Theme.spacingM

                        Item {
                            Layout.fillWidth: true
                            implicitHeight: 228

                            CircularScore {
                                anchors.centerIn: parent
                                width: 228
                                height: 228
                                value: AppStore.healthScore
                                tone: Theme.scoreColor(AppStore.healthScore)
                                secondaryText: Theme.scoreLabel(AppStore.healthScore)
                            }
                        }

                        D.Label {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: "系统整体健康评分"
                            color: Theme.textStrong
                            font.pixelSize: Theme.labelSize
                            font.bold: true
                        }

                        D.Label {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: "建议优先处理安全风险和高占用资源"
                            color: Theme.textSecondary
                            font.pixelSize: Theme.labelSize
                        }

                        D.Label {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: SystemBackend.lastUpdated.length > 0 ? "最近刷新: " + SystemBackend.lastUpdated : ""
                            color: Theme.textMuted
                            font.pixelSize: Theme.captionSize + 1
                        }
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                spacing: Theme.spacingL

                MetricCard {
                    Layout.fillWidth: true
                    iconSource: "qrc:/qml/assets/icons/cpu.svg"
                    iconFillColor: Theme.accentBackground
                    title: "CPU 负载"
                    subtitle: SystemBackend.cpuModel
                    valueText: Math.round(SystemBackend.cpuUsage) + "%"
                    progress: SystemBackend.cpuUsage / 100
                    clickable: true
                    onClicked: AppStore.navigate("hardware", "cpu")
                }

                MetricCard {
                    Layout.fillWidth: true
                    iconSource: "qrc:/qml/assets/icons/apps.svg"
                    iconFillColor: Theme.warning
                    title: "内存占用"
                    subtitle: SystemBackend.memoryUsedText + " / " + SystemBackend.memoryTotalText
                    valueText: Math.round(AppStore.effectiveMemoryUsage) + "%"
                    progress: AppStore.effectiveMemoryUsage / 100
                    clickable: true
                    onClicked: AppStore.navigate("hardware", "memory")
                }

                MetricCard {
                    Layout.fillWidth: true
                    iconSource: "qrc:/qml/assets/icons/hard-drive.svg"
                    iconFillColor: Theme.storageColor(SystemBackend.storageFreePercent)
                    title: "存储空间"
                    subtitle: "剩余 " + SystemBackend.storageFreeText
                    valueText: Math.round(SystemBackend.storageUsedPercent) + "%"
                    progress: SystemBackend.storageUsedPercent / 100
                    clickable: true
                    onClicked: AppStore.navigate("junk")
                }
            }
        }

        SectionCard {
            width: parent.width
            Item {
                width: parent.width
                implicitHeight: notificationSection.implicitHeight

                Column {
                    id: notificationSection
                    width: parent.width
                    spacing: Theme.spacingL

                    RowLayout {
                        width: parent.width

                        D.Label {
                            text: "通知中心"
                            font.pixelSize: Theme.sectionTitleSize
                            font.weight: Font.Normal
                            color: Theme.textStrong
                            Layout.fillWidth: true
                        }

                        D.Button {
                            text: "清空通知"
                            enabled: AppStore.notificationsModel.count > 0
                            onClicked: AppStore.clearNotifications()
                        }
                    }

                    Loader {
                        width: parent.width
                        active: true
                        sourceComponent: AppStore.notificationsModel.count > 0 ? notificationList : emptyState
                    }
                }
            }
        }
    }

    Component {
        id: notificationList

        Column {
            width: parent.width
            spacing: Theme.spacingM

            Repeater {
                model: AppStore.notificationsModel

                Rectangle {
                    id: notificationCard

                    required property int index
                    property var entry: AppStore.notificationsModel.get(index)
                    property bool hovered: false

                    width: parent.width
                    height: 84
                    radius: Theme.radiusSm
                    color: hovered ? Theme.surfaceHover : Theme.surfaceRaised
                    border.color: Theme.border

                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: Theme.spacingL
                        anchors.rightMargin: Theme.spacingL
                        spacing: Theme.spacingM

                        Rectangle {
                            width: 10
                            height: 10
                            radius: 5
                            anchors.verticalCenter: parent.verticalCenter
                            color: entry.level === "warning" ? Theme.warning : Theme.accentBackground
                        }

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 90
                            spacing: Theme.spacingXS

                            D.Label {
                                text: entry.title
                                font.bold: true
                                color: Theme.textPrimary
                            }

                            D.Label {
                                width: parent.width
                                text: entry.description
                                elide: Text.ElideRight
                                color: Theme.textSecondary
                                font.pixelSize: Theme.captionSize + 1
                            }

                            D.Label {
                                text: entry.timeText
                                color: Theme.textMuted
                                font.pixelSize: Theme.captionSize
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: notificationCard.hovered = true
                        onExited: notificationCard.hovered = false
                        onClicked: AppStore.navigate(entry.pageKey)
                    }
                }
            }
        }
    }

    Component {
        id: emptyState

        Item {
            width: parent.width
            implicitHeight: 220

            Column {
                anchors.centerIn: parent
                width: parent.width
                spacing: Theme.spacingS

                D.Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: "暂无通知"
                    color: Theme.textSecondary
                    font.pixelSize: Theme.sectionTitleSize
                    font.weight: Font.Normal
                }

                D.Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: "当前没有需要处理的系统提醒"
                    color: Theme.textMuted
                    font.pixelSize: Theme.labelSize
                }
            }
        }
    }
}

import QtQuick
import QtQuick.Layouts
import org.deepin.dtk 1.0 as D
import ".."
import "../components"

Item {
    id: root

    function latencyColor(latency) {
        if (latency > 100)
            return Theme.danger
        if (latency >= 50)
            return Theme.warning
        return Theme.success
    }

    ContentPage {
        anchors.fill: parent
        maxContentWidth: 1180

        PageHeader {
            width: parent.width
            title: "网络工具"
            subtitle: "网络状态监控、测速与 DNS 优化"
        }

        GridLayout {
            id: summaryGrid

            width: parent.width
            columns: width < 980 ? 1 : 2
            columnSpacing: Theme.spacingL
            rowSpacing: Theme.spacingL

            SectionCard {
                Layout.fillWidth: true
                Layout.preferredWidth: summaryGrid.columns === 1 ? summaryGrid.width : 760
                implicitHeight: 288
                padding: 0
                spacing: 0

                Item {
                    width: parent.width
                    implicitHeight: 248

                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.radiusMd
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: Theme.networkHeroStart }
                            GradientStop { position: 1.0; color: Theme.networkHeroEnd }
                        }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Theme.spacingL
                        anchors.rightMargin: Theme.spacingL
                        anchors.topMargin: Theme.spacingL
                        anchors.bottomMargin: Theme.spacingL

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: Theme.spacingM

                            Row {
                                spacing: Theme.spacingM

                                Rectangle {
                                    width: 42
                                    height: 42
                                    radius: 14
                                    color: Theme.successSoft

                                    SvgIcon {
                                        anchors.centerIn: parent
                                        width: 20
                                        height: 20
                                        source: "qrc:/qml/assets/icons/network.svg"
                                        color: Theme.success
                                    }
                                }

                                Column {
                                    spacing: Theme.spacingXS

                                    D.Label {
                                        text: SystemBackend.networkConnected ? "已连接至 " + SystemBackend.networkName : "未检测到网络连接"
                                        font.pixelSize: Theme.sectionTitleSize
                                        font.weight: Font.Normal
                                        color: Theme.textStrong
                                    }

                                    StatusBadge {
                                        text: SystemBackend.networkConnected ? "网络畅通" : "网络断开"
                                        fillColor: SystemBackend.networkConnected ? Theme.successSoft : Theme.dangerSoft
                                        textColor: SystemBackend.networkConnected ? Theme.success : Theme.danger
                                    }
                                }
                            }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 2
                                columnSpacing: Theme.spacingL
                                rowSpacing: Theme.spacingM

                                Repeater {
                                    model: [
                                        { label: "内网 IP", value: SystemBackend.localIp },
                                        { label: "公网 IP", value: SystemBackend.publicIp },
                                        { label: "网关", value: SystemBackend.gateway },
                                        { label: "当前 DNS", value: SystemBackend.currentDns }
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

            SectionCard {
                Layout.fillWidth: summaryGrid.columns === 1
                Layout.preferredWidth: summaryGrid.columns === 1 ? summaryGrid.width : 320
                spacing: Theme.spacingL

                Item {
                    width: parent.width
                    implicitHeight: 200

                    CircularScore {
                        anchors.centerIn: parent
                        width: 200
                        height: 200
                        value: AppStore.speedTestRunning ? AppStore.speedTestProgress : Math.min(100, AppStore.finalDownloadSpeed / 5)
                        tone: Theme.success
                        primaryText: AppStore.speedTestRunning ? Math.round(AppStore.currentDownloadSpeed) + "M"
                                     : AppStore.finalDownloadSpeed > 0 ? AppStore.finalDownloadSpeed + "M" : "--"
                        secondaryText: "下载速度"
                    }
                }

                Item {
                    width: parent.width
                    implicitHeight: speedTestButton.implicitHeight

                    D.RecommandButton {
                        id: speedTestButton

                        width: 220
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: AppStore.speedTestRunning ? "测速中..." : (AppStore.finalDownloadSpeed > 0 ? "重新测速" : "开始测速")
                        enabled: SystemBackend.networkConnected && !AppStore.speedTestRunning
                        onClicked: AppStore.startSpeedTest()
                    }
                }

                D.Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: SystemBackend.networkConnected
                          ? (AppStore.finalUploadSpeed > 0 ? "上传 " + AppStore.finalUploadSpeed + " Mbps" : "点击开始测速")
                          : "网络断开时无法测速"
                    color: Theme.textSecondary
                    font.pixelSize: Theme.captionSize + 1
                }

                D.Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: AppStore.finalLatency > 0 ? "延迟 " + AppStore.finalLatency + " ms" : "等待开始测速"
                    color: Theme.textMuted
                    font.pixelSize: Theme.captionSize + 1
                }
            }
        }

        SectionCard {
            width: parent.width
            Column {
                width: parent.width
                spacing: Theme.spacingM

                D.Label {
                    width: parent.width
                    text: "DNS 优化建议"
                    font.pixelSize: Theme.sectionTitleSize
                    font.weight: Font.Normal
                    color: Theme.textStrong
                }

                Repeater {
                    model: AppStore.dnsModel

                    Rectangle {
                        required property int index
                        required property string provider
                        required property string primaryIp
                        required property int latency
                        required property bool active
                        required property bool recommended

                        width: parent.width
                        radius: Theme.radiusSm
                        color: dnsHover.containsMouse ? Theme.surfaceHover : Theme.surface
                        border.color: Theme.border
                        implicitHeight: dnsCardContent.implicitHeight + Theme.spacingM * 2

                        ColumnLayout {
                            id: dnsCardContent

                            anchors.fill: parent
                            anchors.margins: Theme.spacingM
                            spacing: Theme.spacingM

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Theme.spacingM

                                D.Label {
                                    Layout.fillWidth: true
                                    text: provider
                                    color: Theme.textStrong
                                    font.pixelSize: Theme.labelSize
                                    font.weight: Font.Medium
                                }

                                StatusBadge {
                                    visible: recommended
                                    text: "推荐"
                                    fillColor: Theme.successSoft
                                    textColor: Theme.success
                                }

                                MetricValueLabel {
                                    valueText: latency + " ms"
                                    valueSize: 18
                                    textColor: root.latencyColor(latency)
                                }
                            }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: width >= 720 ? 2 : 1
                                columnSpacing: Theme.spacingM
                                rowSpacing: Theme.spacingM

                                Repeater {
                                    model: [
                                        { label: "首选 IP", value: primaryIp }
                                    ]

                                    Rectangle {
                                        required property var modelData

                                        Layout.fillWidth: true
                                        radius: Theme.radiusSm
                                        color: Theme.surfaceRaised
                                        implicitHeight: infoColumn.implicitHeight + Theme.spacingM * 2

                                        Column {
                                            id: infoColumn

                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.top: parent.top
                                            anchors.margins: Theme.spacingM
                                            spacing: Theme.spacingXS

                                            D.Label {
                                                width: parent.width
                                                text: modelData.label
                                                color: Theme.textSecondary
                                                font.pixelSize: Theme.captionSize
                                            }

                                            D.Label {
                                                width: parent.width
                                                text: modelData.value
                                                color: Theme.textPrimary
                                                wrapMode: Text.WordWrap
                                                maximumLineCount: 2
                                                elide: Text.ElideRight
                                            }
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Theme.spacingM

                                D.Label {
                                    Layout.fillWidth: true
                                    text: active ? "当前 DNS 配置已经生效" : "可切换到该 DNS 提升域名解析体验"
                                    color: Theme.textSecondary
                                    font.pixelSize: Theme.captionSize + 1
                                    wrapMode: Text.WordWrap
                                    maximumLineCount: 2
                                    elide: Text.ElideRight
                                }

                                Loader {
                                    active: true
                                    sourceComponent: active ? currentAction : applyAction
                                }

                                Component {
                                    id: currentAction

                                    D.Button {
                                        text: "使用中"
                                        enabled: false
                                    }
                                }

                                Component {
                                    id: applyAction

                                    D.RecommandButton {
                                        text: "应用"
                                        onClicked: AppStore.applyDns(index)
                                    }
                                }
                            }
                        }

                        MouseArea {
                            id: dnsHover

                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.NoButton
                        }
                    }
                }
            }
        }
    }
}

import QtQuick
import QtQuick.Layouts
import org.deepin.dtk 1.0 as D
import org.deepin.dtk.style 1.0 as DS
import ".."
import "../components"

Item {
    id: root
    readonly property string dialogIconSource: "qrc:/qml/assets/icons/shield-check.svg"

    function iconForKey(itemKey) {
        if (itemKey === "malware")
            return "qrc:/qml/assets/icons/shield-check.svg"
        if (itemKey === "patch")
            return "qrc:/qml/assets/icons/bolt.svg"
        if (itemKey === "privacy")
            return "qrc:/qml/assets/icons/apps.svg"
        if (itemKey === "update")
            return "qrc:/qml/assets/icons/package.svg"
        return "qrc:/qml/assets/icons/activity.svg"
    }

    ContentPage {
        anchors.fill: parent
        maxContentWidth: 1180

        PageHeader {
            width: parent.width
            title: "安全检测"
            subtitle: "全面检测系统安全，修复漏洞与风险"

            actionData: [
                Loader {
                    active: true
                    sourceComponent: AppStore.securityRiskCount > 0 ? repairButton : scanButton
                }
            ]
        }

        SectionCard {
            width: parent.width

            RowLayout {
                width: parent.width
                spacing: Theme.spacingXL

                CircularScore {
                    Layout.preferredWidth: 220
                    Layout.preferredHeight: 220
                    value: AppStore.securityScanning || AppStore.securityRepairing ? AppStore.securityScanProgress : AppStore.securityScore
                    tone: Theme.scoreColor(AppStore.securityScore)
                    primaryText: AppStore.securityScore.toString()
                    secondaryText: "安全评分"
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spacingM

                    StatusBadge {
                        text: AppStore.securityRiskCount > 0 ? AppStore.securityRiskCount + " 个待处理风险" : "0 个待处理风险"
                        fillColor: AppStore.securityRiskCount > 0 ? Theme.warningSoft : Theme.successSoft
                        textColor: AppStore.securityRiskCount > 0 ? Theme.warning : Theme.success
                    }

                    D.Label {
                        text: AppStore.lastScanTime.length > 0 ? "上次检测时间: " + AppStore.lastScanTime : ""
                        color: Theme.textMuted
                        font.pixelSize: Theme.captionSize + 1
                    }

                    D.Label {
                        text: AppStore.securityRiskCount > 0
                              ? "建议尽快处理漏洞、授权或补丁相关风险项。"
                              : "病毒库、补丁、权限授权和防火墙自检均已通过。"
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                        color: Theme.textSecondary
                        font.pixelSize: Theme.labelSize
                    }

                    D.Label {
                        text: AppStore.securityScanning ? "正在执行全面检测..."
                              : AppStore.securityRepairing ? "正在执行一键修复..."
                              : "风险项覆盖病毒库状态、补丁缺失、权限授权和防火墙自检。"
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                        color: Theme.textMuted
                        font.pixelSize: Theme.captionSize + 1
                    }
                }
            }
        }

        GridLayout {
            width: parent.width
            columns: width >= 1080 ? 3 : (width >= 760 ? 2 : 1)
            columnSpacing: Theme.spacingL
            rowSpacing: Theme.spacingL

            Repeater {
                model: AppStore.securityItemsModel

                SectionCard {
                    id: securityCard
                    required property int index
                    property var securityEntry: AppStore.securityItemsModel.get(index)
                    readonly property bool hasRisk: securityEntry.riskCount > 0

                    Layout.fillWidth: true

                    ColumnLayout {
                        width: parent.width
                        spacing: Theme.spacingM

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.spacingM

                            Rectangle {
                                width: 56
                                height: 56
                                radius: 16
                                color: Theme.toneSoft(securityEntry.tone)
                                Layout.alignment: Qt.AlignTop

                                SvgIcon {
                                    anchors.centerIn: parent
                                    width: 24
                                    height: 24
                                    source: root.iconForKey(securityEntry.key)
                                    color: Theme.toneColor(securityEntry.tone)
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: Theme.spacingS

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: Theme.spacingM

                                    D.Label {
                                        Layout.fillWidth: true
                                        text: securityEntry.title
                                        font.pixelSize: Theme.labelSize
                                        font.weight: Font.Medium
                                        color: Theme.textStrong
                                        elide: Text.ElideRight
                                    }

                                    StatusBadge {
                                        visible: securityCard.hasRisk
                                        text: securityEntry.riskCount + " 个风险"
                                        fillColor: Theme.toneSoft(securityEntry.tone)
                                        textColor: Theme.toneColor(securityEntry.tone)
                                    }
                                }

                                D.Label {
                                    Layout.fillWidth: true
                                    text: securityEntry.description
                                    wrapMode: Text.WordWrap
                                    maximumLineCount: 2
                                    elide: Text.ElideRight
                                    color: Theme.textSecondary
                                    font.pixelSize: Theme.labelSize
                                }
                            }
                        }

                        Row {
                            id: actionsRow
                            width: parent.width
                            spacing: Theme.spacingM
                            readonly property real dualButtonWidth: Math.max(112, Math.floor((width - spacing) / 2))

                            D.Button {
                                width: securityCard.hasRisk ? actionsRow.dualButtonWidth : Math.min(148, actionsRow.width)
                                text: "查看详情"
                                onClicked: AppStore.openSecurityDetails(securityEntry.key)
                            }

                            Loader {
                                active: securityCard.hasRisk
                                width: active ? actionsRow.dualButtonWidth : 0
                                sourceComponent: repairAction
                            }
                        }
                    }

                    Component {
                        id: repairAction

                        D.WarningButton {
                            width: actionsRow.dualButtonWidth
                            text: securityEntry.actionText
                            onClicked: AppStore.repairSecurityItem(securityEntry.key)
                        }
                    }
                }
            }
        }
    }

    Component {
        id: scanButton

        D.RecommandButton {
            text: AppStore.securityScanning ? "检测中..." : "重新检测"
            enabled: !AppStore.securityScanning && !AppStore.securityRepairing
            onClicked: AppStore.startSecurityScan()
        }
    }

    Component {
        id: repairButton

        D.WarningButton {
            text: AppStore.securityRepairing ? "修复中..." : "一键修复 (" + AppStore.securityRiskCount + " 个风险)"
            enabled: !AppStore.securityScanning && !AppStore.securityRepairing
            onClicked: AppStore.repairAllSecurity()
        }
    }

    D.DialogWindow {
        id: detailsDialog

        modality: Qt.ApplicationModal
        title: "风险详情"
        icon: root.dialogIconSource
        minimumWidth: detailsLayout.implicitWidth + DS.Style.dialogWindow.contentHMargin * 2
        minimumHeight: detailsLayout.implicitHeight + DS.Style.dialogWindow.titleBarHeight
        maximumWidth: minimumWidth
        maximumHeight: minimumHeight

        ColumnLayout {
            id: detailsLayout

            spacing: Theme.spacingXS

            D.Label {
                Layout.preferredWidth: 520
                Layout.fillWidth: true
                Layout.margins: 10
                text: AppStore.selectedSecurityItemKey.length > 0 ? "当前项目: " + AppStore.selectedSecurityItemKey : ""
            }

            Loader {
                Layout.preferredWidth: 520
                Layout.fillWidth: true
                Layout.leftMargin: 10
                Layout.rightMargin: 10
                Layout.topMargin: 10
                active: true
                sourceComponent: AppStore.securityDetailsFor(AppStore.selectedSecurityItemKey).length > 0 ? riskList : safeState
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 20
                Layout.bottomMargin: 10
                spacing: 10

                Item {
                    Layout.fillWidth: true
                }

                D.Button {
                    Layout.maximumWidth: 200
                    text: "关闭"
                    onClicked: detailsDialog.close()
                }

                D.WarningButton {
                    visible: AppStore.securityDetailsFor(AppStore.selectedSecurityItemKey).length > 0
                    Layout.maximumWidth: 200
                    text: "确认处理"
                    onClicked: AppStore.repairSecurityItem(AppStore.selectedSecurityItemKey)
                }
            }
        }

        onVisibleChanged: {
            if (!visible)
                AppStore.securityDetailsVisible = false
        }
    }

    Component {
        id: riskList

        Column {
            width: 520
            spacing: 0

            Repeater {
                model: AppStore.securityDetailsFor(AppStore.selectedSecurityItemKey)

                SettingRow {
                    required property var modelData

                    width: parent.width
                    leadingWidth: 30
                    controlWidth: 96
                    title: modelData.text + (modelData.critical ? " · 系统关键" : "")
                    description: ""
                    showDivider: index < AppStore.securityDetailsFor(AppStore.selectedSecurityItemKey).length - 1
                    leading: Component {
                        D.CheckBox {
                            checked: modelData.checked
                            enabled: false
                        }
                    }
                }
            }
        }
    }

    Component {
        id: safeState

        Column {
            width: 520
            spacing: Theme.spacingS

            D.Label {
                width: parent.width
                text: "当前项目未发现需要处理的风险。"
                wrapMode: Text.WordWrap
            }

            D.Label {
                width: parent.width
                text: "可以直接关闭此对话框。"
                wrapMode: Text.WordWrap
            }
        }
    }

    Connections {
        target: AppStore

        function onSecurityDetailsVisibleChanged() {
            if (AppStore.securityDetailsVisible)
                detailsDialog.show()
            else
                detailsDialog.close()
        }
    }
}

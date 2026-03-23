import QtQuick
import QtQuick.Layouts
import org.deepin.dtk 1.0 as D
import org.deepin.dtk.style 1.0 as DS
import ".."
import "../components"

Item {
    id: root
    readonly property string dialogIconSource: "qrc:/qml/assets/icons/shield-check.svg"

    ContentPage {
        anchors.fill: parent

        PageHeader {
            width: parent.width
            title: "垃圾清理"
            subtitle: "深度扫描系统垃圾，释放磁盘空间"

            actionData: [
                D.RecommandButton {
                    text: AppStore.junkScanning ? "扫描中..." : "立即扫描"
                    enabled: !AppStore.junkScanning && !AppStore.junkCleaning
                    onClicked: AppStore.startJunkScan()
                }
            ]
        }

        Loader {
            width: parent.width
            active: true
            sourceComponent: AppStore.junkResultVisible ? resultView
                             : AppStore.junkCleaning ? cleaningView
                             : AppStore.junkScanning ? scanningView
                             : categoriesView
        }
    }

    D.WarningButton {
        visible: AppStore.junkScanComplete && !AppStore.junkCleaning && !AppStore.junkResultVisible
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: Theme.spacingXL
        anchors.bottomMargin: Theme.spacingXL
        text: AppStore.selectedJunkTotalGb() > 0 ? "立即清理 (" + AppStore.humanSizeGb(AppStore.selectedJunkTotalGb()) + ")" : "立即清理"
        enabled: AppStore.selectedJunkTotalGb() > 0
        onClicked: cleanConfirmDialog.show()
    }

    D.DialogWindow {
        id: cleanConfirmDialog

        modality: Qt.ApplicationModal
        title: "确认清理"
        icon: root.dialogIconSource
        minimumWidth: cleanConfirmLayout.implicitWidth + DS.Style.dialogWindow.contentHMargin * 2
        minimumHeight: cleanConfirmLayout.implicitHeight + DS.Style.dialogWindow.titleBarHeight
        maximumWidth: minimumWidth
        maximumHeight: minimumHeight

        ColumnLayout {
            id: cleanConfirmLayout

            spacing: Theme.spacingXS

            D.Label {
                Layout.preferredWidth: 380
                Layout.fillWidth: true
                Layout.margins: 10
                text: "您即将清理选中的垃圾文件，共计 " + AppStore.humanSizeGb(AppStore.selectedJunkTotalGb())
                wrapMode: Text.WordWrap
            }

            D.Label {
                visible: AppStore.junkCategoriesModel.get(2).selected
                Layout.fillWidth: true
                Layout.leftMargin: 10
                Layout.rightMargin: 10
                Layout.topMargin: 10
                text: "警告：清理浏览器数据会导致需要重新登录部分网站。"
                wrapMode: Text.WordWrap
                color: Theme.danger
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 20
                Layout.bottomMargin: 10
                spacing: 10

                D.Button {
                    Layout.fillWidth: true
                    Layout.maximumWidth: 200
                    text: "取消"
                    onClicked: cleanConfirmDialog.close()
                }

                D.WarningButton {
                    Layout.fillWidth: true
                    Layout.maximumWidth: 200
                    text: "立即清理"

                    onClicked: {
                        AppStore.startJunkCleanup()
                        cleanConfirmDialog.close()
                    }
                }
            }
        }
    }

    Component {
        id: scanningView

        SectionCard {
            width: parent.width
            implicitHeight: 220

            Item {
                width: parent.width
                implicitHeight: 180

                Column {
                    anchors.centerIn: parent
                    width: Math.min(parent.width, 420)
                    spacing: Theme.spacingL

                    D.Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: "正在深度扫描系统..."
                        font.pixelSize: Theme.sectionTitleSize
                        font.weight: Font.Normal
                        color: Theme.textStrong
                    }

                    D.ProgressBar {
                        width: parent.width
                        height: 12
                        value: AppStore.junkScanProgress / 100
                    }

                    D.Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: AppStore.junkScanProgress + "%"
                        color: Theme.textSecondary
                    }
                }
            }
        }
    }

    Component {
        id: cleaningView

        SectionCard {
            width: parent.width
            implicitHeight: 220

            Item {
                width: parent.width
                implicitHeight: 180

                Column {
                    anchors.centerIn: parent
                    width: Math.min(parent.width, 420)
                    spacing: Theme.spacingL

                    D.Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: "正在清理选中的垃圾文件..."
                        font.pixelSize: Theme.sectionTitleSize
                        font.weight: Font.Normal
                        color: Theme.textStrong
                    }

                    D.ProgressBar {
                        width: parent.width
                        height: 12
                        value: AppStore.junkCleaningProgress / 100
                    }

                    D.Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: AppStore.junkCleaningProgress + "%"
                        color: Theme.textSecondary
                    }
                }
            }
        }
    }

    Component {
        id: categoriesView

        SectionCard {
            width: parent.width
            padding: 10
            Item {
                width: parent.width
                implicitHeight: categorySection.implicitHeight

                Column {
                    id: categorySection
                    width: parent.width
                    spacing: Theme.spacingM

                    D.Label {
                        width: parent.width
                        text: AppStore.junkScanComplete ? "可清理分类" : "点击“立即扫描”生成分类结果"
                        font.pixelSize: Theme.sectionTitleSize
                        font.weight: Font.Normal
                        color: Theme.textStrong
                    }

                    Column {
                        width: parent.width
                        spacing: 0

                        Repeater {
                            model: AppStore.junkCategoriesModel

                            SettingRow {
                                required property int index
                                property var junkEntry: AppStore.junkCategoriesModel.get(index)

                                width: parent.width
                                leadingWidth: 32
                                controlWidth: 180
                                title: junkEntry.title
                                description: junkEntry.description
                                showDivider: index < AppStore.junkCategoriesModel.count - 1
                                leading: Component {
                                    D.CheckBox {
                                        checked: junkEntry.selected
                                        enabled: AppStore.junkScanComplete
                                        onClicked: AppStore.toggleJunkSelection(index)
                                    }
                                }

                                Row {
                                    spacing: Theme.spacingS

                                    StatusBadge {
                                        visible: junkEntry.risk
                                        text: "风险项"
                                        fillColor: Theme.warningSoft
                                        textColor: Theme.warning
                                    }

                                    MetricValueLabel {
                                        anchors.verticalCenter: parent.verticalCenter
                                        valueText: junkEntry.sizeText
                                        valueSize: 20
                                        textColor: Theme.textStrong
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Component {
        id: resultView

        SectionCard {
            width: parent.width
            implicitHeight: 380

            Item {
                width: parent.width
                implicitHeight: 300

                Column {
                    anchors.centerIn: parent
                    width: parent.width
                    spacing: Theme.spacingL

                    Item {
                        width: parent.width
                        implicitHeight: 88

                        Rectangle {
                            width: 88
                            height: 88
                            radius: 30
                            color: Theme.successSoft
                            anchors.horizontalCenter: parent.horizontalCenter

                            SvgIcon {
                                anchors.centerIn: parent
                                width: 36
                                height: 36
                                source: "qrc:/qml/assets/icons/shield-check.svg"
                                color: Theme.success
                            }
                        }
                    }

                    D.Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: "清理完成"
                        font.pixelSize: 32
                        font.weight: Font.Normal
                        color: Theme.textStrong
                    }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: Theme.spacingM

                        D.Label {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "共释放了"
                            color: Theme.textSecondary
                            font.pixelSize: Theme.labelSize
                        }

                        MetricValueLabel {
                            anchors.verticalCenter: parent.verticalCenter
                            valueText: AppStore.humanSizeGb(AppStore.junkReleasedGb)
                            valueSize: Theme.sectionTitleSize
                            textColor: Theme.success
                        }

                        D.Label {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "空间"
                            color: Theme.textSecondary
                            font.pixelSize: Theme.labelSize
                        }
                    }

                    Item {
                        width: parent.width
                        implicitHeight: 36

                        D.RecommandButton {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "返回"
                            onClicked: AppStore.resetJunkPage()
                        }
                    }
                }
            }
        }
    }
}

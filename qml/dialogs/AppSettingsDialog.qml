import QtQuick
import QtQuick.Layouts
import org.deepin.dtk 1.0 as D
import org.deepin.dtk.style 1.0 as DS
import org.deepin.dtk.settings 1.0 as Settings
import ".."

Settings.SettingsDialog {
    id: root

    property var openAboutDialog: null
    property string importPathText: ""
    readonly property string dialogIconSource: "qrc:/qml/assets/icons/shield-check.svg"
    readonly property var themeModeOptions: [
        { text: "跟随系统", value: "system" },
        { text: "浅色模式", value: "light" },
        { text: "深色模式", value: "dark" }
    ]
    readonly property var languageOptions: [
        { text: "简体中文", value: "zh_CN" },
        { text: "繁体中文", value: "zh_TW" },
        { text: "English", value: "en_US" }
    ]
    readonly property var proxyTypeOptions: [
        { text: "HTTP 代理", value: "http" },
        { text: "HTTPS 代理", value: "https" },
        { text: "SOCKS5 代理", value: "socks5" }
    ]
    property var restoreDialogInstance: null
    property Component restoreDialogComponent: Component {
        D.DialogWindow {
            id: restoreDialog

            modality: Qt.ApplicationModal
            title: "恢复默认设置"
            icon: root.dialogIconSource
            minimumWidth: restoreLayout.implicitWidth + DS.Style.dialogWindow.contentHMargin * 2
            minimumHeight: restoreLayout.implicitHeight + DS.Style.dialogWindow.titleBarHeight
            maximumWidth: minimumWidth
            maximumHeight: minimumHeight

            ColumnLayout {
                id: restoreLayout

                spacing: Theme.spacingXS

                D.Label {
                    Layout.preferredWidth: 360
                    Layout.fillWidth: true
                    Layout.margins: 10
                    text: "确认恢复全部设置为默认值？该操作会立即覆盖当前配置。"
                    wrapMode: Text.WordWrap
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
                        onClicked: restoreDialog.close()
                    }

                    D.WarningButton {
                        Layout.fillWidth: true
                        Layout.maximumWidth: 200
                        text: "恢复默认"

                        onClicked: {
                            if (SystemBackend.restoreDefaults())
                                root.toastSuccess("已恢复默认设置")
                            else
                                root.toastError("恢复默认设置失败")
                            restoreDialog.close()
                        }
                    }
                }
            }
        }
    }

    width: 1020
    height: 760
    minimumWidth: 960
    minimumHeight: 720
    title: "设置"
    icon: dialogIconSource
    modality: Qt.ApplicationModal
    visible: false

    function toastSuccess(message) {
        AppStore.toastRequested(message, "checked", 3000)
    }

    function toastError(message) {
        AppStore.toastRequested(message, "dialog-error", 4000)
    }

    component TrailingControlRow: Settings.OptionDelegate {
        default property alias trailingControl: controlRow.data

        Item {
            Layout.fillWidth: true
        }

        Row {
            id: controlRow
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            spacing: 0
        }
    }

    contentView.footer: Item {
        width: root.contentView.width
        height: DS.Style.settings.content.resetButtonHeight

        D.Button {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            text: "恢复默认设置"

            onClicked: {
                if (!root.restoreDialogInstance)
                    root.restoreDialogInstance = restoreDialogComponent.createObject(root)
                if (root.restoreDialogInstance)
                    root.restoreDialogInstance.show()
            }
        }
    }

    groups: [
        Settings.SettingsGroup {
            key: "general"
            name: "基础设置"

            Settings.SettingsOption {
                key: "autoStart"
                name: "开机自启动"
                value: SystemBackend.autoStart
                onValueChanged: function(nextValue) { SystemBackend.autoStart = nextValue }
                delegate: Component {
                    TrailingControlRow {
                        D.Switch {
                            checked: Settings.SettingsOption.value
                            onClicked: Settings.SettingsOption.value = checked
                        }
                    }
                }
            }

            Settings.SettingsOption {
                key: "themeMode"
                name: "主题模式"
                value: SystemBackend.themeMode
                onValueChanged: function(nextValue) { SystemBackend.themeMode = nextValue }
                delegate: Component {
                    Settings.ComboBox {
                        model: root.themeModeOptions
                        valueRole: "value"
                        impl.textRole: "text"
                    }
                }
            }

            Settings.SettingsOption {
                key: "language"
                name: "显示语言"
                value: SystemBackend.language
                onValueChanged: function(nextValue) { SystemBackend.language = nextValue }
                delegate: Component {
                    Settings.ComboBox {
                        model: root.languageOptions
                        valueRole: "value"
                        impl.textRole: "text"
                    }
                }
            }
        },
        Settings.SettingsGroup {
            key: "cleanup"
            name: "清理规则"

            Settings.SettingsOption {
                key: "logRetention"
                name: "日志保留天数"
                value: SystemBackend.logRetentionDays
                onValueChanged: function(nextValue) { SystemBackend.logRetentionDays = nextValue }
                delegate: Component {
                    TrailingControlRow {
                        D.SpinBox {
                            from: 1
                            to: 365
                            value: Settings.SettingsOption.value
                            onValueModified: Settings.SettingsOption.value = value
                        }
                    }
                }
            }

            Settings.SettingsOption {
                key: "bigFileThreshold"
                name: "大文件阈值 (MB)"
                value: SystemBackend.bigFileThresholdMb
                onValueChanged: function(nextValue) { SystemBackend.bigFileThresholdMb = nextValue }
                delegate: Component {
                    TrailingControlRow {
                        D.SpinBox {
                            from: 10
                            to: 10240
                            value: Settings.SettingsOption.value
                            onValueModified: Settings.SettingsOption.value = value
                        }
                    }
                }
            }

            Settings.SettingsOption {
                key: "systemCache"
                name: "扫描系统缓存"
                value: SystemBackend.cleanSystemCache
                onValueChanged: function(nextValue) { SystemBackend.cleanSystemCache = nextValue }
                delegate: Component {
                    Settings.CheckBox {}
                }
            }

            Settings.SettingsOption {
                key: "browserData"
                name: "扫描浏览器数据"
                value: SystemBackend.cleanBrowserData
                onValueChanged: function(nextValue) { SystemBackend.cleanBrowserData = nextValue }
                delegate: Component {
                    Settings.CheckBox {}
                }
            }

            Settings.SettingsOption {
                key: "softwareResidue"
                name: "扫描软件残留"
                value: SystemBackend.cleanSoftwareResidue
                onValueChanged: function(nextValue) { SystemBackend.cleanSoftwareResidue = nextValue }
                delegate: Component {
                    Settings.CheckBox {}
                }
            }
        },
        Settings.SettingsGroup {
            key: "notify"
            name: "通知设置"

            Settings.SettingsOption {
                key: "notifyCleanup"
                name: "垃圾清理提醒"
                value: SystemBackend.notifyCleanup
                onValueChanged: function(nextValue) { SystemBackend.notifyCleanup = nextValue }
                delegate: Component {
                    TrailingControlRow {
                        D.Switch {
                            checked: Settings.SettingsOption.value
                            onClicked: Settings.SettingsOption.value = checked
                        }
                    }
                }
            }

            Settings.SettingsOption {
                key: "notifyUpdates"
                name: "系统更新提醒"
                value: SystemBackend.notifyUpdates
                onValueChanged: function(nextValue) { SystemBackend.notifyUpdates = nextValue }
                delegate: Component {
                    TrailingControlRow {
                        D.Switch {
                            checked: Settings.SettingsOption.value
                            onClicked: Settings.SettingsOption.value = checked
                        }
                    }
                }
            }

            Settings.SettingsOption {
                key: "notifySecurity"
                name: "安全检测提醒"
                value: SystemBackend.notifySecurity
                onValueChanged: function(nextValue) { SystemBackend.notifySecurity = nextValue }
                delegate: Component {
                    TrailingControlRow {
                        D.Switch {
                            checked: Settings.SettingsOption.value
                            onClicked: Settings.SettingsOption.value = checked
                        }
                    }
                }
            }
        },
        Settings.SettingsGroup {
            key: "proxy"
            name: "网络代理"

            Settings.SettingsOption {
                key: "proxyEnabled"
                name: "启用网络代理"
                value: SystemBackend.proxyEnabled
                onValueChanged: function(nextValue) { SystemBackend.proxyEnabled = nextValue }
                delegate: Component {
                    TrailingControlRow {
                        D.Switch {
                            checked: Settings.SettingsOption.value
                            onClicked: Settings.SettingsOption.value = checked
                        }
                    }
                }
            }

            Settings.SettingsOption {
                key: "proxyType"
                name: "代理类型"
                value: SystemBackend.proxyType
                onValueChanged: function(nextValue) { SystemBackend.proxyType = nextValue }
                delegate: Component {
                    Settings.ComboBox {
                        enabled: SystemBackend.proxyEnabled
                        model: root.proxyTypeOptions
                        valueRole: "value"
                        impl.textRole: "text"
                    }
                }
            }

            Settings.SettingsOption {
                key: "proxyHost"
                name: "服务器地址"
                value: SystemBackend.proxyHost
                onValueChanged: function(nextValue) { SystemBackend.proxyHost = nextValue }
                delegate: Component {
                    Settings.LineEdit {
                        enabled: SystemBackend.proxyEnabled
                    }
                }
            }

            Settings.SettingsOption {
                key: "proxyPort"
                name: "端口"
                value: SystemBackend.proxyPort
                onValueChanged: function(nextValue) { SystemBackend.proxyPort = nextValue }
                delegate: Component {
                    TrailingControlRow {
                        D.SpinBox {
                            enabled: SystemBackend.proxyEnabled
                            from: 1
                            to: 65535
                            value: Settings.SettingsOption.value
                            onValueModified: Settings.SettingsOption.value = value
                        }
                    }
                }
            }

            Settings.SettingsOption {
                key: "proxyTest"
                name: "代理连接测试"
                value: 0
                delegate: Component {
                    TrailingControlRow {
                        D.RecommandButton {
                            text: "测试连接"
                            enabled: SystemBackend.proxyEnabled
                            onClicked: {
                                if (SystemBackend.testProxyConnection())
                                    root.toastSuccess("代理连接测试通过")
                                else
                                    root.toastError("代理连接测试失败，请检查地址和端口")
                            }
                        }
                    }
                }
            }
        },
        Settings.SettingsGroup {
            key: "backup"
            name: "备份恢复"

            Settings.SettingsOption {
                key: "exportConfig"
                name: "导出当前配置"
                value: 0
                delegate: Component {
                    TrailingControlRow {
                        D.RecommandButton {
                            text: "导出配置"
                            onClicked: {
                                var exportPath = SystemBackend.exportConfig()
                                if (exportPath.length > 0)
                                    root.toastSuccess("配置已导出至 " + exportPath)
                                else
                                    root.toastError("配置导出失败")
                            }
                        }
                    }
                }
            }

            Settings.SettingsOption {
                key: "importConfig"
                name: "配置文件路径"
                value: root.importPathText
                onValueChanged: function(nextValue) { root.importPathText = nextValue }
                delegate: Component {
                    Settings.LineEdit {}
                }
            }

            Settings.SettingsOption {
                key: "importConfigAction"
                name: "导入配置"
                value: 0
                delegate: Component {
                    TrailingControlRow {
                        D.Button {
                            text: "导入"
                            onClicked: {
                                if (SystemBackend.importConfig(root.importPathText))
                                    root.toastSuccess("配置导入成功")
                                else
                                    root.toastError("配置导入失败，请检查文件路径")
                            }
                        }
                    }
                }
            }

        },
        Settings.SettingsGroup {
            key: "about"
            name: "关于"

            Settings.SettingsOption {
                key: "aboutVersion"
                name: "版本信息"
                value: 0
                delegate: Component {
                    TrailingControlRow {
                        D.Label {
                            text: SystemBackend.appVersion + " / " + SystemBackend.buildVersion
                        }
                    }
                }
            }

            Settings.SettingsOption {
                key: "aboutAction"
                name: "关于电脑管家"
                value: 0
                delegate: Component {
                    TrailingControlRow {
                        D.Button {
                            text: "打开关于窗口"
                            onClicked: {
                                if (root.openAboutDialog)
                                    root.openAboutDialog()
                            }
                        }
                    }
                }
            }
        }
    ]

}

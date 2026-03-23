pragma Singleton

import QtQuick
import QtQml
import QtQml.Models
import "."

Item {
    id: store

    signal toastRequested(string content, string iconName, int duration)
    signal adminDialogRequested(string title, string message)

    property var pendingAdminAction: null

    property string currentPage: "dashboard"
    property string hardwareFocusSection: ""
    property bool sidebarHidden: false
    property int sidebarWidth: 236
    property bool sidebarStateLoaded: false

    property int healthScore: 86
    property string lastScanTime: nowString()
    property bool optimizeRunning: false
    property int healthManualBoost: 6

    property bool junkScanning: false
    property int junkScanProgress: 0
    property bool junkScanComplete: false
    property bool junkCleaning: false
    property int junkCleaningProgress: 0
    property bool junkResultVisible: false
    property real junkReleasedGb: 0

    property bool speedBoostRunning: false
    property int memoryBoostOffset: 0

    property bool securityScanning: false
    property int securityScanProgress: 0
    property bool securityRepairing: false
    property int securityScore: 84
    property int securityRiskCount: 0
    property bool securityDetailsVisible: false
    property string selectedSecurityItemKey: ""

    property string softwareSearchText: ""
    property string softwareFilter: "all"
    property int softwareRevision: 0
    property int selectedSoftwareCount: 0
    property bool uninstallConfirmVisible: false
    property bool uninstallProgressVisible: false
    property int uninstallProgress: 0
    property bool deleteConfigOnUninstall: false
    property var pendingUninstallIds: []

    property bool speedTestRunning: false
    property int speedTestProgress: 0
    property real currentDownloadSpeed: 0
    property real finalDownloadSpeed: 0
    property real finalUploadSpeed: 0
    property int finalLatency: 0

    property bool settingsVisible: false

    property var cpuHistory: []
    property var memoryHistory: []
    property int historyRevision: 0

    readonly property real effectiveMemoryUsage: Math.max(0, Math.min(100, SystemBackend.memoryUsage - memoryBoostOffset))

    onSidebarWidthChanged: {
        if (sidebarStateLoaded)
            sidebarSettingsSyncTimer.restart()
    }

    onSidebarHiddenChanged: {
        if (sidebarStateLoaded)
            sidebarSettingsSyncTimer.restart()
    }

    Timer {
        id: sidebarSettingsSyncTimer

        interval: 150
        repeat: false
        onTriggered: {
            if (SystemBackend.sidebarWidth !== store.sidebarWidth)
                SystemBackend.sidebarWidth = store.sidebarWidth
            if (SystemBackend.sidebarHidden !== store.sidebarHidden)
                SystemBackend.sidebarHidden = store.sidebarHidden
        }
    }

    Connections {
        target: SystemBackend

        function onSidebarStateChanged() {
            store.loadSidebarState()
        }
    }

    readonly property var navigationItems: [
        {
            key: "dashboard",
            title: "系统概览",
            subtitle: "健康评分、通知与资源总览",
            iconSource: "qrc:/qml/assets/icons/activity.svg"
        },
        {
            key: "junk",
            title: "垃圾清理",
            subtitle: "扫描缓存、残留与浏览器数据",
            iconSource: "qrc:/qml/assets/icons/broom.svg"
        },
        {
            key: "speedup",
            title: "系统加速",
            subtitle: "优化启动项并释放内存",
            iconSource: "qrc:/qml/assets/icons/rocket.svg"
        },
        {
            key: "security",
            title: "安全检测",
            subtitle: "漏洞修复、权限与补丁巡检",
            iconSource: "qrc:/qml/assets/icons/shield-check.svg"
        },
        {
            key: "software",
            title: "软件管理",
            subtitle: "应用列表、筛选与批量卸载",
            iconSource: "qrc:/qml/assets/icons/package.svg"
        },
        {
            key: "hardware",
            title: "硬件信息",
            subtitle: "设备规格、性能曲线与导出报告",
            iconSource: "qrc:/qml/assets/icons/cpu.svg"
        },
        {
            key: "network",
            title: "网络工具",
            subtitle: "网络状态、测速与 DNS 优化",
            iconSource: "qrc:/qml/assets/icons/network.svg"
        }
    ]

    readonly property var navigationGroups: [
        {
            title: "",
            items: navigationItems
        }
    ]

    readonly property var sidebarOperationCards: {
        var cards = []

        if (!SystemBackend.adminMode) {
            cards.push({
                key: "unlock",
                iconSource: "qrc:/qml/assets/icons/shield-check.svg",
                iconTint: Theme.warning,
                title: "解锁完整优化能力",
                description: "完成管理员验证后，可启用深度清理、启动项管理和 DNS 配置等完整能力。",
                actionText: "立即解锁"
            })
        }

        return cards
    }

    property var softwareItems: [
        { id: "com.deepin.music", name: "深度音乐", packageName: "deepin-music", version: "7.1.2", sizeText: "182 MB", installDate: "2026-02-11", system: false, category: "user", selected: false, iconSource: "file:///usr/share/icons/bloom/apps/48/deepin-music.svg" },
        { id: "com.deepin.movie", name: "深度影院", packageName: "deepin-movie", version: "6.5.0", sizeText: "254 MB", installDate: "2026-01-29", system: false, category: "user", selected: false, iconSource: "file:///usr/share/icons/bloom/apps/48/deepin-movie.svg" },
        { id: "com.uniontech.note", name: "便签", packageName: "uos-note", version: "3.9.5", sizeText: "83 MB", installDate: "2026-03-01", system: false, category: "user", selected: false, iconSource: "file:///usr/share/icons/hicolor/scalable/apps/com.unote.UNote.svg" },
        { id: "com.tencent.wechat", name: "微信", packageName: "wechat-uos", version: "4.1.1", sizeText: "428 MB", installDate: "2026-03-10", system: false, category: "user", selected: false, iconSource: "file:///opt/apps/com.tencent.wechat/entries/icons/hicolor/48x48/apps/com.tencent.wechat.png" },
        { id: "com.qq.browser", name: "QQ浏览器", packageName: "qq-browser", version: "12.3.6", sizeText: "612 MB", installDate: "2026-02-03", system: false, category: "user", selected: false, iconSource: "file:///usr/share/icons/bloom/apps/48/org.deepin.browser.svg" },
        { id: "com.deepin.controlcenter", name: "控制中心", packageName: "dde-control-center", version: "6.0.10", sizeText: "126 MB", installDate: "2026-01-01", system: true, category: "system", selected: false, iconSource: "file:///usr/share/icons/bloom/apps/48/preferences-system.svg" },
        { id: "com.deepin.launcher", name: "启动器", packageName: "dde-launcher", version: "6.0.7", sizeText: "97 MB", installDate: "2026-01-01", system: true, category: "system", selected: false, iconSource: "file:///usr/share/icons/bloom/places/48/deepin-launcher.svg" },
        { id: "com.deepin.filemanager", name: "文件管理器", packageName: "dde-file-manager", version: "6.1.3", sizeText: "211 MB", installDate: "2026-01-01", system: true, category: "system", selected: false, iconSource: "file:///usr/share/icons/bloom/apps/48/dde-file-manager.svg" },
        { id: "com.wps.office", name: "WPS Office", packageName: "wps-office", version: "12.8.1", sizeText: "1.2 GB", installDate: "2026-02-18", system: false, category: "user", selected: false, iconSource: "file:///usr/share/icons/bloom/apps/48/wps-office.svg" },
        { id: "com.microsoft.edge", name: "Microsoft Edge", packageName: "microsoft-edge-stable", version: "135.0.7049", sizeText: "816 MB", installDate: "2026-03-07", system: false, category: "user", selected: false, iconSource: "file:///usr/share/icons/bloom/apps/96/microsoft-edge.svg" }
    ]

    property var securityDetailMap: ({
        "malware": [
            { text: "下载目录存在 2 个可疑压缩包", critical: false, checked: true },
            { text: "病毒库已 8 天未更新", critical: false, checked: true }
        ],
        "patch": [
            { text: "发现 2 个高危安全补丁未安装", critical: true, checked: true }
        ],
        "privacy": [
            { text: "摄像头权限存在 1 个常驻授权应用", critical: false, checked: true }
        ],
        "update": [
            { text: "系统更新服务状态正常", critical: false, checked: false }
        ],
        "firewall": [
            { text: "防火墙规则未启用开机自检", critical: false, checked: true }
        ]
    })

    ListModel {
        id: notificationsModelInternal
        ListElement {
            title: "发现可清理缓存"
            description: "系统缓存累计达到 1.42 GB，建议执行垃圾清理。"
            level: "info"
            timeText: "10 分钟前"
            pageKey: "junk"
        }
        ListElement {
            title: "安全补丁待修复"
            description: "检测到 2 个高危补丁缺失，建议尽快进入安全检测。"
            level: "warning"
            timeText: "35 分钟前"
            pageKey: "security"
        }
        ListElement {
            title: "网络延迟升高"
            description: "DNS 平均响应时间已超过 110ms，可尝试切换推荐 DNS。"
            level: "info"
            timeText: "今天 08:20"
            pageKey: "network"
        }
    }

    property alias notificationsModel: notificationsModelInternal

    ListModel {
        id: junkCategoriesModelInternal
        ListElement {
            key: "system-cache"
            title: "系统缓存"
            description: "系统运行产生的临时文件、日志等"
            sizeValue: 0.0
            sizeText: "0 MB"
            selected: true
            risk: false
        }
        ListElement {
            key: "app-cache"
            title: "应用缓存"
            description: "各类软件运行产生的缓存数据"
            sizeValue: 0.0
            sizeText: "0 MB"
            selected: true
            risk: false
        }
        ListElement {
            key: "browser-data"
            title: "浏览器数据"
            description: "包含浏览记录、Cookie、缓存图片等"
            sizeValue: 0.0
            sizeText: "0 MB"
            selected: false
            risk: true
        }
        ListElement {
            key: "residue"
            title: "软件残留"
            description: "已卸载软件遗留的配置文件和空目录"
            sizeValue: 0.0
            sizeText: "0 MB"
            selected: true
            risk: false
        }
        ListElement {
            key: "large-files"
            title: "大文件"
            description: "超过 100MB 的闲置文件"
            sizeValue: 0.0
            sizeText: "0 MB"
            selected: false
            risk: false
        }
    }

    property alias junkCategoriesModel: junkCategoriesModelInternal

    ListModel {
        id: startupItemsModelInternal
        ListElement {
            key: "cloud-sync"
            title: "云同步服务"
            description: "开机后自动同步文档和配置"
            iconSource: "qrc:/qml/assets/icons/network.svg"
            enabled: true
            critical: false
            statusText: "已启用"
        }
        ListElement {
            key: "widget-host"
            title: "桌面挂件宿主"
            description: "管理天气和便签等桌面挂件"
            iconSource: "qrc:/qml/assets/icons/apps.svg"
            enabled: true
            critical: false
            statusText: "已启用"
        }
        ListElement {
            key: "security-guard"
            title: "系统安全守护"
            description: "提供实时防护和权限监控"
            iconSource: "qrc:/qml/assets/icons/shield-check.svg"
            enabled: true
            critical: true
            statusText: "系统关键"
        }
        ListElement {
            key: "media-helper"
            title: "媒体助手"
            description: "为音视频应用提供后台加速"
            iconSource: "qrc:/qml/assets/icons/activity.svg"
            enabled: false
            critical: false
            statusText: "已禁用"
        }
        ListElement {
            key: "update-agent"
            title: "系统更新代理"
            description: "负责自动拉取更新任务"
            iconSource: "qrc:/qml/assets/icons/package.svg"
            enabled: true
            critical: true
            statusText: "系统关键"
        }
    }

    property alias startupItemsModel: startupItemsModelInternal

    ListModel {
        id: securityItemsModelInternal
        ListElement {
            key: "malware"
            title: "病毒查杀"
            description: "检查可疑文件与病毒库状态"
            tone: "warning"
            riskCount: 2
            actionText: "立即修复"
        }
        ListElement {
            key: "patch"
            title: "漏洞修复"
            description: "同步系统高危和中危补丁"
            tone: "danger"
            riskCount: 2
            actionText: "立即修复"
        }
        ListElement {
            key: "privacy"
            title: "隐私保护"
            description: "核查权限授权与隐私设置"
            tone: "warning"
            riskCount: 1
            actionText: "立即修复"
        }
        ListElement {
            key: "update"
            title: "系统更新"
            description: "检测核心组件和系统更新源"
            tone: "safe"
            riskCount: 0
            actionText: "查看详情"
        }
        ListElement {
            key: "firewall"
            title: "防火墙"
            description: "确认规则状态与开机自检"
            tone: "warning"
            riskCount: 1
            actionText: "立即修复"
        }
    }

    property alias securityItemsModel: securityItemsModelInternal

    ListModel {
        id: dnsModelInternal
        ListElement {
            provider: "114DNS"
            primaryIp: "114.114.114.114"
            latency: 36
            active: true
            recommended: true
        }
        ListElement {
            provider: "阿里 DNS"
            primaryIp: "223.5.5.5"
            latency: 44
            active: false
            recommended: false
        }
        ListElement {
            provider: "腾讯 DNSPod"
            primaryIp: "119.29.29.29"
            latency: 52
            active: false
            recommended: false
        }
        ListElement {
            provider: "Google DNS"
            primaryIp: "8.8.8.8"
            latency: 118
            active: false
            recommended: false
        }
    }

    property alias dnsModel: dnsModelInternal

    Timer {
        id: optimizeTimer
        interval: 2200
        repeat: false
        onTriggered: {
            store.optimizeRunning = false
            store.healthManualBoost = 22
            store.lastScanTime = store.nowString()
            store.updateHealthScore()
            store.toastRequested("一键优化完成，系统状态良好", "checked", 3000)
        }
    }

    Timer {
        id: junkScanTimer
        interval: 90
        repeat: true
        onTriggered: {
            store.junkScanProgress += 4
            if (store.junkScanProgress < 100)
                return

            stop()
            store.junkScanning = false
            store.junkScanComplete = true
            store.lastScanTime = store.nowString()

            var sizes = [1.42, 0.86, 0.38, 0.74, 2.16]
            for (var i = 0; i < sizes.length; ++i) {
                junkCategoriesModelInternal.setProperty(i, "sizeValue", sizes[i])
                junkCategoriesModelInternal.setProperty(i, "sizeText", store.humanSizeGb(sizes[i]))
            }
            store.updateHealthScore()
            store.toastRequested("扫描完成，已生成垃圾分类结果", "checked", 3000)
        }
    }

    Timer {
        id: junkCleanupTimer
        interval: 100
        repeat: true
        onTriggered: {
            store.junkCleaningProgress += 4
            if (store.junkCleaningProgress < 100)
                return

            stop()
            store.junkCleaning = false
            store.junkResultVisible = true
            store.junkReleasedGb = store.selectedJunkTotalGb()
            for (var i = 0; i < junkCategoriesModelInternal.count; ++i) {
                junkCategoriesModelInternal.setProperty(i, "sizeValue", 0)
                junkCategoriesModelInternal.setProperty(i, "sizeText", "0 MB")
                junkCategoriesModelInternal.setProperty(i, "selected", false)
            }
            SystemBackend.appendOperationLog("执行垃圾清理，释放 " + store.humanSizeGb(store.junkReleasedGb))
            store.updateHealthScore()
            store.toastRequested("清理完成，共释放 " + store.humanSizeGb(store.junkReleasedGb), "checked", 3000)
        }
    }

    Timer {
        id: speedBoostTimer
        interval: 2000
        repeat: false
        onTriggered: {
            store.speedBoostRunning = false
            store.memoryBoostOffset = 14
            store.updateHealthScore()
            SystemBackend.appendOperationLog("执行系统加速，释放内存 1.4 GB")
            store.toastRequested("加速成功，释放内存 1.4 GB", "checked", 3000)
        }
    }

    Timer {
        id: securityScanTimer
        interval: 100
        repeat: true
        onTriggered: {
            store.securityScanProgress += 5
            if (store.securityScanProgress < 100)
                return

            stop()
            store.securityScanning = false
            store.securityItemsModel.setProperty(0, "riskCount", 1)
            store.securityItemsModel.setProperty(1, "riskCount", 2)
            store.securityItemsModel.setProperty(2, "riskCount", 1)
            store.securityItemsModel.setProperty(3, "riskCount", 0)
            store.securityItemsModel.setProperty(4, "riskCount", 1)
            store.updateSecuritySummary()
            store.toastRequested("安全检测完成，发现 " + store.securityRiskCount + " 个风险项", "warning", 4000)
        }
    }

    Timer {
        id: securityRepairTimer
        interval: 120
        repeat: true
        onTriggered: {
            store.securityScanProgress += 6
            if (store.securityScanProgress < 100)
                return

            stop()
            store.securityRepairing = false
            for (var i = 0; i < securityItemsModelInternal.count; ++i)
                securityItemsModelInternal.setProperty(i, "riskCount", 0)
            store.securityDetailMap = ({
                "malware": [],
                "patch": [],
                "privacy": [],
                "update": [],
                "firewall": []
            })
            store.updateSecuritySummary()
            SystemBackend.appendOperationLog("执行一键修复安全风险")
            store.toastRequested("修复完成，系统安全状态已恢复", "checked", 3000)
        }
    }

    Timer {
        id: uninstallTimer
        interval: 120
        repeat: true
        onTriggered: {
            store.uninstallProgress += 5
            if (store.uninstallProgress < 100)
                return

            stop()
            var toRemove = store.pendingUninstallIds
            store.softwareItems = store.softwareItems.filter(function(item) {
                return toRemove.indexOf(item.id) === -1
            })
            store.pendingUninstallIds = []
            store.uninstallProgressVisible = false
            store.uninstallConfirmVisible = false
            store.selectedSoftwareCount = 0
            store.softwareRevision += 1
            SystemBackend.appendOperationLog("卸载应用数量: " + toRemove.length)
            store.toastRequested("卸载完成，软件列表已更新", "checked", 3000)
        }
    }

    Timer {
        id: speedTestTimer
        interval: 100
        repeat: true
        onTriggered: {
            store.speedTestProgress += 4
            store.currentDownloadSpeed = 20 + Math.random() * 420
            if (store.speedTestProgress < 100)
                return

            stop()
            store.speedTestRunning = false
            store.finalDownloadSpeed = Math.round((130 + Math.random() * 280) * 10) / 10
            store.finalUploadSpeed = Math.round((30 + Math.random() * 90) * 10) / 10
            store.finalLatency = Math.round(20 + Math.random() * 40)
            store.currentDownloadSpeed = store.finalDownloadSpeed
            store.toastRequested("测速完成，网络状态已刷新", "checked", 3000)
        }
    }

    Connections {
        target: SystemBackend
        function onSnapshotChanged() {
            store.pushPerformanceSample()
            store.updateHealthScore()
        }
    }

    Component.onCompleted: {
        loadSidebarState()
        for (var i = 0; i < 30; ++i) {
            store.cpuHistory.push(SystemBackend.cpuUsage)
            store.memoryHistory.push(store.effectiveMemoryUsage)
        }
        updateSecuritySummary()
        updateHealthScore()
    }

    function nowString() {
        return Qt.formatDateTime(new Date(), "yyyy-MM-dd hh:mm")
    }

    function pageTitle(pageKey) {
        switch (pageKey) {
        case "dashboard":
            return "系统概览"
        case "junk":
            return "垃圾清理"
        case "speedup":
            return "系统加速"
        case "security":
            return "安全检测"
        case "software":
            return "软件管理"
        case "hardware":
            return "硬件信息"
        case "network":
            return "网络工具"
        default:
            return "电脑管家"
        }
    }

    function navigationIndexFor(pageKey) {
        for (var i = 0; i < navigationItems.length; ++i) {
            if (navigationItems[i].key === pageKey)
                return i
        }
        return 0
    }

    function navigate(pageKey, anchor) {
        currentPage = pageKey
        hardwareFocusSection = anchor || ""
    }

    function loadSidebarState() {
        sidebarSettingsSyncTimer.stop()
        sidebarStateLoaded = false
        sidebarWidth = SystemBackend.sidebarWidth
        sidebarHidden = SystemBackend.sidebarHidden
        sidebarStateLoaded = true
    }

    function setSidebarWidth(widthValue) {
        if (widthValue <= 100) {
            sidebarHidden = true
            return
        }
        sidebarHidden = false
        sidebarWidth = Math.max(100, Math.min(320, Math.round(widthValue)))
    }

    function toggleSidebar() {
        if (sidebarHidden) {
            sidebarHidden = false
            return
        }
        sidebarHidden = true
    }

    function updateHealthScore() {
        var score = 100
        score -= Math.max(0, SystemBackend.cpuUsage - 35) * 0.28
        score -= Math.max(0, effectiveMemoryUsage - 55) * 0.24
        score -= Math.max(0, SystemBackend.storageUsedPercent - 72) * 0.20
        score -= securityRiskCount * 4
        score += healthManualBoost
        healthScore = Math.max(36, Math.min(100, Math.round(score)))
    }

    function pushPerformanceSample() {
        cpuHistory = cpuHistory.concat([SystemBackend.cpuUsage]).slice(-30)
        memoryHistory = memoryHistory.concat([effectiveMemoryUsage]).slice(-30)
        historyRevision += 1
    }

    function startOptimize() {
        if (optimizeRunning)
            return
        optimizeRunning = true
        optimizeTimer.restart()
    }

    function clearNotifications() {
        notificationsModelInternal.clear()
        toastRequested("已清空所有通知", "checked", 3000)
    }

    function handleSidebarOperationCard(cardKey) {
        if (cardKey === "unlock") {
            ensureAdmin(function() {
            }, "解锁完整优化能力需要管理员权限，请先完成身份验证。")
            return
        }
    }

    function startJunkScan() {
        if (junkScanning || junkCleaning)
            return
        junkResultVisible = false
        junkScanProgress = 0
        junkScanComplete = false
        junkScanning = true
        junkScanTimer.restart()
    }

    function toggleJunkSelection(index) {
        var checked = !junkCategoriesModelInternal.get(index).selected
        junkCategoriesModelInternal.setProperty(index, "selected", checked)
        if (junkCategoriesModelInternal.get(index).risk && checked)
            toastRequested("清理浏览器数据会导致需要重新登录部分网站", "warning", 5000)
    }

    function selectedJunkTotalGb() {
        var total = 0
        for (var i = 0; i < junkCategoriesModelInternal.count; ++i) {
            var item = junkCategoriesModelInternal.get(i)
            if (item.selected)
                total += item.sizeValue
        }
        return total
    }

    function humanSizeGb(gbValue) {
        if (gbValue >= 1)
            return Number(gbValue).toFixed(2) + " GB"
        return Math.round(gbValue * 1024) + " MB"
    }

    function startJunkCleanup() {
        ensureAdmin(function() {
            junkCleaning = true
            junkCleaningProgress = 0
            junkCleanupTimer.restart()
        }, "清理垃圾文件需要管理员权限，请先完成身份验证。")
    }

    function resetJunkPage() {
        junkResultVisible = false
        junkScanComplete = false
        junkReleasedGb = 0
        for (var i = 0; i < junkCategoriesModelInternal.count; ++i) {
            junkCategoriesModelInternal.setProperty(i, "sizeValue", 0)
            junkCategoriesModelInternal.setProperty(i, "sizeText", "0 MB")
            junkCategoriesModelInternal.setProperty(i, "selected", i !== 2)
        }
    }

    function startSpeedBoost() {
        ensureAdmin(function() {
            if (speedBoostRunning)
                return
            speedBoostRunning = true
            speedBoostTimer.restart()
        }, "修改启动项和执行内存优化需要管理员权限。")
    }

    function toggleStartupItem(index) {
        var item = startupItemsModelInternal.get(index)
        if (item.critical) {
            toastRequested("系统关键服务，禁止操作", "warning", 4000)
            return
        }

        ensureAdmin(function() {
            var nextValue = !startupItemsModelInternal.get(index).enabled
            startupItemsModelInternal.setProperty(index, "enabled", nextValue)
            startupItemsModelInternal.setProperty(index, "statusText", nextValue ? "已启用" : "已禁用")
            SystemBackend.appendOperationLog((nextValue ? "启用" : "禁用") + " 启动项: " + item.title)
            toastRequested(item.title + (nextValue ? " 已启用" : " 已禁用"), "checked", 3000)
        }, "更改启动项状态需要管理员权限。")
    }

    function updateSecuritySummary() {
        var risks = 0
        for (var i = 0; i < securityItemsModelInternal.count; ++i)
            risks += securityItemsModelInternal.get(i).riskCount
        securityRiskCount = risks

        var score = 98 - risks * 6
        if (securityScanning)
            score = 72
        securityScore = Math.max(38, Math.min(100, score))
        updateHealthScore()
    }

    function startSecurityScan() {
        if (securityScanning || securityRepairing)
            return
        securityScanning = true
        securityScanProgress = 0
        securityScanTimer.restart()
    }

    function openSecurityDetails(key) {
        selectedSecurityItemKey = key
        securityDetailsVisible = true
    }

    function securityDetailsFor(key) {
        return securityDetailMap[key] || []
    }

    function repairSecurityItem(key) {
        ensureAdmin(function() {
            for (var i = 0; i < securityItemsModelInternal.count; ++i) {
                if (securityItemsModelInternal.get(i).key !== key)
                    continue
                securityItemsModelInternal.setProperty(i, "riskCount", 0)
                break
            }
            securityDetailMap[key] = []
            securityDetailsVisible = false
            selectedSecurityItemKey = ""
            updateSecuritySummary()
            SystemBackend.appendOperationLog("修复安全项: " + key)
            toastRequested("修复完成，风险项已处理", "checked", 3000)
        }, "执行安全修复需要管理员权限。")
    }

    function repairAllSecurity() {
        ensureAdmin(function() {
            securityRepairing = true
            securityScanProgress = 0
            securityRepairTimer.restart()
        }, "执行一键修复需要管理员权限。")
    }

    function filteredSoftwareItems() {
        softwareRevision
        var query = softwareSearchText.trim().toLowerCase()
        return softwareItems.filter(function(item) {
            var matchesText = !query
                    || item.name.toLowerCase().indexOf(query) >= 0
                    || item.packageName.toLowerCase().indexOf(query) >= 0
            var matchesFilter = softwareFilter === "all"
                    || (softwareFilter === "user" && !item.system)
                    || (softwareFilter === "system" && item.system)
            return matchesText && matchesFilter
        })
    }

    function refreshSoftwareSelectionCount() {
        var count = 0
        for (var i = 0; i < softwareItems.length; ++i) {
            if (softwareItems[i].selected)
                count += 1
        }
        selectedSoftwareCount = count
        softwareRevision += 1
    }

    function toggleSoftwareSelection(id) {
        softwareItems = softwareItems.map(function(item) {
            if (item.id === id && !item.system)
                item.selected = !item.selected
            return item
        })
        refreshSoftwareSelectionCount()
    }

    function toggleSelectAllVisible() {
        var visibleItems = filteredSoftwareItems().filter(function(item) { return !item.system })
        if (!visibleItems.length)
            return

        var allSelected = true
        for (var i = 0; i < visibleItems.length; ++i) {
            if (!visibleItems[i].selected)
                allSelected = false
        }

        softwareItems = softwareItems.map(function(item) {
            if (!item.system && visibleItems.some(function(entry) { return entry.id === item.id }))
                item.selected = !allSelected
            return item
        })
        refreshSoftwareSelectionCount()
    }

    function beginUninstall(idList) {
        pendingUninstallIds = idList
        uninstallConfirmVisible = true
    }

    function confirmUninstall() {
        ensureAdmin(function() {
            uninstallConfirmVisible = false
            uninstallProgressVisible = true
            uninstallProgress = 0
            uninstallTimer.restart()
        }, "卸载应用需要管理员权限。")
    }

    function cancelUninstall() {
        uninstallConfirmVisible = false
        pendingUninstallIds = []
    }

    function startSpeedTest() {
        if (!SystemBackend.networkConnected || speedTestRunning)
            return
        speedTestRunning = true
        speedTestProgress = 0
        currentDownloadSpeed = 0
        speedTestTimer.restart()
    }

    function applyDns(index) {
        ensureAdmin(function() {
            for (var i = 0; i < dnsModelInternal.count; ++i)
                dnsModelInternal.setProperty(i, "active", i === index)
            SystemBackend.appendOperationLog("应用 DNS: " + dnsModelInternal.get(index).provider)
            toastRequested("DNS 配置已更新", "checked", 3000)
        }, "修改 DNS 设置需要管理员权限。")
    }

    function ensureAdmin(action, reason) {
        if (SystemBackend.adminMode) {
            action()
            return
        }
        pendingAdminAction = action
        adminDialogRequested("需要管理员权限", reason)
    }

    function completeAdminGrant() {
        if (!SystemBackend.requestAdminAccess()) {
            pendingAdminAction = null
            return false
        }

        if (pendingAdminAction) {
            var action = pendingAdminAction
            pendingAdminAction = null
            action()
        }
        return true
    }

    function cancelAdminGrant() {
        pendingAdminAction = null
    }
}

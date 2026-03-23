pragma Singleton

import QtQuick
import org.deepin.dtk 1.0 as D

QtObject {
    readonly property bool dark: D.DTK.themeType === D.ApplicationHelper.DarkType

    readonly property color bg: dark ? "#181818" : "#F8F8F8"
    readonly property color bgPanel: dark ? Qt.rgba(16 / 255, 16 / 255, 16 / 255, 0.80) : Qt.rgba(1, 1, 1, 0.80)
    readonly property color bgToolbar: bgPanel
    readonly property color panelBg: dark ? "#1D1D1D" : "#FCFCFC"
    readonly property color titlebarBg: bgToolbar
    readonly property color titlebarDivider: dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.08)
    readonly property color surface: dark ? Qt.rgba(1, 1, 1, 0.04) : Qt.rgba(0, 0, 0, 0.03)
    readonly property color surfaceRaised: dark ? "#242424" : "#FFFFFF"
    readonly property color surfaceHover: dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.05)
    readonly property color surfacePressed: dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.08)
    readonly property color cardBg: dark ? "#222222" : "#FFFFFF"
    readonly property color popupBg: dark ? Qt.rgba(24 / 255, 24 / 255, 24 / 255, 0.92) : Qt.rgba(238 / 255, 238 / 255, 238 / 255, 0.96)

    readonly property color border: dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.08)
    readonly property color borderStrong: dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.14)
    readonly property color divider: dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.08)
    readonly property color scrim: dark ? Qt.rgba(0, 0, 0, 0.30) : Qt.rgba(0, 0, 0, 0.16)

    readonly property color fgNormal: dark ? Qt.rgba(1, 1, 1, 0.70) : Qt.rgba(0, 0, 0, 0.70)
    readonly property color fgStrong: dark ? Qt.rgba(1, 1, 1, 1.0) : Qt.rgba(0, 0, 0, 1.0)
    readonly property color textPrimary: fgNormal
    readonly property color textStrong: fgStrong
    readonly property color textSecondary: dark ? "#9C9CA2" : "#767676"
    readonly property color textMuted: dark ? "#727278" : "#A1A1A6"
    readonly property color textDisabled: dark ? "#5C5C61" : "#C2C2C7"
    readonly property color inverseText: "#FFFFFF"

    readonly property color iconNormal: fgNormal
    readonly property color iconStrong: fgStrong

    readonly property color systemAccent: D.DTK.palette.highlight
    readonly property color accentBackground: systemAccent
    readonly property color accentForeground: dark ? Qt.lighter(systemAccent, 1.18) : Qt.darker(systemAccent, 1.12)
    readonly property color accentSoft: Qt.rgba(systemAccent.r, systemAccent.g, systemAccent.b, dark ? 0.22 : 0.12)

    readonly property color success: dark ? "#00C853" : "#4CAF7D"
    readonly property color successSoft: dark ? "#143125" : "#E8F5EE"
    readonly property color warning: dark ? "#FF9800" : "#F0A050"
    readonly property color warningSoft: dark ? "#342514" : "#FFF1DF"
    readonly property color danger: dark ? "#F44336" : "#E05555"
    readonly property color dangerSoft: dark ? "#351918" : "#FDEBEC"

    readonly property color navItemHoverBg: dark ? Qt.rgba(1, 1, 1, 0.06) : Qt.rgba(0, 0, 0, 0.05)
    readonly property color navItemSelectedBg: Qt.rgba(systemAccent.r, systemAccent.g, systemAccent.b, dark ? 0.24 : 0.12)
    readonly property color navItemSelectedFg: accentForeground
    readonly property color navItemIconBg: dark ? Qt.rgba(1, 1, 1, 0.06) : Qt.rgba(0, 0, 0, 0.04)

    readonly property color sidebarBlurBlend: dark ? "#CC101010" : "#CCFFFFFF"
    readonly property color sidebarBlurFallback: dark ? "#101010" : "#FFFFFF"

    readonly property color dashboardHeroStart: Qt.rgba(systemAccent.r, systemAccent.g, systemAccent.b, dark ? 0.16 : 0.18)
    readonly property color dashboardHeroEnd: dark ? "#242424" : "#FFFFFF"
    readonly property color networkHeroStart: Qt.rgba(success.r, success.g, success.b, dark ? 0.14 : 0.16)
    readonly property color networkHeroEnd: dark ? "#242424" : "#FFFFFF"

    readonly property int radiusSm: 8
    readonly property int radiusMd: 14
    readonly property int radiusLg: 20
    readonly property int radiusXl: 28
    readonly property int radiusPill: 999

    readonly property int spacingXS: 4
    readonly property int spacingS: 8
    readonly property int spacingM: 10
    readonly property int spacingL: 20
    readonly property int spacingXL: 32
    readonly property int animFast: 120
    readonly property int animNormal: 200
    readonly property int animSlow: 320

    readonly property int bodySize: Qt.application.font.pixelSize > 0 ? Qt.application.font.pixelSize : 14
    readonly property int titleSize: 28
    readonly property int sectionTitleSize: 22
    readonly property int captionSize: 12
    readonly property int labelSize: 14

    function metricColor(percent) {
        if (percent > 80)
            return danger
        if (percent > 50)
            return warning
        return success
    }

    function storageColor(freePercent) {
        if (freePercent < 10)
            return danger
        if (freePercent < 20)
            return warning
        return accentBackground
    }

    function scoreColor(score) {
        if (score >= 90)
            return success
        if (score >= 70)
            return accentBackground
        if (score >= 50)
            return warning
        return danger
    }

    function scoreLabel(score) {
        if (score >= 90)
            return "状态极佳"
        if (score >= 70)
            return "状态良好"
        if (score >= 50)
            return "建议优化"
        return "存在风险"
    }

    function toneColor(name) {
        if (name === "danger")
            return danger
        if (name === "warning")
            return warning
        return success
    }

    function toneSoft(name) {
        if (name === "danger")
            return dangerSoft
        if (name === "warning")
            return warningSoft
        return successSoft
    }
}

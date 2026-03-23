import QtQuick
import org.deepin.dtk 1.0 as D
import ".."

Item {
    id: root

    property real value: 0
    property color tone: Theme.accentBackground
    property string primaryText: ""
    property string secondaryText: ""
    property bool showCenterText: true
    readonly property real diameter: Math.min(width, height)
    readonly property real safeTextWidth: Math.max(100, diameter - safeStrokeInset * 2 - 28)
    readonly property int primaryFontSize: Math.round(Math.max(32, Math.min(56, diameter * 0.22)))
    readonly property int secondaryFontSize: Math.round(Math.max(13, Math.min(18, diameter * 0.08)))
    property real lineWidth: Math.max(12, Math.round(diameter * 0.07))
    readonly property real effectiveLineWidth: Math.min(lineWidth, showCenterText ? 24 : 20)
    property real animatedValue: value
    readonly property real foregroundShadowBlur: Math.max(3, Math.round(effectiveLineWidth * 0.28))
    readonly property color foregroundShadowColor: Qt.rgba(root.tone.r, root.tone.g, root.tone.b, 0.16)
    readonly property real foregroundShadowInset: Math.max(4, Math.ceil(foregroundShadowBlur + 2))
    readonly property real safeStrokeInset: effectiveLineWidth / 2 + foregroundShadowInset

    implicitWidth: 240
    implicitHeight: 240

    Behavior on animatedValue {
        NumberAnimation {
            duration: Theme.animSlow
            easing.type: Easing.OutCubic
        }
    }

    Canvas {
        id: ringCanvas
        anchors.fill: parent

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()

            var centerX = width / 2
            var centerY = height / 2
            var radius = Math.max(0, Math.min(width, height) / 2 - root.safeStrokeInset)
            var start = -Math.PI / 2
            var end = start + (Math.PI * 2 * Math.max(0, Math.min(100, root.animatedValue)) / 100.0)

            ctx.lineCap = "round"
            ctx.lineWidth = root.effectiveLineWidth

            ctx.beginPath()
            ctx.strokeStyle = Theme.borderStrong
            ctx.arc(centerX, centerY, radius, 0, Math.PI * 2)
            ctx.stroke()

            ctx.beginPath()
            ctx.strokeStyle = root.tone
            ctx.shadowColor = root.foregroundShadowColor
            ctx.shadowBlur = root.foregroundShadowBlur
            ctx.shadowOffsetX = 0
            ctx.shadowOffsetY = 0
            ctx.arc(centerX, centerY, radius, start, end)
            ctx.stroke()
            ctx.shadowColor = "transparent"
            ctx.shadowBlur = 0
        }
    }

    Item {
        anchors.fill: parent

        Column {
            anchors.centerIn: parent
            width: root.safeTextWidth
            spacing: Theme.spacingXS

            MetricValueLabel {
                visible: root.showCenterText
                anchors.horizontalCenter: parent.horizontalCenter
                valueText: root.primaryText.length > 0 ? root.primaryText : Math.round(root.animatedValue).toString()
                valueSize: root.primaryFontSize
                unitSize: Math.max(12, Math.round(root.primaryFontSize / 2))
                textColor: Theme.textStrong
            }

            D.Label {
                visible: root.showCenterText && text.length > 0
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: root.secondaryText
                wrapMode: Text.WordWrap
                font.pixelSize: root.secondaryFontSize
                color: Theme.textSecondary
            }
        }
    }

    onValueChanged: animatedValue = value
    onAnimatedValueChanged: ringCanvas.requestPaint()
    onWidthChanged: ringCanvas.requestPaint()
    onHeightChanged: ringCanvas.requestPaint()
    Component.onCompleted: ringCanvas.requestPaint()
}

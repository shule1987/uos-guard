import QtQuick
import QtQuick.Layouts
import org.deepin.dtk 1.0 as D
import ".."

SectionCard {
    id: root

    property var cpuSeries: []
    property var memorySeries: []
    property real revealProgress: 1
    readonly property var yTicks: [100, 75, 50, 25, 0]
    readonly property var xLabels: ["60 秒前", "45 秒前", "30 秒前", "15 秒前", "现在"]

    implicitHeight: 398

    function restartAnimation() {
        revealProgress = 0
        Qt.callLater(function() {
            revealProgress = 1
            chartCanvas.requestPaint()
        })
    }

    Behavior on revealProgress {
        NumberAnimation {
            duration: Theme.animSlow
            easing.type: Easing.OutCubic
        }
    }

    ColumnLayout {
        width: parent.width
        spacing: Theme.spacingM

        RowLayout {
            width: parent.width

            D.Label {
                text: "实时性能监控"
                font.pixelSize: Theme.sectionTitleSize
                font.weight: Font.Normal
                color: Theme.textStrong
                Layout.fillWidth: true
            }

            Row {
                spacing: Theme.spacingM

                Row {
                    spacing: Theme.spacingM

                    Rectangle {
                        width: 12
                        height: 12
                        radius: 6
                        color: Theme.accentBackground
                    }

                    D.Label {
                        text: "CPU"
                        color: Theme.textSecondary
                        font.pixelSize: Theme.captionSize + 1
                    }
                }

                Row {
                    spacing: Theme.spacingM

                    Rectangle {
                        width: 12
                        height: 12
                        radius: 6
                        color: Theme.warning
                    }

                    D.Label {
                        text: "内存"
                        color: Theme.textSecondary
                        font.pixelSize: Theme.captionSize + 1
                    }
                }
            }
        }

        D.Label {
            text: "Y 轴: 占用率 (%)    X 轴: 时间"
            color: Theme.textSecondary
            font.pixelSize: Theme.captionSize + 1
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Theme.spacingM

            Item {
                Layout.preferredWidth: 44
                Layout.fillHeight: true

                Repeater {
                    model: root.yTicks

                    D.Label {
                        required property int index
                        required property int modelData

                        x: 0
                        width: parent.width - Theme.spacingS
                        y: Math.round(index * (parent.height - height) / Math.max(1, root.yTicks.length - 1))
                        horizontalAlignment: Text.AlignRight
                        text: modelData + "%"
                        color: Theme.textSecondary
                        font.pixelSize: Theme.captionSize
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Theme.spacingS

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    implicitHeight: 260

                    Canvas {
                        id: chartCanvas

                        anchors.fill: parent
                        renderTarget: Canvas.Image

                        function toneWithAlpha(tone, alpha) {
                            return Qt.rgba(tone.r, tone.g, tone.b, alpha)
                        }

                        function drawSeriesPath(ctx, values, step) {
                            for (let i = 0; i < values.length; ++i) {
                                const x = i * step
                                const y = height - (Math.max(0, Math.min(100, values[i])) / 100.0) * height
                                if (i === 0)
                                    ctx.moveTo(x, y)
                                else
                                    ctx.lineTo(x, y)
                            }
                        }

                        function drawSeries(ctx, values, tone) {
                            if (!values.length)
                                return

                            const step = width / Math.max(1, values.length - 1)
                            const endX = (values.length - 1) * step
                            const fillGradient = ctx.createLinearGradient(0, 0, 0, height)
                            fillGradient.addColorStop(0, toneWithAlpha(tone, 0.28))
                            fillGradient.addColorStop(1, toneWithAlpha(tone, 0.03))

                            const lineGradient = ctx.createLinearGradient(0, 0, 0, height)
                            lineGradient.addColorStop(0, toneWithAlpha(tone, 1.0))
                            lineGradient.addColorStop(1, toneWithAlpha(tone, 0.58))

                            ctx.save()
                            ctx.beginPath()
                            ctx.rect(0, 0, width * root.revealProgress, height)
                            ctx.clip()

                            ctx.beginPath()
                            drawSeriesPath(ctx, values, step)
                            ctx.lineTo(endX, height)
                            ctx.lineTo(0, height)
                            ctx.closePath()
                            ctx.fillStyle = fillGradient
                            ctx.fill()

                            ctx.beginPath()
                            ctx.lineWidth = 3
                            ctx.lineCap = "round"
                            ctx.lineJoin = "round"
                            ctx.strokeStyle = lineGradient
                            ctx.shadowColor = toneWithAlpha(tone, 0.20)
                            ctx.shadowBlur = 12
                            ctx.shadowOffsetX = 0
                            ctx.shadowOffsetY = 0
                            drawSeriesPath(ctx, values, step)
                            ctx.stroke()
                            ctx.shadowColor = "transparent"
                            ctx.shadowBlur = 0
                            ctx.restore()
                        }

                        onPaint: {
                            const ctx = getContext("2d")
                            ctx.reset()

                            ctx.strokeStyle = Theme.divider
                            ctx.lineWidth = 1

                            for (let i = 0; i < root.yTicks.length; ++i) {
                                const y = i * height / Math.max(1, root.yTicks.length - 1)
                                ctx.beginPath()
                                ctx.moveTo(0, y)
                                ctx.lineTo(width, y)
                                ctx.stroke()
                            }

                            for (let j = 0; j < root.xLabels.length; ++j) {
                                const x = j * width / Math.max(1, root.xLabels.length - 1)
                                ctx.beginPath()
                                ctx.moveTo(x, 0)
                                ctx.lineTo(x, height)
                                ctx.stroke()
                            }

                            drawSeries(ctx, root.cpuSeries, Theme.accentBackground)
                            drawSeries(ctx, root.memorySeries, Theme.warning)
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Repeater {
                        model: root.xLabels

                        D.Label {
                            required property int index
                            required property string modelData

                            Layout.fillWidth: true
                            horizontalAlignment: index === 0 ? Text.AlignLeft
                                                          : index === root.xLabels.length - 1 ? Text.AlignRight
                                                          : Text.AlignHCenter
                            text: modelData
                            color: Theme.textSecondary
                            font.pixelSize: Theme.captionSize
                        }
                    }
                }
            }
        }
    }

    onRevealProgressChanged: chartCanvas.requestPaint()
    onCpuSeriesChanged: restartAnimation()
    onMemorySeriesChanged: restartAnimation()
    onWidthChanged: chartCanvas.requestPaint()
    onHeightChanged: chartCanvas.requestPaint()
    Component.onCompleted: chartCanvas.requestPaint()
}

/**
 * Created on 2025/8/1
 */
package ohos_app_cangjie_entry.views

import std.math.*
import ohos.base.*
import std.format.*
import encoding.json.*
import ohos.component.*
import ohos.state_manage.*
import std.collection.ArrayList
import ohos.state_macro_manage.*
import ohos.resource_manager.ResourceManager
import ohos_app_cangjie_entry.models.TimeLineDataPoint
import ohos_app_cangjie_entry.constants.StyleConstants
import std.sync.Timer
import std.time.Duration
import ohos.hilog.Hilog
import ohos.concurrency.launch

@Component
public class TimeLineChart {
    @StorageProp['resMgr']
    let resourceManager: Option<ResourceManager> = Option.None

    @State var displayData: ObservedArrayList<TimeLineDataPoint> = ObservedArrayList<TimeLineDataPoint>()
    
    private let fullData: ArrayList<TimeLineDataPoint> = ArrayList<TimeLineDataPoint>()

    private var updateTimer: Option<Timer> = Option.None

    private var currentIndex: Int64 = 0

    private let context = CanvasRenderingContext2D(RenderingContextSettings(antialias: true))
    
    private let paddingTop: Float64 = 20.0
    private let paddingBottom: Float64 = 20.0
    private let paddingLeft: Float64 = 40.0
    private let paddingRight: Float64 = 40.0
    private let canvasWidth: Float64 = 340.0
    private let canvasHeight: Float64 = 200.0
    private let SMOOTHING_FACTOR: Float64 = 6.0
    
    private var yesterdayClose: Float64 = 0.0
    private var yAxisMax: Float64 = 0.0
    private var yAxisMin: Float64 = 0.0
    
    protected override func aboutToAppear() {
        this.loadFullData()

        if (this.fullData.size > 0) {
            this.displayData.append(this.fullData[0])
            this.yesterdayClose = this.fullData[0].price
            this.calculateBoundaries()
            this.startTimer()
        }
    }

    protected override func aboutToDisappear() {
        match(this.updateTimer) {
            case Some(t) => t.cancel()
            case None => ()
        }
        this.updateTimer = Option.None
    }

    func build() {
        Canvas(this.context)
            .height(canvasHeight)
            .width(StyleConstants.FULL_WIDTH)
            .onReady {
                this.drawChart()
            }
    }

    private func startTimer() {
        this.updateTimer = Option.Some(Timer.repeat(Duration.second * 5, Duration.second * 5, { =>
            launch {
                this.updateChartData()
            }
        }))
    }

    private func updateChartData() {
        if (this.currentIndex < this.fullData.size - 1) {
            this.currentIndex += 1
            this.displayData.append(this.fullData[this.currentIndex])
            this.calculateBoundaries()
            this.drawChart()
        } else {
            match(this.updateTimer) {
                case Some(timer) => timer.cancel()
                case None => ()
            }
        }
    }

    private func loadFullData() {
        match (this.resourceManager) {
            case Some(resMgr) =>
                let rawFile = resMgr.getRawFileContent('MockTimeLineData.json')
                let jsonStr = String.fromUtf8(rawFile)
                let jsonVal = JsonValue.fromStr(jsonStr)

                match(jsonVal.asObject().get('timeLineData')) {
                    case Some(arrVal) =>
                        let dataArray = arrVal.asArray()
                        for (itemVal in dataArray.getItems()) {
                            let itemObj = itemVal.asObject()
                            let time = itemObj.get('time')?.asString().getValue() ?? "00:00"
                            let price = itemObj.get('price')?.asFloat().getValue() ?? 0.0
                            let volume = itemObj.get('volume')?.asInt().getValue() ?? 0
                            let change = itemObj.get('change')?.asFloat().getValue() ?? 0.0
                            let avgPrice = itemObj.get('avgPrice')?.asFloat().getValue() ?? 0.0
                            fullData.append(TimeLineDataPoint(time, price, volume, change, avgPrice))
                        }
                    case None => ()
                }
            case None => ()
        }
    }
    
    private func calculateBoundaries() {
        if(displayData.size == 0) {
            return
        }

        var maxPrice = this.yesterdayClose
        var minPrice = this.yesterdayClose
        for (point in this.displayData.get()) {
            maxPrice = max(maxPrice, point.price)
            minPrice = min(minPrice, point.price)
        }
        let delta = max(abs(maxPrice - this.yesterdayClose), abs(minPrice - this.yesterdayClose))
        let bufferedDelta = if (delta == 0.0) { 1.0 } else { delta * 1.1 }
        this.yAxisMax = this.yesterdayClose + bufferedDelta
        this.yAxisMin = this.yesterdayClose - bufferedDelta
    }

    private func drawChart() {
        this.context.clearRect(0, 0, Int64(canvasWidth), Int64(canvasHeight))
        if (this.displayData.size == 0) {
            return
        }

        this.drawGridAndAxes(canvasWidth, canvasHeight)
        this.drawLines(canvasWidth, canvasHeight)
    }

    private func drawGridAndAxes(width: Float64, height: Float64) {
        let chartWidth = width - this.paddingLeft - this.paddingRight
        let chartHeight = height - this.paddingTop - this.paddingBottom

        this.context.font(size: 10.fp, family: "sans-serif")

        let labelsCount = 5
        for (i in 0..labelsCount) {
            let y = this.paddingTop + (Float64(i) / Float64(labelsCount - 1)) * chartHeight

            let priceValue = this.yAxisMax - (Float64(i) / Float64(labelsCount - 1)) * (this.yAxisMax - this.yAxisMin)
            let percentValue = if (this.yesterdayClose == 0.0) { 0.0 } else { (priceValue / this.yesterdayClose - 1.0) * 100.0 }

            this.context.strokeStyle(Color(0xeeeeee))
            if (i == (labelsCount - 1) / 2) {
                this.context.lineWidth(2)
                this.context.lineDash([10, 6])
            } else {
                this.context.lineWidth(1)
                this.context.lineDash([0, 0])
            }

            this.context.beginPath()
            this.context.moveTo(this.paddingLeft, y)
            this.context.lineTo(this.paddingLeft + chartWidth, y)
            this.context.stroke()

            this.context.fillStyle(StyleConstants.GRAY_COLOR)

            this.context.textAlign(TextAlignStyle.End)
            this.context.fillText(priceValue.toFixed(2), this.paddingLeft - 5.0, y + 4.0)

            this.context.textAlign(TextAlignStyle.Start)
            this.context.fillText(percentValue.toPercent(), width - this.paddingRight + 5.0, y + 4.0)
        }
        this.context.lineDash([0, 0])

        this.context.fillStyle(StyleConstants.GRAY_COLOR)
        this.context.textAlign(TextAlignStyle.Start)
        this.context.fillText("09:30", this.paddingLeft, height - 5.0)
        this.context.textAlign(TextAlignStyle.Center)
        this.context.fillText("11:30/13:00", this.paddingLeft + chartWidth / 2.0, height - 5.0)
        this.context.textAlign(TextAlignStyle.End)
        this.context.fillText("15:00", width - this.paddingRight, height - 5.0)
    }

    private func drawLines(width: Float64, height: Float64) {
        let chartWidth = width - this.paddingLeft - this.paddingRight
        let chartHeight = height - this.paddingTop - this.paddingBottom

        if (displayData.size == 0) { return }

        let yRange = this.yAxisMax - this.yAxisMin
        if (yRange <= 0.0) { return }

        let totalPoints = this.fullData.size
        let points: ArrayList<Array<Float64>> = ArrayList<Array<Float64>>()
        for (i in 0..displayData.size) {
            let x = this.paddingLeft + (Float64(i) / Float64(totalPoints - 1)) * chartWidth
            let y = this.paddingTop + (1.0 - (displayData[i].price - this.yAxisMin) / yRange) * chartHeight
            points.append([x, y])
        }

        if (points.size < 2) {
            this.context.fillStyle(Color(0x0078f9))
            this.context.beginPath()
            this.context.arc(points[0][0], points[0][1], 2.0, 0.0, 6.283)
            this.context.fill()
            return
        }

        this.context.fillStyle(Color(0x80e6f2ff))
        this.context.beginPath()
        this.context.moveTo(points[0][0], points[0][1])

        for (i in 0..points.size - 1) {
            let p0 = if (i > 0) { points[i - 1] } else { points[i] }
            let p1 = points[i]
            let p2 = points[i + 1]
            let p3 = if (i < points.size - 2) { points[i + 2] } else { p2 }

            let cp1x = p1[0] + (p2[0] - p0[0]) / SMOOTHING_FACTOR
            let cp1y = p1[1] + (p2[1] - p0[1]) / SMOOTHING_FACTOR
            let cp2x = p2[0] - (p3[0] - p1[0]) / SMOOTHING_FACTOR
            let cp2y = p2[1] - (p3[1] - p1[1]) / SMOOTHING_FACTOR

            this.context.bezierCurveTo(cp1x, cp1y, cp2x, cp2y, p2[0], p2[1])
        }

        this.context.lineTo(points[points.size - 1][0], height - this.paddingBottom)
        this.context.lineTo(points[0][0], height - this.paddingBottom)
        this.context.closePath()
        this.context.fill()

        this.context.strokeStyle(Color(0x0078f9))
        this.context.lineWidth(1)
        this.context.beginPath()
        this.context.moveTo(points[0][0], points[0][1])

        for (i in 0..points.size - 1) {
            let p0 = if (i > 0) { points[i - 1] } else { points[i] }
            let p1 = points[i]
            let p2 = points[i + 1]
            let p3 = if (i < points.size - 2) { points[i + 2] } else { p2 }

            let cp1x = p1[0] + (p2[0] - p0[0]) / SMOOTHING_FACTOR
            let cp1y = p1[1] + (p2[1] - p0[1]) / SMOOTHING_FACTOR
            let cp2x = p2[0] - (p3[0] - p1[0]) / SMOOTHING_FACTOR
            let cp2y = p2[1] - (p3[1] - p1[1]) / SMOOTHING_FACTOR

            this.context.bezierCurveTo(cp1x, cp1y, cp2x, cp2y, p2[0], p2[1])
        }
        this.context.stroke()

        let lastPointX = points[points.size - 1][0]
        let lastPointY = points[points.size - 1][1]

        this.context.strokeStyle(Color(0xffa500))
        this.context.lineWidth(2)
        this.context.lineDash([10, 6])
        this.context.beginPath()
        this.context.moveTo(this.paddingLeft, lastPointY)
        this.context.lineTo(this.paddingLeft + chartWidth, lastPointY)
        this.context.stroke()
        this.context.lineDash([0, 0])

        this.context.fillStyle(Color(0x0078f9))
        this.context.beginPath()
        this.context.arc(lastPointX, lastPointY, 4.0, 0.0, 6.283)
        this.context.fill()
    }
}

extend Float64 {
    func toFixed(digits: Int64): String {
        "${this.format(".2")}"
    }

    func toPercent(): String {
        "${ if (this > 0.0) { "+" } else { "" } }${this.format(".2")}%"
    }
}
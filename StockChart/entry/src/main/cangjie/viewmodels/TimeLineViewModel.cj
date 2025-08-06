/**
 * Created on 2025/8/5
 */
package ohos_app_cangjie_entry.viewmodels

import std.math.*
import ohos.base.*
import std.format.*
import std.sync.Timer
import ohos.component.*
import ohos.hilog.Hilog
import std.time.Duration
import ohos.state_manage.*
import ohos.concurrency.launch
import encoding.json.JsonValue
import std.collection.ArrayList
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.models.*
import ohos.resource_manager.ResourceManager
import ohos_app_cangjie_entry.constants.StyleConstants

@Observed
public class TimeLineViewModel {
    @StorageProp['resMgr']
    let resourceManager: Option<ResourceManager> = Option.None

    @Publish public var displayNumberData: DisplayNumberData = DisplayNumberData()
    @Publish public var subtitle: String = "未开盘"

    public var yAxisMax: Float64 = 0.0
    public var yAxisMin: Float64 = 0.0
    public var yAxisMaxVolume: Int64 = 0
    public var displayData: ArrayList<TimeLineDataPoint> = ArrayList<TimeLineDataPoint>()
    public var yesterdayClose: Float64 = 0.0
    public var dataSize: Int64 = 0

    private let onChartDataChange: ArrayList<() -> Unit> = ArrayList<() -> Unit>()
    private let fullData = ArrayList<TimeLineDataPoint>()
    private var latestPoint: Option<TimeLineDataPoint> = Option.None
    private var updateTimer: Option<Timer> = Option.None
    private var currentIndex: Int64 = 0
    private var isUpdating: Bool = false
    private var dayHigh: Float64 = 0.0
    private var dayLow: Float64 = 0.0
    private var cumulativeVolume: Int64 = 0
    private var cumulativeTurnover: Float64 = 0.0

    public func addRedrawCallback(callback: () -> Unit) {
        this.onChartDataChange.append(callback)
    }

    public func startUpdating() {
        if (this.isUpdating) {
            return
        }
        isUpdating = true
        this.subtitle = "数据加载中..."

        this.loadFullData()

        if (this.fullData.size > 0) {
            this.yesterdayClose = this.fullData[0].price
            this.currentIndex = 0
            this.displayData.clear()
            let firstPoint = this.fullData[0]
            this.dayHigh = firstPoint.price
            this.dayLow = firstPoint.price
            this.cumulativeVolume = firstPoint.volume
            this.cumulativeTurnover = firstPoint.avgPrice * Float64(firstPoint.volume)
            this.displayData.append(firstPoint)
            this.latestPoint = Option.Some(firstPoint)
            this.calculateBoundaries()
            this.calculateVolumeMax()
            this.subtitle = "更新于 ${firstPoint.time}"
            this.updateDisplayNumbers(firstPoint)
            for (callback in this.onChartDataChange) {
                callback()
            }
            this.startTimer()
        }
    }

    public func stopUpdating() {
        match(this.updateTimer) {
            case Some(t) => t.cancel()
            case None => ()
        }
        match(this.latestPoint) {
            case Some(p) => this.subtitle = "已收盘 ${p.time}"
            case None => this.subtitle = "已收盘"
        }
        this.updateTimer = Option.None
        this.isUpdating = false
    }

    private func startTimer() {
        this.isUpdating = true
        this.updateTimer = Option.Some(Timer.repeat(Duration.second * 2, Duration.second * 2, { =>
            launch {
                this.updateChartData()
            }
        }))
    }

    private func updateChartData() {
        if (this.currentIndex < this.fullData.size - 1) {
            this.currentIndex += 1
            let nextPoint = this.fullData[this.currentIndex]
            this.dayHigh = max(this.dayHigh, nextPoint.price)
            this.dayLow = min(this.dayLow, nextPoint.price)
            this.cumulativeVolume += nextPoint.volume
            this.cumulativeTurnover += nextPoint.avgPrice * Float64(nextPoint.volume)
            this.displayData.append(nextPoint)
            this.latestPoint = Option.Some(nextPoint)
            this.calculateBoundaries()
            this.calculateVolumeMax()
            this.subtitle = "更新于 ${nextPoint.time}"
            this.updateDisplayNumbers(nextPoint)
            for (callback in this.onChartDataChange) {
                callback()
            }
        } else {
            this.stopUpdating()
        }
    }

    private func calculateVolumeMax() {
        if(displayData.isEmpty()) { return }
        var maxVolume: Int64 = 0
        for (point in this.displayData) {
            maxVolume = max(maxVolume, point.volume)
        }
        this.yAxisMaxVolume = maxVolume
    }

    private func updateDisplayNumbers(point: TimeLineDataPoint) {
        let price = point.price
        let change = point.change

        let yesterdayClose = price - change
        let changePercent = if (yesterdayClose == 0.0) { 0.0 } else { (change / yesterdayClose) * 100.0 }
        let dataColor = if (change >= 0.0) { StyleConstants.INCREASE_COLOR } else { StyleConstants.DECREASE_COLOR }

        let amplitude = if (yesterdayClose == 0.0) { 0.0 } else { (this.dayHigh - this.dayLow) / yesterdayClose * 100.0 }

        let data = DisplayNumberData(
            priceText: "${price.format(".2")}",
            changeText: "${change.format("+.2")}",
            percentText: "${changePercent.format("+.2") + "%"}",
            dataColor: dataColor,
            volumeText: "${(Float64(this.cumulativeVolume) / 1000000.0).format(".2")}万手",
            turnoverText: "${(this.cumulativeTurnover / 100000000.0).format(".2")}亿",
            amplitudeText: "${amplitude.format(".2")}%"
        )

        this.displayNumberData = data
    }

    private func calculateBoundaries() {
        if(displayData.isEmpty()) { return }

        var maxPrice = this.yesterdayClose
        var minPrice = this.yesterdayClose
        for (point in this.displayData) {
            maxPrice = max(maxPrice, point.price)
            minPrice = min(minPrice, point.price)
        }
        let delta = max(abs(maxPrice - this.yesterdayClose), abs(minPrice - this.yesterdayClose))
        let bufferedDelta = if (delta == 0.0) { 1.0 } else { delta * 1.2 }
        this.yAxisMax = this.yesterdayClose + bufferedDelta
        this.yAxisMin = this.yesterdayClose - bufferedDelta
    }

    private func loadFullData() {
        if(!this.fullData.isEmpty()) { return }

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
                        this.dataSize = fullData.size
                    case None => Hilog.error(0, "ViewModel", "Failed to parse timeLineData array")
                }
            case None => Hilog.error(0, "ViewModel", "Resource Manager is not available")
        }
    }
}
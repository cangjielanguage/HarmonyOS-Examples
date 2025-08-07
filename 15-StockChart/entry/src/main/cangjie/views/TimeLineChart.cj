/**
 * Created on 2025/8/1
 */
package ohos_app_cangjie_entry.views

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import std.collection.ArrayList
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.models.*
import ohos_app_cangjie_entry.constants.StyleConstants
import ohos_app_cangjie_entry.viewmodels.TimeLineViewModel

@Component
public class TimeLineChart {
    @LocalStorageLink['timeLineViewModel']
    var viewModel: TimeLineViewModel = TimeLineViewModel()

    private let context = CanvasRenderingContext2D(RenderingContextSettings(antialias: true))
    private let canvasWidth: Float64 = StyleConstants.CANVAS_WIDTH
    private let canvasHeight: Float64 = 240.0
    private let SMOOTHING_FACTOR: Float64 = 6.0

    func build() {
        Canvas(this.context)
            .height(canvasHeight)
            .width(StyleConstants.FULL_WIDTH)
            .onReady {
                this.viewModel.addRedrawCallback { =>
                    this.drawChart()
                }
                this.drawChart()
            }
    }

    private func drawChart() {
        this.context.clearRect(0, 0, Int64(canvasWidth), Int64(canvasHeight))
        if (this.viewModel.displayData.size == 0) {
            return
        }
        let dims = ChartDimensions(canvasWidth, canvasHeight)
        this.context.drawGrid(dims, 5, 5)
        this.drawLines(dims)
        this.drawAxes(dims)
    }

    private func drawAxes(dims: ChartDimensions) {
        this.context.font(size: 10.fp, family: "sans-serif")
        this.context.fillStyle(StyleConstants.GRAY_COLOR)

        let labelsCount = 2
        for (i in 0..labelsCount) {
            let y = dims.paddingTop + (Float64(i) / Float64(labelsCount - 1)) * dims.chartHeight
            let priceValue = this.viewModel.yAxisMax - (Float64(i) / Float64(labelsCount - 1)) * (this.viewModel.yAxisMax - this.viewModel.yAxisMin)
            let percentValue = if (this.viewModel.yesterdayClose == 0.0) { 0.0 } else { (priceValue / this.viewModel.yesterdayClose - 1.0) * 100.0 }

            let yOffset = if (i == 0) { 6.0 } else { -6.0 }
            this.context.drawText(priceValue.toFixed(2), dims.paddingLeft, y + 4.0 + yOffset, TextAlignStyle.Start)
            this.context.drawText(percentValue.toPercent(), canvasWidth - dims.paddingRight, y + 4.0 + yOffset, TextAlignStyle.End)
        }

        this.context.drawText("09:30", dims.paddingLeft, canvasHeight - 5.0, TextAlignStyle.Start)
        this.context.drawText("11:30/13:00", dims.paddingLeft + dims.chartWidth / 2.0, canvasHeight - 5.0, TextAlignStyle.Center)
        this.context.drawText("15:00", canvasWidth - dims.paddingRight, canvasHeight - 5.0, TextAlignStyle.End)
    }

    private func drawLines(dims: ChartDimensions) {
        let displayData = this.viewModel.displayData
        if (displayData.size == 0) { return }

        let yRange = this.viewModel.yAxisMax - this.viewModel.yAxisMin
        if (yRange <= 0.0) { return }

        let totalPoints = this.viewModel.dataSize
        let points: ArrayList<Array<Float64>> = this.mapDataToCanvasPoints(displayData, totalPoints, yRange, dims)
        if (points.isEmpty()) { return }

        this.context.drawSmoothArea(
            points,
            canvasHeight - dims.paddingBottom,
            Color(0x80e6f2ff),
            Color(0x0078f9),
            1.0,
            SMOOTHING_FACTOR
        )

        let lastPoint = points[points.size - 1]

        this.context.strokeStyle(Color(0xffa500))
        this.context.drawLine(
            dims.paddingLeft, lastPoint[1],
            dims.paddingLeft + dims.chartWidth, lastPoint[1],
            dash: [10.0, 6.0], width: 2.0)

        this.context.fillStyle(Color(0x0078f9))
        this.context.drawCircle(lastPoint[0], lastPoint[1], 4.0, true)
    }

    private func mapDataToCanvasPoints(displayData: ArrayList<TimeLineDataPoint>, totalPoints: Int64, yRange: Float64, dims: ChartDimensions) {
        let points: ArrayList<Array<Float64>> = ArrayList<Array<Float64>>()
        for (i in 0..displayData.size) {
            let x = dims.paddingLeft + (Float64(i) / Float64(totalPoints - 1)) * dims.chartWidth
            let y = dims.paddingTop + (1.0 - (displayData[i].price - this.viewModel.yAxisMin) / yRange) * dims.chartHeight
            points.append([x, y])
        }
        return points
    }
}

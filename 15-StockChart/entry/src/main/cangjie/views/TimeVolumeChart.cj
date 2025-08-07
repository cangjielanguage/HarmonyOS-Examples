/**
 * Created on 2025/8/6
 */
package ohos_app_cangjie_entry.views

import std.math.*
import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.models.ChartDimensions
import ohos_app_cangjie_entry.constants.StyleConstants
import ohos_app_cangjie_entry.viewmodels.TimeLineViewModel

@Component
public class TimeVolumeChart {
    @LocalStorageLink['timeLineViewModel']
    var viewModel: TimeLineViewModel = TimeLineViewModel()

    private let context = CanvasRenderingContext2D(RenderingContextSettings(antialias: true))
    private let canvasWidth: Float64 = StyleConstants.CANVAS_WIDTH
    private let canvasHeight: Float64 = 120.0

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
        this.context.drawGrid(dims, 3, 5)
        this.drawVolumeBars(dims)
    }

    private func drawVolumeBars(dims: ChartDimensions) {
        let displayData = this.viewModel.displayData
        if (displayData.size < 1) { return }

        let maxVolume = this.viewModel.yAxisMaxVolume
        if (maxVolume <= 0) { return }

        let totalPoints = this.viewModel.dataSize
        let pointSlotWidth = dims.chartWidth / Float64(max(1, totalPoints - 1))
        let barWidth = pointSlotWidth / 2.0

        for (i in 0..displayData.size) {
            let point = displayData[i]

            let previousPrice = if (i > 0) { displayData[i - 1].price } else { this.viewModel.yesterdayClose }
            let barColor = if (point.price >= previousPrice) { StyleConstants.INCREASE_COLOR } else { StyleConstants.DECREASE_COLOR }
            this.context.fillStyle(barColor)

            let xCenter = dims.paddingLeft + (Float64(i) / Float64(max(1, totalPoints - 1))) * dims.chartWidth
            let x = xCenter - barWidth / 2.0

            let barHeight = (Float64(point.volume) / Float64(maxVolume)) * dims.chartHeight

            let finalBarHeight = max(1.0, barHeight)
            let y = canvasHeight - dims.paddingBottom - finalBarHeight

            if (point.volume > 0) {
                this.context.fillRect(x, y, barWidth, finalBarHeight)
            }
        }
    }
}
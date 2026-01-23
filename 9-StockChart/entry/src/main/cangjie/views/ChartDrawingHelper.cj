/**
 * Created on 2026/1/22
 */
package ohos_app_cangjie_entry.views

import kit.ArkUI.*
import ohos.base.*
import ohos_app_cangjie_entry.models.ChartDimensions
import ohos_app_cangjie_entry.constants.StyleConstants

public class ChartDrawingHelper {
    private let ctx: CanvasRenderingContext2D
    private let dims: ChartDimensions

    public init(ctx: CanvasRenderingContext2D, dims: ChartDimensions) {
        this.ctx = ctx
        this.dims = dims
    }

    public func drawYAxisLabels(labels: Array<(text: String, y: Float64)>, align: TextAlign, xOffset: Float64) {
        ctx.font = Some(toFontString(StyleConstants.AXIS_LABEL_FONT_SIZE))
        ctx.fillStyle = Some(StyleConstants.GRAY_COLOR)

        for (label in labels) {
            ctx.drawText(label[0], xOffset, label[1], align)
        }
    }

    public func drawXAxisLabels(labels: Array<(text: String, x: Float64, align: TextAlign)>, y: Float64) {
        ctx.font = Some(toFontString(StyleConstants.AXIS_LABEL_FONT_SIZE))
        ctx.fillStyle = Some(StyleConstants.GRAY_COLOR)

        for (label in labels) {
            ctx.drawText(label[0], label[1], y, label[2])
        }
    }

    public func prepareBackground(rows: Int64, cols: Int64) {
        let width = Float64(Int64(dims.paddingLeft + dims.chartWidth + dims.paddingRight) + 1)
        let height = Float64(Int64(dims.paddingTop + dims.chartHeight + dims.paddingBottom) + 1)
        ctx.clearRect(0.0, 0.0, width, height)
        ctx.drawGrid(dims, rows, cols)
    }

    private func toFontString(length: Length): String {
        let unitSuffix = match (length.unitType) {
            case LengthUnit.Px => "px"
            case LengthUnit.Vp => "vp"
            case LengthUnit.Fp => "fp"
            case LengthUnit.Percent => "%"
            case LengthUnit.Lpx => "lpx"
            case _ => "vp"
        }
        "${length.value}${unitSuffix} sans-serif"
    }
}
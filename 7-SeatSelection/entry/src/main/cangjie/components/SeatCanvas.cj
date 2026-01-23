/**
 * Created on 2025/7/22
 */
package ohos_app_cangjie_entry.components

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_entry.constants.*
import ohos_app_cangjie_entry.constants.*
import ohos_app_cangjie_entry.view_model.SeatSelection

@Component
public class SeatCanvas {
    @LocalStorageLink["viewModel"]
    var viewModel: SeatSelection = SeatSelection()

    private let context = CanvasRenderingContext2D(RenderingContextSettings(antialias: true))

    private let RECT_SIZE = StyleConstants.MATRIX_RECT_SIZE
    private let RECT_SPACE = StyleConstants.MATRIX_SPACE
    
    protected override func aboutToAppear() {
        viewModel.initSeatState()
        viewModel.setPromptAction(this.getUIContext().getPromptAction())
        viewModel.setRedrawCallback { seatInfo, seatType =>
            this.drawSeat(seatInfo.row, seatInfo.col, seatType)
        }
    }

    func build() {
        Canvas(this.context)
            .margin(left: 20)
            .backgroundColor(StyleConstants.BACKGROUND_COLOR)
            .onClick ({ evt => this.viewModel.handleCanvasClick(evt) })
            .height(DataConstants.SEATS.size * (RECT_SIZE + RECT_SPACE) - RECT_SPACE + (StyleConstants.CANVAS_PADDING * 2))
            .width(DataConstants.SEATS[0].size * (RECT_SIZE + RECT_SPACE) - RECT_SPACE + (StyleConstants.CANVAS_PADDING * 2))
            .onReady ({
                =>
                this.drawAllSeats()
            })
    }

    private func drawAllSeats() {
        this.context.clearRect(0.0, 0.0, 1000.0, 1000.0)

        for (x in 0..this.viewModel.seatsState.size) {
            for (y in 0..this.viewModel.seatsState[x].size) {
                this.drawSeat(x, y, this.viewModel.seatsState[x][y])
            }
        }
    }

    private func drawSeat(row: Int64, col: Int64, seatType: SEAT_TYPE) {
        let xPos = Float64(col * (RECT_SIZE + RECT_SPACE) + StyleConstants.CANVAS_PADDING)
        let yPos = Float64(row * (RECT_SIZE + RECT_SPACE) + StyleConstants.CANVAS_PADDING)
        let rectSize = Float64(RECT_SIZE)

        this.context.lineWidth = 1.3
        this.context.fillStyle = StyleConstants.FILL_COLOR[seatType]
        this.context.strokeStyle = StyleConstants.STROKE_COLOR[seatType]

        this.context.beginPath()
        this.context.moveTo(xPos + 4.0, yPos)
        this.context.lineTo(xPos + rectSize - 4.0, yPos)
        this.context.quadraticCurveTo(xPos + rectSize, yPos, xPos + rectSize, yPos + 4.0)
        this.context.lineTo(xPos + rectSize, yPos + rectSize - 4.0)
        this.context.quadraticCurveTo(xPos + rectSize, yPos + rectSize, xPos + rectSize - 4.0, yPos + rectSize)
        this.context.lineTo(xPos + 4.0, yPos + rectSize)
        this.context.quadraticCurveTo(xPos, yPos + rectSize, xPos, yPos + rectSize - 4.0)
        this.context.lineTo(xPos, yPos + 4.0)
        this.context.quadraticCurveTo(xPos, yPos, xPos + 4.0, yPos)
        this.context.closePath()
        
        this.context.fill()
        this.context.stroke()
        
        if (seatType == SELECTED) {
            let img = ImageBitmap("resource://RAWFILE/selected.png")
            this.context.drawImage(img, xPos + 6.0, yPos + 6.0, 12.0, 12.0)
        }
    }
}

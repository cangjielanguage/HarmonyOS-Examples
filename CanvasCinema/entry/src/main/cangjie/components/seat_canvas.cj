/**
 * Created on 2025/7/22
 */
package ohos_app_cangjie_entry.components

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.view_model.SeatSelection
import ohos_app_cangjie_entry.constants.*
import std.math.floor

@Component
public class SeatCanvas {
    @LocalStorageLink['viewModel']
    var viewModel: SeatSelection = SeatSelection()

    @State
    @Watch[onSeatStateChange]
    var redrawTrigger: Int64 = 0

    private let context = CanvasRenderingContext2D(RenderingContextSettings(antialias: true))

    private let RECT_SIZE = StyleConstants.MATRIX_RECT_SIZE
    private let RECT_SPACE = StyleConstants.MATRIX_SPACE
    
    protected override func aboutToAppear() {
        viewModel.initSeatState()
    }

    func build() {
        Canvas(this.context)
            .width(DataConstants.SEATS[0].size * (RECT_SIZE + RECT_SPACE) - RECT_SPACE + (StyleConstants.CANVAS_PADDING * 2))
            .height(DataConstants.SEATS.size * (RECT_SIZE + RECT_SPACE) - RECT_SPACE + (StyleConstants.CANVAS_PADDING * 2))
            .margin(left: 20)
            .backgroundColor(0xF0F0F0)
            .onReady {
                this.drawAllSeats()
                this.viewModel.setRedrawCallback {
                    this.redrawTrigger += 1
                }
            }
            .onClick { evt =>
                this.handleCanvasClick(evt)
            }
    }

    private func onSeatStateChange() {
        this.drawAllSeats()
    }

    private func drawAllSeats() {
        this.context.clearRect(0, 0, 1000, 1000)

        for (x in 0..this.viewModel.seatsState.size) {
            for (y in 0..this.viewModel.seatsState[x].size) {
                this.drawSeat(x, y, this.viewModel.seatsState[x][y])
            }
        }
    }

    private func drawSeat(row: Int64, col: Int64, seatType: SEAT_TYPE) {
        let xPos = col * (RECT_SIZE + RECT_SPACE) + StyleConstants.CANVAS_PADDING
        let yPos = row * (RECT_SIZE + RECT_SPACE) + StyleConstants.CANVAS_PADDING

        this.context.fillStyle(StyleConstants.FILL_COLOR[seatType])
        this.context.strokeStyle(StyleConstants.STROKE_COLOR[seatType])
        this.context.lineWidth(1.3)
        
        this.context.beginPath()
        this.context.moveTo(xPos + 4, yPos)
        this.context.lineTo(xPos + RECT_SIZE - 4, yPos)
        this.context.quadraticCurveTo(xPos + RECT_SIZE, yPos, xPos + RECT_SIZE, yPos + 4)
        this.context.lineTo(xPos + RECT_SIZE, yPos + RECT_SIZE - 4)
        this.context.quadraticCurveTo(xPos + RECT_SIZE, yPos + RECT_SIZE, xPos + RECT_SIZE - 4, yPos + RECT_SIZE)
        this.context.lineTo(xPos + 4, yPos + RECT_SIZE)
        this.context.quadraticCurveTo(xPos, yPos + RECT_SIZE, xPos, yPos + RECT_SIZE - 4)
        this.context.lineTo(xPos, yPos + 4)
        this.context.quadraticCurveTo(xPos, yPos, xPos + 4, yPos)
        this.context.closePath()
        
        this.context.fill()
        this.context.stroke()
        
        if (seatType == SELECTED) {
            let img = ImageBitmap("resource://RAWFILE/selected.png")
            this.context.drawImage(img, xPos + 6, yPos + 6, 12, 12)
        }
    }
    
    private func handleCanvasClick(evt: ClickEvent) {
        let gridCol = Int64(floor((evt.x - Float64(StyleConstants.CANVAS_PADDING)) / Float64(RECT_SIZE + RECT_SPACE)))
        let gridRow = Int64(floor((evt.y - Float64(StyleConstants.CANVAS_PADDING)) / Float64(RECT_SIZE + RECT_SPACE)))

        if (gridRow >= 0 && gridRow < this.viewModel.seatsState.size &&
            gridCol >= 0 && gridCol < this.viewModel.seatsState[gridRow].size) {

            let seatX = gridCol * (RECT_SIZE + RECT_SPACE) + StyleConstants.CANVAS_PADDING
            let seatY = gridRow * (RECT_SIZE + RECT_SPACE) + StyleConstants.CANVAS_PADDING

            let localX = evt.x - Float64(seatX)
            let localY = evt.y - Float64(seatY)

            if(localX >= 0.0 && localX <= Float64(RECT_SIZE) && localY >= 0.0 && localY <= Float64(RECT_SIZE)) {
                this.viewModel.handleSeatClick(SeatInfo(gridRow, gridCol))
            }
        }
    }
}

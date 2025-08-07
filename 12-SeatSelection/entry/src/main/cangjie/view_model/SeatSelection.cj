/**
 * Created on 2025/7/18
 */
package ohos_app_cangjie_entry.view_model

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos.prompt_action.PromptAction
import ohos_app_cangjie_entry.constants.*
import std.collection.ArrayList
import std.math.abs

@Observed
public class SeatSelection {
    @Publish
    public var seatsState: ObservedArrayList<ObservedArray<SEAT_TYPE>> = ObservedArrayList<ObservedArray<SEAT_TYPE>>()

    @Publish
    public var selectedSeats: ObservedArrayList<SeatInfo> = ObservedArrayList<SeatInfo>()

    private var onStateChangeCallback: Option<(SeatInfo, SEAT_TYPE) -> Unit> = Option.None

    public func setRedrawCallback(callback: (SeatInfo, SEAT_TYPE) -> Unit) {
        this.onStateChangeCallback = Option.Some(callback)
    }

    public func initSeatState() {
        if (!this.seatsState.isEmpty()) {
            return
        }
        for (row in DataConstants.SEATS) {
            seatsState.append(ObservedArray<SEAT_TYPE>(row.clone()))
        }
    }

    public func handleSeatClick(seatInfo: SeatInfo) {
        let row = seatInfo.row
        let col = seatInfo.col
        var newSeatType: SEAT_TYPE

        match (seatsState[row][col]) {
            case SOLD =>
                PromptAction.showToast(message: "该座位已经售出，请选择其他座位")
                return
            case SELECTED =>
                newSeatType = DataConstants.SEATS[row][col]
                seatsState[row][col] = newSeatType
                selectedSeats.removeIf {seat => seat == seatInfo}
            case _ =>
                newSeatType = SELECTED
                seatsState[row][col] = newSeatType
                selectedSeats.append(SeatInfo(row, col))
        }

        this.onStateChangeCallback?(seatInfo, newSeatType)
    }

    public func deleteSelected(seatInfo: SeatInfo) {
        selectedSeats.removeIf {seat => seat == seatInfo}
        let oldSeatType = DataConstants.SEATS[seatInfo.row][seatInfo.col]
        seatsState[seatInfo.row][seatInfo.col] = oldSeatType

        this.onStateChangeCallback?(seatInfo, oldSeatType)
    }

    public func soldSelected() {
        for (seat in selectedSeats.get()) {
            seatsState[seat.row][seat.col] = SOLD
            this.onStateChangeCallback?(seat, SOLD)
        }
        selectedSeats.clear()
    }

    public func recommendSeats(count: Int64) {
        let numRows = this.seatsState.size
        if (numRows == 0) { return }

        let searchRows: ArrayList<Int64> = ArrayList<Int64>()
        let midRow = numRows / 2
        searchRows.append(midRow)
        for (d in 1..(numRows / 2 + 1)) {
            if (midRow - d >= 0) { searchRows.append(midRow - d) }
            if (midRow + d < numRows) { searchRows.append(midRow + d) }
        }

        for (row in searchRows) {
            match (this.findBestBlockInRow(row, count)) {
                case Some(block) =>
                    for (seat in block) {
                        this.seatsState[seat.row][seat.col] = SELECTED
                        this.selectedSeats.append(seat)
                        this.onStateChangeCallback?(seat, SELECTED)
                    }
                    return
                case None => ()
            }
        }

        PromptAction.showToast(message: "没有找到合适的${count}人座位")
    }

    private func findBestBlockInRow(row: Int64, count: Int64): Option<ArrayList<SeatInfo>> {
        let numCols = this.seatsState[row].size
        let rowCenterCol = Float64(numCols - 1) / 2.0

        var bestBlock: Option<ArrayList<SeatInfo>> = Option.None
        var minCenterDistance = 10000.0

        for (startCol in 0..(numCols - count + 1)) {
            let currentBlock = ArrayList<SeatInfo>()
            var isBlockAvailable = true

            for (k in 0..count) {
                let col = startCol + k
                if (this.seatsState[row][col] == SOLD) {
                    isBlockAvailable = false
                    break
                }
                currentBlock.append(SeatInfo(row, col))
            }
            if (isBlockAvailable) {
                let blockCenterCol = Float64(startCol) + (Float64(count - 1) / 2.0)
                let distance = abs(blockCenterCol - rowCenterCol)

                if (distance < minCenterDistance) {
                    minCenterDistance = distance
                    bestBlock = Option.Some(currentBlock)
                }
            }
        }
        return bestBlock
    }

}
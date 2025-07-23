/**
 * Created on 2025/7/18
 */
package ohos_app_cangjie_entry.view_model

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.constants.*
import ohos.prompt_action.PromptAction

@Observed
public class SeatSelection {
    @Publish
    public var seatsState: ObservedArrayList<ObservedArray<SEAT_TYPE>> = ObservedArrayList<ObservedArray<SEAT_TYPE>>()

    @Publish
    public var selectedSeats: ObservedArrayList<SeatInfo> = ObservedArrayList<SeatInfo>()

    private var onStateChangeCallback: Option<() -> Unit> = Option.None

    public func setRedrawCallback(callback: () -> Unit) {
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

        match (seatsState[row][col]) {
            case SOLD => PromptAction.showToast(message: "该座位已经售出，请选择其他座位")
            case SELECTED =>
                seatsState[row][col] = DataConstants.SEATS[row][col]
                selectedSeats.removeIf {seat => seat == seatInfo}
            case _ =>
                seatsState[row][col] = SELECTED
                selectedSeats.append(SeatInfo(row, col))
        }

        this.onStateChangeCallback?()
    }

    public func deleteSelected(seatInfo: SeatInfo) {
        selectedSeats.removeIf {seat => seat == seatInfo}
        seatsState[seatInfo.row][seatInfo.col] = DataConstants.SEATS[seatInfo.row][seatInfo.col]

        this.onStateChangeCallback?()
    }

    public func soldSelected() {
        for (seat in selectedSeats.get()) {
            seatsState[seat.row][seat.col] = SEAT_TYPE.SOLD
        }
        selectedSeats.clear()

        this.onStateChangeCallback?()
    }

}
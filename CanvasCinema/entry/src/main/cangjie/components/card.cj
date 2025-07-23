/**
 * Created on 2025/7/17
 */
package ohos_app_cangjie_entry.components

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.constants.*
import cj_res_entry.*
import ohos_app_cangjie_entry.view_model.SeatSelection

@Component
public class Card {
    @LocalStorageLink['viewModel']
    var viewModel: SeatSelection = SeatSelection()

    var dialogController: CustomDialogController = CustomDialogController(
        CustomDialogControllerOptions(builder: MyDialog()))

    func build() {
        Column {
            Column {
                Text(DataConstants.MOVIE_NAME)
                    .width(StyleConstants.FULL_WIDTH)
                    .margin(bottom: 5)
                    .fontSize(16)

                Row {
                    Text(DataConstants.MOVIE_DATE).fontSize(14).margin(right: 5).fontColor(0X999999)
                    Text(DataConstants.MOVIE_TIME).fontSize(14).margin(right: 5).fontColor(0X999999)
                    Text(DataConstants.MOVIE_TYPE).fontSize(14).margin(right: 5).fontColor(0X999999)
                }.width(StyleConstants.FULL_WIDTH).align(Alignment.Start)

                Divider().margin(top: 20)

                Scroll {
                    Row {
                        if (viewModel.selectedSeats.size == 0) {
                            Text("请先选座")
                                .fontColor(Color.GRAY)
                                .margin(top: 20, bottom: 20)
                                .padding(8)
                                .fontSize(14)
                        }

                        ForEach(viewModel.selectedSeats, { seat: SeatInfo, _: Int64 =>
                            SelectedSeat(seatInfo: seat)
                        })
                    }
                }
                .align(
                    if (viewModel.selectedSeats.size == 0) { Alignment.Center }
                    else { Alignment.Start })
                .width(StyleConstants.FULL_WIDTH)
                .scrollable(ScrollDirection.Horizontal)
                .scrollBar(BarState.Off)
            }
            .padding(top: 20, left: 20, right: 20)
            .borderRadius(15)
            .margin(bottom: 10)
            .backgroundColor(Color.WHITE)
            .shadow(radius: 50, color: Color(0x25000000))

            Button("确认")
                .enabled(
                    if (viewModel.selectedSeats.size == 0) { false }
                    else { true })
                .margin(bottom: 10)
                .width(StyleConstants.FULL_WIDTH)
                .onClick { _ => dialogController.open() }
        }.margin(left: 20, right: 20)
    }
}

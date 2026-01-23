/**
 * Created on 2025/7/17
 */
package ohos_app_cangjie_entry.components

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos.resource.*
import ohos_app_cangjie_entry.constants.*
import ohos_app_cangjie_entry.view_model.SeatSelection

@Component
public class SelectedSeat {
    @Prop
    var seatInfo: SeatInfo

    @LocalStorageLink["viewModel"]
    var viewModel: SeatSelection = SeatSelection()

    func build() {
        Row {
            Text(seatInfo.toString()).fontSize(14)

            Divider()
                .height(14)
                .vertical(true)
                .margin(left: 5, right: 5)

            Image(@r(app.media.delete))
                .height(14)
                .aspectRatio(1.0)
                .onClick ({ _ => viewModel.deleteSelected(seatInfo) })
        }
        .padding(8)
        .borderRadius(8)
        .backgroundColor(0xf6f6f6)
        .justifyContent(FlexAlign.SpaceEvenly)
    }
}

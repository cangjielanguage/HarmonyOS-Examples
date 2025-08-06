/**
 * Created on 2025/7/30
 */
package ohos_app_cangjie_entry.views
import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.constants.StyleConstants
import ohos_app_cangjie_entry.viewmodels.TimeLineViewModel

@Component
public class Content {
    @LocalStorageLink['timeLineViewModel']
    var viewModel: TimeLineViewModel = TimeLineViewModel()

    protected override func aboutToAppear() {
        this.viewModel.startUpdating()
    }

    protected override func aboutToDisappear() {
        this.viewModel.stopUpdating()
    }

    func build() {
        Column(10) {
            Column {
                Numbers()
            }
            .cardStyle()

            Column {
                Quotes()
            }
            .cardStyle()
        }
        .padding(10)
        .backgroundColor(0xf5f5f5)
        .width(StyleConstants.FULL_WIDTH)
        .height(StyleConstants.FULL_HEIGHT)
    }
}
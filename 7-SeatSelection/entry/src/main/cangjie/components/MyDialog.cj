/**
 * Created on 2025/7/18
 */
package ohos_app_cangjie_entry.components

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_entry.view_model.SeatSelection
import ohos_app_cangjie_entry.constants.StyleConstants

@CustomDialog
public class MyDialog {
    var controller: Option<CustomDialogController> = Option.None

    @LocalStorageLink["viewModel"]
    var viewModel: SeatSelection = SeatSelection()

    func build() {
        Column {
            Text("确认支付吗？").fontWeight(FontWeight.Bold)

            Row {
                Button("取消").onClick ({ _ => controller?.closeDialog() })

                Button("确定").onClick ({ _ =>
                    controller?.closeDialog()
                    viewModel.soldSelected()
                    this.getUIContext().getPromptAction().showToast(ShowToastOptions(message: "已支付成功"))
                })
            }
            .margin(top: 20)
            .width(StyleConstants.FULL_WIDTH)
            .justifyContent(FlexAlign.SpaceAround)
        }
        .padding(20)
        .borderRadius(10)
    }
}

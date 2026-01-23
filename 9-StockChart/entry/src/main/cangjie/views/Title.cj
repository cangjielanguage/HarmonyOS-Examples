/**
 * Created on 2026/1/22
 */
package ohos_app_cangjie_entry.views

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos.resource.*
import ohos_app_cangjie_entry.constants.*
import ohos_app_cangjie_entry.viewmodels.TimeLineViewModel

@Component
public class Title {
    @LocalStorageLink["timeLineViewModel"]
    var viewModel: TimeLineViewModel = TimeLineViewModel()

    func build() {
        Row {
            Image(@r(app.media.back))
                .width(20)
                .position(x: 10, y: 0)

            Column(space: 2) {
                Text(DataConstants.TITLE)
                    .fontSize(16)
                    .fontWeight(FontWeight.W600)

                Text(viewModel.subtitle)
                    .fontSize(12)
                    .fontColor(StyleConstants.GRAY_COLOR)
            }
            .width(StyleConstants.FULL_WIDTH)
        }
        .borderColor(0xdddddd)
        .padding(top: 12, bottom: 4)
        .width(StyleConstants.FULL_WIDTH)
        .borderWidth(EdgeWidths(bottom: 1.px))
    }
}
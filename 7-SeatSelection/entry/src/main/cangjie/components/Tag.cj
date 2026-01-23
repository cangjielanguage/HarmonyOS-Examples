/**
 * Created on 2026/1/19
 */
package ohos_app_cangjie_entry.components

import ohos.arkui.state_macro_manage.*
import ohos.arkui.state_management.*
import ohos.arkui.component.*
import ohos.base.Color
import ohos_app_cangjie_entry.constants.AreaInfo

@Component
class Tag {
    @Prop
    var info: AreaInfo

    func build() {
        Row {
            Rect()
                .width(12)
                .radius(3)
                .aspectRatio(1.0)
                .fill(info.fillColor)
                .stroke(info.strokeColor)

            Text(info.str)
                .fontSize(13)
                .margin(left: 10)
                .fontColor(Color(0X737373))
        }
    }
}

/**
 * Created on 2025/7/31
 */
package ohos_app_cangjie_entry.views

import ohos.base.*
import encoding.json.*
import ohos.component.*
import ohos.state_manage.*
import std.collection.ArrayList
import ohos.state_macro_manage.*
import ohos.resource_manager.ResourceManager
import ohos_app_cangjie_entry.constants.StyleConstants
import ohos_app_cangjie_entry.models.TimeLineDataPoint
import ohos.hilog.Hilog

@Component
public class Quotes {
    @State var isIntraday: Bool = true // true：分时，false：日K

    @Builder
    func switcher() {
        Row {
            Text("分时")
                .switcherStyle(isIntraday)
                .onClick { _ => isIntraday = true }

            Text("日K")
                .switcherStyle(!isIntraday)
                .onClick { _ => isIntraday = false }
        }
        .padding(3)
        .borderRadius(5)
        .backgroundColor(0xeeeeee)
    }

    func build() {
        Column(5) {
            Row {
                Text("行情")
                    .fontSize(14)
                    .offset(x: 20, y: 2)
                    .fontWeight(FontWeight.Medium)
                switcher()
            }
            .width(StyleConstants.FULL_WIDTH)
            .justifyContent(FlexAlign.SpaceBetween)

            Divider()

            if (isIntraday) {
                TimeLineChart()
            }
        }
    }
}

extend Text {

    func switcherStyle(on: Bool) {
        this.fontSize(12)
            .borderRadius(5)
            .fontWeight(FontWeight.Medium)
            .padding(left: 6, right: 6, top: 3, bottom: 3)
            .fontColor(if (on) { Color(0x0078fd) } else { StyleConstants.GRAY_COLOR })
            .backgroundColor(if (on) { Color.WHITE } else { Color(0xeeeeee) })
    }
}
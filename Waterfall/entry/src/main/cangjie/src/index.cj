package ohos_app_cangjie_entry

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.mock.*
import ohos_app_cangjie_entry.component.waterfall.WaterColumn
import ohos_app_cangjie_entry.utils.*
import std.collection.*
import std.sync.Timer
import std.time.Duration

@Entry
@Component
class IndexView {

    func build() {
        Scroll() {
            Row(5) {
                WaterColumn()

                WaterColumn()
            }.padding(5)
            .alignItems(VerticalAlign.Top)
        }.scrollable(ScrollDirection.Vertical)
        .onScroll({
            e: OffsetResult => nativeLog("scroll y: ${e.yOffset}")
        })
        .height(100.percent)
        .backgroundColor(0xe7e8eb)
    }
}

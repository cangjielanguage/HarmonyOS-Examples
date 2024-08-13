package ohos_app_cangjie_entry

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.components.avatar.Avatar
import ohos_app_cangjie_entry.components.index.*
import ohos.resource_manager.*
import cj_res_entry.app
import ohos_app_cangjie_entry.components.index.*
import ohos_app_cangjie_entry.util.*
import ohos_app_cangjie_entry.components.chat.*


@Entry
@Component
class MyView {
    // 当前选中的tab的Index
    @State var activeInd: Int64 = 0

    func tabOnChange(ind: Int64) {
        this.activeInd = ind
    }

    func build() {
        Column() {
            Column().position(x: 0, y: -200)
                .width(100.percent)
                .height(150.percent)
                .backgroundColor(0xf2f7ff)

            Row() {
                Avatar(src: @r(app.media.avatar_01), size: 30)

                Column() {
                    Text("Michael")

                    Row() {
                        Row().size(width: 10, height: 10)
                        .borderRadius(50.percent)
                        .backgroundColor(COLOR_TEAL)
                        .margin(right: 5)

                        Text("手机在线").fontSize(8)
                    }
                }.layoutWeight(1)
                .margin(left: 10)
                .alignItems(HorizontalAlign.Start)

                Image(@r(app.media.add)).size(width: 20, height: 20)
            }.width(100.percent).padding(left: 20, right: 20)
            .margin(bottom: 20)
            .alignItems(VerticalAlign.Center)

            Scroll() {
                if (activeInd == 0) {
                    ChatList()
                }
            }.scrollable(ScrollDirection.Vertical)
            .height(680)
            .padding(bottom: 60)

            Row() {
                TabBar(activeInd: activeInd, onChange: tabOnChange)
            }
        }
    }
}

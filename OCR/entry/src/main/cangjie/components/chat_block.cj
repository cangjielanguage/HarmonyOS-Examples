/**
 * Created on 2024/10/24
 */
package ohos_app_cangjie_entry.components

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import encoding.url.URL
import ohos_app_cangjie_entry.utils.*

const SIZE = 38
const MARGIN = SIZE * 2 + 20

public enum Who {
    You | Me
    public prop icon: CJResource {
        get() {
            match(this) {
                case Me => @r(app.media.me)
                case You => @r(app.media.robot)
            }
        }
    }
}
@Component
public class ChatBlock {
    @Prop var message: String
    let now = { => DateTime.now().toString('yyyy-MM-dd HH:mm:ss') }

    @Builder
    public func Avatar() {
        Image(You.icon).width(SIZE).height(SIZE).borderRadius(SIZE / 2).backgroundColor(0xf0f0f0)
    }

    @Builder
    func MessageContent(bgColor: UInt32, fontColor: UInt32) {
        Row() {
            Text(message)
        }.constraintSize(maxWidth: 85.percent)
         .padding(10)
         .backgroundColor(bgColor)
         .borderRadius(10)
         .width(85.percent)
    }

    func build() {
        Column(3) {
            Row() {
                Text(now()).fontSize(12)
            }.width(100.percent)
            .justifyContent(FlexAlign.Start)
            .margin(left: MARGIN)

            Row() {
                Avatar()
                Row().width(10)
                this.MessageContent(0xffffff, 0x000000)
            }.justifyContent(FlexAlign.Start)
             .alignItems(VerticalAlign.Top)
             .width(100.percent)
        }.width(100.percent)
        .padding(right: 60, left: 10)
    }
}
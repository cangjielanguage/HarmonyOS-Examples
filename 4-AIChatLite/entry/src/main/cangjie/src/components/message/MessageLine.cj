/**
 * Created on 2024/10/24
 */
package ohos_app_cangjie_entry.components.message

import ohos.base.*
import ohos.component.*
import ohos.state_macro_manage.*
import ohos.state_manage.*
import ohos_app_cangjie_entry.components.avatar.ChatAvatar

// 定义头像大小常量
const avatarSize = 36
let timeGap = avatarSize * 2 + 20

/**
 * MessageLine 组件用于显示聊天消息行，包含时间、内容和头像。
 */
@Component
public class MessageLine {
    @Prop var src: CJResource
    @Prop var content: String
    @Prop var self: Bool
    @Prop var time: String

    func build() {
        if (self) {
            Column(3) {
                Row() {
                    Text(time)
                        .fontSize(12)
                }
                .width(100.percent)
                .justifyContent(FlexAlign.End)
                .margin(right: timeGap)

                Row() {
                    Row() {
                        Text(content)
                            .fontColor(0xffffff)
                    }
                    .constraintSize(maxWidth: 85.percent)
                    .padding(10)
                    .backgroundColor(0x4c96ff)
                    .borderRadius(10)
                    Row()
                        .width(10)
                    ChatAvatar(src: src, size: avatarSize)
                }
                .justifyContent(FlexAlign.End)
                .alignItems(VerticalAlign.Top)
                .width(100.percent)
            }
            .width(100.percent)
            .padding(right: 10, left: 10)
        } else {
            Column(3) {
                Row() {
                    Text(time)
                        .fontSize(12)
                }
                .width(100.percent)
                .justifyContent(FlexAlign.Start)
                .margin(left: timeGap)

                Row() {
                    ChatAvatar(src: src, size: avatarSize)
                    Row()
                        .width(10)
                    Row() {
                        Text(content)
                            .fontColor(0x000000)
                    }
                    .constraintSize(maxWidth: 85.percent)
                    .padding(10)
                    .backgroundColor(0xffffff)
                    .borderRadius(10)
                }
                .justifyContent(FlexAlign.Start)
                .alignItems(VerticalAlign.Top)
                .width(100.percent)
            }
            .width(100.percent)
            .padding(right: 10, left: 10)
        }
    }
}
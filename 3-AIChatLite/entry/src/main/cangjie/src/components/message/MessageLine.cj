/**
 * Created on 2024/10/24
 */
package ohos_app_cangjie_entry.components.message

import ohos.base.*
import ohos.component.*
import ohos.state_macro_manage.*
import ohos.state_manage.*
import ohos_app_cangjie_entry.components.avatar.ChatAvatar

const avatarSize = 36
let timeGap = avatarSize * 2 + 20

@Component
public class MessageLine {
  @Prop var src: CJResource

  @Prop var content: String

  @Prop var self: Bool

  @Prop var time: String

  @Builder
  func MessageContent(bgColor: UInt32, fontColor: UInt32, content: String) {
    Row() {
      Text(content).fontColor(fontColor)
    }.constraintSize(maxWidth: 85.percent)
     .padding(10)
     .backgroundColor(bgColor)
     .borderRadius(10)
  }

  func build() {
    if (self) {
      Column(3) {
        Row() {
          Text(time).fontSize(12)
        }.width(100.percent)
        .justifyContent(FlexAlign.End)
        .margin(right: timeGap)

        Row() {
          this.MessageContent(0x4c96ff, 0xffffff, content)
          Row().width(10)
          ChatAvatar(src: src, size: avatarSize)
        }.justifyContent(FlexAlign.End)
         .alignItems(VerticalAlign.Top)
         .width(100.percent)
      }.width(100.percent)
      .padding(right: 10, left: 10)
    } else {
      Column(3) {
        Row() {
          Text(time).fontSize(12)
        }.width(100.percent)
        .justifyContent(FlexAlign.Start)
        .margin(left: timeGap)

        Row() {
          ChatAvatar(src: src, size: avatarSize)
          Row().width(10)
          this.MessageContent(0xffffff, 0x000000, content)
        }.justifyContent(FlexAlign.Start)
         .alignItems(VerticalAlign.Top)
         .width(100.percent)
      }.width(100.percent)
      .padding(right: 10, left: 10)
    }
  }
}
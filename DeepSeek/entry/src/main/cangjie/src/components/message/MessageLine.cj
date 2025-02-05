/**
 * Created on 2024/10/24
 */
package ohos_app_cangjie_entry.components.message

import ohos.base.*
import ohos.component.*
import ohos.state_macro_manage.*
import ohos.state_manage.*
import ohos_app_cangjie_entry.components.badge.*
import ohos_app_cangjie_entry.mock.*

@Component
public class MessageLine {
  @Prop var content: String

  @Prop var self: Bool

  @Builder
  func MessageContent(bgColor: UInt32, fontColor: UInt32, content: String) {
    Row() {
      Text(content).fontColor(fontColor).fontSize(16).lineHeight(26)
    }
    .constraintSize(maxWidth: 90.percent)
    .padding(top:7,bottom:7,right:16,left:16)
    .backgroundColor(bgColor)
    .borderRadius(50)
  }

  func build() {
    if (self) {
      Column(3) {
        Row() {
//          this.MessageContent(0xebf3fe, 0x000000, content)
            Row() {
              Text(content).fontColor(0x000000).fontSize(16).lineHeight(26)
            }
            .constraintSize(maxWidth: 90.percent)
            .padding(top:7,bottom:7,right:16,left:16)
            .backgroundColor(0xebf3fe)
            .borderRadius(50)
        }
        .justifyContent(FlexAlign.End)
        .alignItems(VerticalAlign.Top)
        .width(100.percent)
      }
      .width(100.percent)
      .padding(right: 5, left: 5)
    } else {
      Column(3) {
        Row() {
          Row().width(5)
          Row() {
            ChatAvatar(src: systemAvatar, size: 36)
          }
          .margin(top:10)
//          this.MessageContent(0xffffff, 0x000000, content)
            Row() {
              Text(content).fontColor(0x000000).fontSize(16).lineHeight(26)
            }
            .constraintSize(maxWidth: 90.percent)
            .padding(top:7,bottom:7,right:16,left:16)
            .backgroundColor(0xffffff)
            .borderRadius(50)
        }
        .justifyContent(FlexAlign.Start)
        .alignItems(VerticalAlign.Top)
        .width(100.percent)
      }
      .width(100.percent)
      .padding(right: 5, left: 5)
    }
  }
}
/**
 * Created on 2024/5/14
 */
package ohos_app_cangjie_entry.pages

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
import ohos.state_macro_manage.*

@Entry
@Component
class ButtonView {
    func build() {
        Flex(FlexParams(direction: FlexDirection.FlexColumn, alignItems: ItemAlign.Start, justifyContent: FlexAlign.SpaceBetween)) {
            Text("Common button")
                .fontSize(9)
                .fontColor(0xCCCCCC)

            Flex(FlexParams(alignItems: ItemAlign.Center, justifyContent: FlexAlign.SpaceBetween)) {
                Button("Ok")
                    .shape(ShapeType.Normal)
                    .stateEffect(true)
                    .borderRadius(8)
                    .backgroundColor(0x317aff)
                    .width(90)
                Button {
                    Text("loading")
                        .fontSize(12)
                        .fontColor(0xffffff)
                        .margin(left: 5, right: 12)
                }
            .shape(ShapeType.Normal)
                    .stateEffect(true)
                    .borderRadius(8)
                    .backgroundColor(0x317aff)
                    .width(90)
                Button("Disable")
                    .shape(ShapeType.Normal)
                    .stateEffect(true)
                    .opacity(0.5)
                    .borderRadius(8)
                    .backgroundColor(0x317aff)
                    .width(90)
            }

            Text("Capsule button")
                .fontSize(9)
                .fontColor(0xCCCCCC)

            Flex(FlexParams(alignItems: ItemAlign.Center, justifyContent: FlexAlign.SpaceBetween)) {
                Button("Ok")
                    .shape(ShapeType.Capsule)
                    .stateEffect(true)
                    .borderRadius(8)
                    .backgroundColor(0x317aff)
                    .width(90)
                Button {
                    Text("loading")
                        .fontSize(12)
                        .fontColor(0xffffff)
                        .margin(left: 5, right: 12)
                }
            .shape(ShapeType.Capsule)
                    .stateEffect(true)
                    .borderRadius(8)
                    .backgroundColor(0x317aff)
                    .width(90)
                    .onClick { evt =>
                    nativeLog("The login is successful")
                }
                Button("Disable")
                    .shape(ShapeType.Capsule)
                    .stateEffect(true)
                    .opacity(0.5)
                    .borderRadius(8)
                    .backgroundColor(0x317aff)
                    .width(90)
            }

            Text("Circle button")
                .fontSize(9)
                .fontColor(0xCCCCCC)

            Flex(FlexParams(alignItems: ItemAlign.Center, wrap: FlexWrap.Wrap)) {
                Button("YES")
                    .shape(ShapeType.CircleType)
                    .stateEffect(true)
                    .width(55)
                    .height(55)
                    .backgroundColor(0x317aff)
                Button("NO")
                    .shape(ShapeType.Capsule)
                    .stateEffect(true)
                    .width(55)
                    .height(55)
                    .margin(left: 20)
            .backgroundColor(0xF55A42)
            }
        }
        .height(400)
        .padding(left: 35, right: 35, top: 35)
    }
}
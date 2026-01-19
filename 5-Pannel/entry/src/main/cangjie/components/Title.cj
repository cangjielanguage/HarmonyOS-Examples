/**
 * Created on 2025/7/29
 */
package ohos_app_cangjie_entry.components

import kit.ArkUI.*
import ohos.resource.*
import ohos.arkui.state_macro_manage.*

@Component
public class Title {
    @Prop var isShowDown: Bool
    @Link var isShow: Bool

    @Builder
    public func SheetTransitionBuilder() {
        Column {
            Column {
                ShipFact()
            }
            .onClick ({
                evt =>
                this.isShow = true
            })
            BottomTab()
        }
        .width(100.percent)
        .backgroundColor(Color.White)
        .borderRadius(20)
    }

    public func build() {
        Row {
            Row {
                Image(@r(app.media.ic_public_arrow_left))
                .width(34)
                .height(34)
            }
            .width(40)
            .height(40)
            .justifyContent(FlexAlign.Center)

            Text("信息")
            .fontColor(Color.Black)
            .fontWeight(FontWeight.Bold)
            .fontSize(20)
            .margin(left: 6)
            .onClick ({
                evt =>
                    this.isShowDown = true
            })
            .bindSheet(
                this.isShowDown, 
                SheetTransitionBuilder, 
                options: SheetOptions(
                    onDisappear: {=> this.isShowDown = false},
                    title: { => Text('SHIP_NAME').fontSize(20).fontWeight(FontWeight.W500)}, 
                    height: SheetSize.FitContent, 
                    preferType: SheetType.Bottom
                )
            )
        }
        .width(100.percent)
        .height(62)
        .margin(top: 10)
        .alignRules(AlignRuleOption(left: HorizontalAlignParam("left", HorizontalAlign.Start), right: HorizontalAlignParam("right", HorizontalAlign.End), top: VerticalAlignParam("top", VerticalAlign.Top)))
        .padding(left: 16)
    }
}
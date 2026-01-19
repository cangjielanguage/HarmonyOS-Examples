/**
 * Created on 2025/8/1
 */
package ohos_app_cangjie_entry.components

import kit.ArkUI.*
import ohos.resource.*
import ohos.arkui.state_macro_manage.*
import std.collection.ArrayList

@Component
public class MsgItem {
    @Prop var msgTxt: String
    @Prop var data: ArrayList<Array<String>>
    @State var rotateAngleMini: Float32 = 0.0
    @State var isShowMini: Bool = false

    let colorArr: ArrayList<Color> = ArrayList<Color>([Color(0x999d9c), Color.Black])
    var rotateAnimator: ?AnimatorResult = None

    func playRotateAnimation() {
        let startAngle = Float64(this.rotateAngleMini)
        let endAngle: Float64 = if (this.isShowMini) { 180.0 } else { 0.0 }
        
        this.rotateAnimator = this.getUIContext().createAnimator(AnimatorOptions(
            duration: 200,
            easing: "ease",
            delay: 0,
            fill: AnimatorFill.Forwards,
            direction: AnimatorDirection.Normal,
            iterations: 1,
            begin: startAngle,
            end: endAngle
        ))
        
        this.rotateAnimator?.onFrame = { progress: Float64 =>
            this.rotateAngleMini = Float32(progress)
        }
        
        this.rotateAnimator?.onFinish = { =>
            this.rotateAnimator = None
        }
        
        this.isShowMini = !this.isShowMini
        this.rotateAnimator?.play()
    }

    public func build() {
        ListItemGroup {
            ListItem {
                Column {
                    Row {
                        Text(msgTxt)
                        .width(80.percent)
                        .textOverflow(TextOverflow.Ellipsis)
                        .maxLines(1)
                        .fontSize(20)
                        .fontWeight(FontWeight.W600)
                        .margin(top: 15, bottom: 5)

                        Image(@r(app.media.ic_public_arrow_down))
                        .width(24)
                        .height(24)
                        .rotate(x: 1.0, y: 0.0, z: 0.0, angle: rotateAngleMini)
                        .onClick ({
                            evt =>
                                this.playRotateAnimation()
                        })
                    }

                    if(this.isShowMini) {
                        GroupItem(data: data)
                    }

                    Divider()
                    .strokeWidth(1)
                    .width(238)
                    .lineCap(LineCapStyle.Round)
                    .color(Color(0, 0, 0, alpha: 0.2))
                    .margin(top: 13)
                }
                .alignItems(HorizontalAlign.Center)
            }
            .width(98.percent)
            .backgroundColor(Color.White)
        }
    }
}
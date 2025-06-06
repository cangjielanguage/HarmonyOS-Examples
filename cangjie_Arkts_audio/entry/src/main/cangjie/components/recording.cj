/**
 * Created on 2025/5/30
 */
package ohos_app_cangjie_entry.components

import ohos.base.*
import ohos.component.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.interop.*

extend Button {
    func style() {
        this.width(80.percent).height(40.vp).backgroundColor(Color.BLUE).fontSize(18).margin(top: 10.vp)
            .shape(ShapeType.Normal).borderRadius(10)
    }
}

@Component
public class Recording {
    @Consume var generatedText : String = ""
    @Consume var whether_recording : Bool

    public func build() {
        Column {
            // 文本显示区域
            Row {
                Column {
                    Text(this.generatedText).fontSize(15).fontColor(Color.BLACK).margin(top: 5).padding(5)
                        .width(100.percent).backgroundColor(0x84999E).textAlign(TextAlign.Center)
                }
                .backgroundColor(Color.GRAY)
                .padding(20)
            }
            .margin(left: 20, right: 20, top: 20, bottom: 20)
            .padding(5)

            Button("sync").style().onClick{ =>
                arkgetString_1()
                generatedText = arkgetString()
                whether_recording = true

            }

        }
        .width(100.percent)
        .height(100.percent)
    }
}
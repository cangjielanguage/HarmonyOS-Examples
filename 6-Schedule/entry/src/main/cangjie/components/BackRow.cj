/**
 * Created on 2026/1/16
 */
package ohos_app_cangjie_entry.components

import kit.ArkUI.*
import ohos.resource.*
import ohos.arkui.state_macro_manage.*

@Component
public class BackRow {
    public func build() {
        // 返回按钮+第几周  组件
        Row {
            Image(@r(app.media.back))
                .width(42)
                .margin(right: 8)
            Text('第8周')
                .fontSize(22)
                .fontWeight(FontWeight.W800)
                .lineHeight(27)
        }
        .margin(left: 32, bottom: 8, top: 12)
        .height(80)
        .width(100.percent)
        .justifyContent(FlexAlign.Start)
        .padding(top: 40)
    }
}
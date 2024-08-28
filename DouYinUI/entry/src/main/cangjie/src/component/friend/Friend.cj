/**
 * Created on 2024/8/27
 */
package ohos_app_cangjie_entry.component.friend

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
import ohos.state_macro_manage.*

@Component
public class Friend{
    func build() {
        Column(){
            Text("朋友")
            .fontSize(50.vp)
        }
        .width(100.percent)
        .height(100.percent)
    }
}
/**
 * Created on 2024/8/23
 */
package ohos_app_cangjie_entry.component.home.videohall

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
import ohos.state_macro_manage.*

@Component
public class VideoHall{
    func build() {
        Column(){
            Text("放映厅")
            .fontSize(50.vp)
        }
        .width(100.percent)
        .height(100.percent)
    }
}
/**
 * Created on 2024/8/2
 */
package ohos_app_cangjie_entry.components.playground.button

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.components.playground.utils.*

@Component
public class StateEffectBar {
    // 按压效果是否开启
    @Link var stateEffect: Bool

    func handler(isOn: Bool) {
        this.stateEffect = isOn
    }

    func build() {
        Column(BAR_INNER_GRID_SIZE) {
            Row() {
                labelText("stateEffect:")
                Row() {
                    Text("Off")

                    Toggle(ToggleType.CheckboxType, isOn: false)
                    .onChange(handler)

                    Text("On")
                }
            }
        }.width(100.percent)
        .alignItems(HorizontalAlign.Start)
    }
}
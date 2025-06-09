/**
 * Created on 2025/6/9
 */
package ohos_app_cangjie_entry.pages

import ohos.ark_interop.*
import ohos.ark_interop_macro.*
import ohos.base.*
import ohos.component.*
import ohos.hybrid_base.*
import ohos.state_macro_manage.*
import ohos.state_manage.*
import cj_res_entry.app
import ohos_app_cangjie_entry.components.*
import ohos.state_macro_manage.Consume
import ohos.component.CustomView
import ohos.state_manage.LocalStorage
import ohos.state_manage.ObservedProperty
import ohos.state_manage.SubscriberManager
import ohos.state_manage.ViewStackProcessor
import ohos.state_macro_manage.State
import ohos.state_macro_manage.Component
import ohos.state_macro_manage.HybridComponentEntry
import ohos.state_macro_manage.Provide
import ohos.state_macro_manage.r
import ohos.state_macro_manage.Watch
import ohos_app_cangjie_entry.components.recording
import ohos_app_cangjie_entry.components.background

@Component
public class main_view {
    @Provide  var generatedText : String = ""

    @Provide @Watch[onChanged]
    var whether_recording : Bool = false

    func onChanged() {
    }

    func build() {
        Column() {
            // background()
            recording()
        }.padding(top:5, bottom:10)

    }
}

package ohos_app_cangjie_entry

import ohos.component.Text
import ohos.component.Button
import ohos.component.Column
import ohos.component.ViewBuilder
import ohos.component.LegalCallCheck
import ohos.component.CustomView
import ohos.state_manage.LocalStorage
import ohos.state_manage.ObservedProperty
import ohos.state_manage.SubscriberManager
import ohos.state_manage.ViewStackProcessor
import ohos.state_macro_manage.State
import ohos.state_macro_manage.Component
import ohos.state_macro_manage.HybridComponentEntry
import ohos.hybrid_base.CJPageEntry
import ohos.hybrid_base.HybridComponentBase
import cj_res_entry.app
import ohos_app_cangjie_entry.pages.*
import ohos_app_cangjie_entry.components.FileLine

@HybridComponentEntry
@Component
class Main {

    func build() {
        Column() {
            Main_views()
        }
    }
}

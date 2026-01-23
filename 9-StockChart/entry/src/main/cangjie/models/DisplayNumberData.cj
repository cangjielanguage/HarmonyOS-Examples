/**
 * Created on 2026/1/22
 */
package ohos_app_cangjie_entry.models

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*

@Observed
public class DisplayNumberData {
    @Publish public var dataColor: Color = Color.Black

    @Publish public var priceText: String     = "--"
    @Publish public var changeText: String    = "--"
    @Publish public var percentText: String   = "--"
    @Publish public var volumeText: String    = "--"
    @Publish public var turnoverText: String  = "--"
    @Publish public var amplitudeText: String = "--"
}
package ohos_app_cangjie_entry

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_entry.components.*
import ohos_app_cangjie_entry.constants.StyleConstants

let storage = LocalStorage()

@Entry[storage]
@Component
class EntryView {
    @StorageProp["topRectHeight"]
    let topRectHeight: Length = 0.vp

    func build() {
        Column {
            Title()
            Blank()
            SeatMap()
            Blank()
            Card()
        }
        .padding(top: topRectHeight, bottom: 10.vp)
        .width(StyleConstants.FULL_WIDTH)
        .height(StyleConstants.FULL_HEIGHT)
        .backgroundColor(StyleConstants.BACKGROUND_COLOR)
    }
}

/**
 * Created on 2025/7/30
 */
package ohos_app_cangjie_entry.components

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos.resource.*

@Component
public class ShipImg {

    @Link var isShow: Bool
    @Link var isShowDown: Bool
    public func build() {
        ListItemGroup() {
            ListItem {
                Stack(alignContent: Alignment.BottomEnd) {
                    Image(@r(app.media.ship1))
                    .width(100.percent)
                    .height(240)

                    Image(@r(app.media.ic_public_arrow_right))
                    .width(40)
                    .height(40)
                    .onClick ({
                        evt => 
                            this.isShow = false
                            this.isShowDown = true
                    })
                    .margin(bottom: 190, right: 16)
                }
                .backgroundColor(Color.White)
                .margin(bottom: 5)
            }
        }
    }
}
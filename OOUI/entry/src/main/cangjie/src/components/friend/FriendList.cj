/**
 * Created on 2024/8/21
 */
package ohos_app_cangjie_entry.components.friend

import ohos.base.*
import ohos.component.*
import ohos.state_macro_manage.*
import ohos.state_manage.*
import ohos_app_cangjie_entry.global.*
import ohos_app_cangjie_entry.util.*
import cj_res_entry.app
import ohos.resource_manager.*

@Component
public class FriendList {
    func build() {
        Column() {
            Column() {
                Row() {
                    Row() {
                        Image(@r(app.media.search)).size(width: 20, height: 20).margin(right: 10)

                        Text("搜索").fontSize(14).fontColor(COLOR_GRAY)
                    }.width(100.percent)
                    .justifyContent(FlexAlign.Center)
                    .padding(top: 6, bottom: 6)
                    .backgroundColor(0xf2f7ff)
                    .borderRadius(6)
                }.width(100.percent)
                .margin(bottom: 20)
            }.width(100.percent)
            .padding(left: 12, right: 12, top:12)
            .backgroundColor(0xffffff)
            .borderRadius(topLeft: 15.vp, topRight: 15.vp)
        }.width(100.percent)
        .height(100.percent)
    }
}
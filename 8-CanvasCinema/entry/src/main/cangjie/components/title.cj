/**
 * Created on 2025/7/16
 */
package ohos_app_cangjie_entry.components

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import cj_res_entry.*
import ohos_app_cangjie_entry.constants.*

@Component
public class Title {
    func build() {
        Column {
            Row {
                Image(@r(app.media.back))
                    .width(25)
                    .position(x: 10, y: 0)

                Text(DataConstants.TITLE)
                    .fontSize(18)
                    .offset(x: 0, y: 2)
            }
            .width(StyleConstants.FULL_WIDTH)
            .justifyContent(FlexAlign.Center)
            .margin(10)

            Row {
                ForEach(DataConstants.AREALIST, { i: AreaInfo, _: Int64 => Tag(info: i) })
            }
            .width(StyleConstants.FULL_WIDTH)
            .justifyContent(FlexAlign.SpaceEvenly)
            .margin(top: 17, bottom: 3)

            Column {
                Image(@r(app.media.img))
                    .width(200)

                Text(DataConstants.PLACE)
                    .fontSize(13)
                    .fontColor(Color(0X999999))
                    .offset(x: 0, y: -5)
            }.margin(top: 15, left: 20)
        }
    }
}

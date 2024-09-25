/**
 * Created on 2024/8/29
 */
package ohos_app_cangjie_entry.component.waterfall

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.mock.*
import ohos_app_cangjie_entry.component.card.*
import ohos_app_cangjie_entry.utils.*
import std.collection.*

@Component
public class WaterColumn {

    @Prop var dataList: ObservedArrayList<MockData>

    @Prop var gap: Int64

    func build() {
        Column() {
            List() {
                ForEach(dataList, itemGeneratorFunc: { e: MockData, i: Int64 =>
                    ListItem() {
                        CoverCard(mediaType: e.mediaType, title: e.title, desc: e.desc)
                    }.margin(bottom: gap)
                }, keyGeneratorFunc: { e: MockData, i: Int64 => e.noId.toString()})
            }
        }.layoutWeight(1)
        .justifyContent(FlexAlign.Start)
    }
}
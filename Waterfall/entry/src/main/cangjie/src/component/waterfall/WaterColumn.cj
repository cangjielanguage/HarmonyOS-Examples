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
import ohos_app_cangjie_entry.event.*
import std.collection.*

@Component
public class WaterColumn {

    @Prop var dataList: ArrayList<MockData>

    @Prop var gap: Int64

    let dataChangeListener = DataChangeListener(1)

    @State var dataSource: Option<MyDataSource<MockData>> = Option<MyDataSource<MockData>>.None

    protected override func aboutToAppear() {
        let dataSource = MyDataSource<MockData>(this.dataList)
        dataSource.onRegisterDataChangeListener(this.dataChangeListener)
        this.dataSource = dataSource
        let f: () -> Unit = { => dataChangeListener.onDataReloaded() }
        GLOBAL_EVENT_BUS.on("dataChange", f)
        return
    }

    func build() {
        Column() {
            List() {
                if (let Some(theDataSource) <- dataSource) {
                    LazyForEach(theDataSource, itemGeneratorFunc: { e: MockData, i: Int64 =>
                        ListItem() {
                            CoverCard(mediaType: e.mediaType, title: e.title, desc: e.desc)
                        }.margin(bottom: gap)
                    }, keyGeneratorFunc: { e: MockData, i: Int64 => e.noId.toString()})
                }
            }
        }.layoutWeight(1)
        .justifyContent(FlexAlign.Start)
    }
}
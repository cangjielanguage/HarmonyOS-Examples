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

@Component
public class WaterColumn {

    @Prop @Watch[onDataChange] var datas: ObservedArrayList<MockData>

    @Prop var gap: Int64

    let dataChangeListener = DataChangeListener(1)

    var lastLength: Int64 = 0

    @State var dataSource: Option<MyDataSource<MockData>> = Option<MyDataSource<MockData>>.None

    func onDataChange() {
        if (let Some(_) <- this.dataSource) {
            if (lastLength != this.datas.size) {
                this.dataChangeListener.onDataAdd(lastLength)
                this.lastLength = this.datas.size
            }
        }
    }

    protected override func aboutToAppear() {
        this.dataSource = MyDataSource<MockData>(this.datas)
        this.dataSource.getOrThrow().onRegisterDataChangeListener(dataChangeListener)
        this.lastLength = this.datas.size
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
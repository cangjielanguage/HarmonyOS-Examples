package ohos_app_cangjie_entry

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.mock.*
import ohos_app_cangjie_entry.component.waterfall.WaterColumn
import ohos_app_cangjie_entry.utils.*
import std.collection.*
import ohos_app_cangjie_entry.event.*

const GAP = 5;

@Entry
@Component
class IndexView {

    @State
    var leftData: ArrayList<MockData> = ArrayList<MockData>([])

    @State
    var rightData: ArrayList<MockData> = ArrayList<MockData>([])

    func addData() {
        let flag = leftData.size != 0
        leftData.appendAll(mockData())
        rightData.appendAll(mockData())
        if (flag) {
            GLOBAL_EVENT_BUS.emit("dataChange")
        }
    }

    protected override func aboutToAppear() {
        this.addData()
    }

    func build() {
        Scroll() {
            Row(GAP) {
                WaterColumn(dataList: leftData, gap: GAP)

                WaterColumn(dataList: rightData, gap: GAP)
            }.padding(GAP)
            .alignItems(VerticalAlign.Top)
        }.scrollable(ScrollDirection.Vertical)
        .onScrollEdge({ edge =>
            if (let Bottom <- edge) {
                this.addData()
            }
        })
        .height(100.percent)
        .backgroundColor(0xe7e8eb)
        .expandSafeArea(
            types: [SafeAreaType.SYSTEM],
            edges: [SafeAreaEdge.BOTTOM, SafeAreaEdge.TOP]
        )
    }
}

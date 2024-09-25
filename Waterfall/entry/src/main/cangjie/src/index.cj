package ohos_app_cangjie_entry

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.mock.*
import ohos_app_cangjie_entry.component.waterfall.WaterColumn
import ohos_app_cangjie_entry.utils.*
import std.collection.*

const GAP = 5;

@Entry
@Component
class IndexView {

    @State
    var leftData: ObservedArrayList<MockData> = ObservedArrayList<MockData>([])

    @State
    var rightData: ObservedArrayList<MockData> = ObservedArrayList<MockData>([])

    func addData() {
        leftData.appendAll(mockData())
        rightData.appendAll(mockData())
    }

    protected override func aboutToAppear() {
        this.addData()
    }

    func onScroll(e: OffsetResult) {
        AppLog.error("滑动到: 1")
    }

    func build() {
        Scroll() {
            Row(GAP) {
                WaterColumn(datas: leftData, gap: GAP)

                WaterColumn(datas: rightData, gap: GAP)
            }.padding(GAP)
            .alignItems(VerticalAlign.Top)
        }.scrollable(ScrollDirection.Vertical)
        .onScrollEdge({ edge =>
            if (let Bottom <- edge) {
                nativeLog("到底了")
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

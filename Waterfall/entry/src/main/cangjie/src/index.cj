package ohos_app_cangjie_entry

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.mock.*
import ohos_app_cangjie_entry.component.waterfall.WaterColumn
import ohos_app_cangjie_entry.utils.*
import std.collection.*
import std.sync.Timer
import std.time.Duration

const GAP = 5;

@Entry
@Component
class IndexView {

    @State
    var leftData: ObservedArrayList<MockData> = ObservedArrayList<MockData>([])

    @State
    var rightData: ObservedArrayList<MockData> = ObservedArrayList<MockData>([])

    var timer: Option<Timer> = Option<Timer>.None

    func clearTimer(): Option<Duration> {
        this.timer = Option<Timer>.None
        nativeLog("500毫秒以后解锁")
        return Option<Duration>.None
    }

    func addData() {
        if (let None <- this.timer) {
            leftData.appendAll(mockData())
            rightData.appendAll(mockData())
            timer = Timer.after(Duration.millisecond * 500, this.clearTimer)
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

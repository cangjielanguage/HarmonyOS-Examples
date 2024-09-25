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
import std.sync.Timer
import std.time.Duration

const GAP = 5;

@Component
public class WaterColumn {

    @State var dataList: ObservedArrayList<MockData> = ObservedArrayList<MockData>([])

    var timer: Option<Timer> = Option<Timer>.None

    func addData() {
        if (let None <- this.timer) {
            dataList.appendAll(mockData())
            this.timer = Timer.after(Duration.millisecond * 500, this.clearTimer)
        }
    }

    func clearTimer(): Option<Duration> {
        this.timer = Option<Timer>.None
        nativeLog("500毫秒以后解锁")
        return Option<Duration>.None
    }

    protected override func aboutToAppear() {
        this.addData()
    }

    func build() {
        Column() {
            List() {
                ForEach(dataList, itemGeneratorFunc: { e: MockData, i: Int64 =>
                    ListItem() {
                        CoverCard(mediaType: e.mediaType, title: e.title, desc: e.desc)
                    }.margin(bottom: GAP)
                }, keyGeneratorFunc: { e: MockData, i: Int64 => e.noId.toString()})
            }
        }.layoutWeight(1)
        .justifyContent(FlexAlign.Start)
    }
}
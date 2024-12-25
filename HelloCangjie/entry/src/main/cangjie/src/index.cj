package ohos_app_cangjie_entry

internal import ohos.base.LengthProp
internal import ohos.component.Column
internal import ohos.component.Row
internal import ohos.component.ForEach
internal import ohos.component.Button
internal import ohos.component.Stack
internal import ohos.component.Scroll
internal import ohos.component.Text
internal import ohos.component.CustomView
internal import ohos.component.CJEntry
internal import ohos.component.loadNativeView
internal import ohos.state_manage.SubscriberManager
internal import ohos.state_manage.ObservedProperty
internal import ohos.state_manage.LocalStorage
import ohos.state_macro_manage.Entry
import ohos.state_macro_manage.Component
import ohos.state_macro_manage.State
import ohos.state_macro_manage.r

import std.collection.*
import std.random.*

@Entry
@Component
class EntryView {
    let random = Random()
    let unicode = ArrayList<Rune>(2000) { i =>
        Rune(0x4E00 + Random().nextUInt32(0x9FFF - 0x4E00))
    }
    let width = 1500
    let height = 30000
    func build() {
        Stack() {
            Text("仓颉").fontSize(100).fontColor(0xCCCCCC)
            .position(x: 25.percent, y: 40.percent)
            Scroll() {
                Stack {
                    ForEach(unicode, itemGeneratorFunc: {c: Rune, idx: Int64 =>
                        Text(c.toString()).fontSize(50).borderWidth(1)
                        .position(x: random.nextInt64(width), y: random.nextInt64(height))
                    })
                }.width(100.percent).height(height)
            }
        }
    }
}
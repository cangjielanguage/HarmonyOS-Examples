/**
 * Created on 2025/7/31
 */
package ohos_app_cangjie_entry.ui

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import std.format.*
import std.collection.ArrayList
import cj_res_entry.app
import ohos_app_cangjie_entry.model.*

@Component
public class DetailsList {
    @Prop
    var details: ArrayList<BillDetail>

    public func build() {
        if (this.details.size > 0) {
            Column {
                ForEach(
                    this.details,
                    itemGeneratorFunc: {
                        d: BillDetail, idx: Int64 => Column {
                            Row {
                                Image(d.icon).size(width: 20, height: 20).margin(left: 12, top: 8)

                                Column {
                                    Text(d.title).height(20).fontWeight(W500)
                                    Text(d.detail).fontSize(12).margin(top: 2)
                                }.layoutWeight(1).margin(left: 16)

                                if (d.isIncome) {
                                    Text(d.amount.format(".2")).fontSize(14).fontColor(Color.RED)
                                } else {
                                    Text(d.amount.format(".2"))
                                        .fontSize(14)
                                        .fontColor(@r(app.color.selected_date_cell_background))
                                }
                            }
                            Divider()
                                .strokeWidth(0.5)
                                .width(100.percent)
                                .color(if (idx == this.details.size - 1) {
                                    Color.WHITE
                                } else {
                                    Color.GRAY
                                })
                        }
                    },
                    keyGeneratorFunc: {item: BillDetail, i: Int64 => "${i}-${item.title}"}
                )
            }.width(100.percent).backgroundColor(Color.WHITE).borderRadius(12).margin(left: 16)
        } else {
            Column {Text(@r(app.string.Not_available))}
                .height(60)
                .width(100.percent)
                .backgroundColor(Color.WHITE)
                .borderRadius(12)
                .justifyContent(FlexAlign.Center)
                .margin(left: 16)
        }
    }
}

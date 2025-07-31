/**
 * Created on 2025/7/31
 */
package ohos_app_cangjie_entry.ui

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import std.format.*
import cj_res_entry.app
import ohos_app_cangjie_entry.model.BillCell

@Component
public class SummaryBar {
    // ？！ 为什么传实例的两个字段就不行
//    @Prop
//    var income: Float64
//    @Prop
//    var expense: Float64
    @Prop
    var dayCell: BillCell

    public func build() {
        Row {
            Text(@r(app.string.CapitalFlow)).fontSize(16).fontWeight(W600)
            Row {
                Text(@r(app.string.income)).fontColor(Color.GRAY)
                Text(dayCell.income.format(".2")).fontColor(Color.RED).margin(left: 4)

                Text(@r(app.string.expenses)).fontColor(Color.GRAY).margin(left: 12)
                Text(dayCell.expense.format(".2")).fontColor(@r(app.color.selected_date_cell_background)).margin(left: 4)
            }.layoutWeight(1).justifyContent(FlexAlign.End)
        }.height(40).width(100.percent).margin(left: 16, top: 8)
    }
}

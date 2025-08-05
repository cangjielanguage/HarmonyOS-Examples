/**
 * Created on 2025/8/5
 */
package ohos_app_cangjie_entry.ui

import ohos_app_cangjie_entry.ui.entity.*
import ohos_app_cangjie_entry.model.*

import ohos.base.*
import ohos.component.*
import ohos.state_macro_manage.*
import ohos.state_manage.*
import std.format.*

extend Text {
    func moneyStyle(cell: BillCell, color: Color) {
        this
        .height(14)
        .fontSize(12)
        .textAlign(TextAlign.Center)
        .fontColor(color)
        .visibility(if (cell.income != 0.0 || cell.expense != 0.0) { Visibility.Visible } else { Visibility.Hidden })
    }
}

@Component
public class CalendarGrid {
    @Prop
    var dynamicTime: DynamicTime
    @Prop
    var dynamicStyle: DynamicStyle
    @Prop
    var dynamicBill: DynamicBill

    var update: () -> Unit

    func build() {
        Grid {
            ForEach(dynamicStyle.flowCells, itemGeneratorFunc: { cell: BillCell, idx: Int64 => GridItem {
                        Column {
                            // 选中态和补充日的样式用内联 if 计算，避免 let 语句
                            Text(cell.day.toString())
                            .width(36)
                            .height(36)
                            .textAlign(TextAlign.Center)
                            .fontWeight(FontWeight.W700)
                            .fontSize(18)
                            .fontColor(dynamicStyle.getFontColor(cell, idx))
                            .backgroundColor(dynamicStyle.getBackgroundColor(cell, idx))
                            .borderRadius(100)

                            Text(cell.expense.format(".2")).moneyStyle(cell, Color.BLUE)
                            Text(cell.income.format(".2")).moneyStyle(cell, Color.RED)
                        }.onClick{ _ => handleCellClick(cell, idx) }
                    }
                },
                keyGeneratorFunc: {c: BillCell, i: Int64 => "${dynamicTime.timeStr()}-${c.day}-${i}"}
            )
        }
        .columnsTemplate(Constants.columnsTemplateStr)
        .rowsTemplate(dynamicStyle.getRowsTemplateStr())
        .height(dynamicStyle.getHeight())
        .width(100.percent)
        .rowsGap(30)
    }

    private func handleCellClick(cell: BillCell, idx: Int64) {
        dynamicTime.handleCellClick(cell, idx)
        dynamicBill.handleCellClick(cell, idx)
        dynamicStyle.handleCellClick(cell, idx)
        if (cell.isSupplemental) {
            update()
        }
    }
}
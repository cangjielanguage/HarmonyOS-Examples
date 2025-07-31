/**
 * Created on 2025/7/31
 */
package ohos_app_cangjie_entry.utils

import std.format.*
import std.collection.ArrayList
import std.time.DateTime
import std.time.TimeZone
import ohos_app_cangjie_entry.model.*
import ohos_app_cangjie_entry.types.*

public func formatMonthLabel(year: Int64, month: Int64): String {
    return "${year}年${month.format("02")}月"
}

public func daysInMonth(year: Int64, month: Int64): Int64 {
    return DateTime
        .of(year: year, month: month, dayOfMonth: 1, timeZone: TimeZone.Local)
        .addMonths(1)
        .addDays(-1)
        .dayOfMonth
}

public func startWeekday(year: Int64, month: Int64): Int64 {
    return DateTime.of(year: year, month: month, dayOfMonth: 1, timeZone: TimeZone.Local).dayOfWeek.value() // 周日=0, 周一~六=1..6
}

public func endWeekday(year: Int64, month: Int64): Int64 {
    let dim = daysInMonth(year, month)
    return DateTime.of(year: year, month: month, dayOfMonth: dim, timeZone: TimeZone.Local).dayOfWeek.value()
}

// 按指定年月 + 当前选中日期 + 数据源，构建 35/42 宫格、选中项与当日汇总
public func buildMonthResult(year: Int64, month: Int64, selectedDate: DateTime, sourceData: ArrayList<SourceData>): CalendarMonthResult {
    let label = formatMonthLabel(year, month)
    let head = startWeekday(year, month)
    let dim = daysInMonth(year, month)

    let cells = ArrayList<BillCell>()

    // 头部补齐
    if (head > 0) {
        let prevLast = DateTime
            .of(year: year, month: month, dayOfMonth: 1, timeZone: TimeZone.Local)
            .addDays(-1)
            .dayOfMonth
        for (d in (prevLast - head + 1)..prevLast) {
            cells.append(BillCell(d, true))
        }
    }

    // 当月
    for (d in 1..dim) {
        cells.append(BillCell(d, false))
    }

    // 灌入
    for (src in sourceData) {
        if (src.payDate.year == year && src.payDate.monthValue == month) {
            let day = src.payDate.dayOfMonth
            let idx = day + head - 1
            if (idx >= 0 && idx < cells.size) {
                cells[idx].addDetails(src)
            }
        }
    }

    // 尾部补齐
    let tailMiss = 6 - endWeekday(year, month)
    if (tailMiss > 0) {
        for (d in 1..tailMiss) {
            cells.append(BillCell(d, true))
        }
    }

    // 默认选中：若原 selectedDate 仍在当月 → 当天；否则 1 号
    let defaultDay = if (selectedDate.year == year && selectedDate.monthValue == month) {
        selectedDate.dayOfMonth
    } else {
        1
    }
    let selIdx = defaultDay + head - 1

    var finalSelIdx: Int64 = -1
    if (selIdx >= 0 && selIdx < cells.size) {
        finalSelIdx = selIdx
    }

    var selCell: BillCell = BillCell(1, false)
    var details = ArrayList<BillDetail>()
    var income: Float64 = 0.0
    var expense: Float64 = 0.0
    if (finalSelIdx >= 0) {
        selCell = cells[finalSelIdx]
        for (d in selCell.flowDetails) {
            details.append(d)
        }
        income = selCell.income
        expense = selCell.expense
    }

    let normalized = DateTime.of(year: year, month: month, dayOfMonth: defaultDay, timeZone: TimeZone.Local)
    return CalendarMonthResult(label, cells, finalSelIdx, selCell, details, income, expense, normalized)
}

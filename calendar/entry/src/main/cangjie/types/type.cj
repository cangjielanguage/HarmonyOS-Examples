package ohos_app_cangjie_entry.types

import ohos_app_cangjie_entry.model.*
import std.collection.ArrayList
import std.time.DateTime

// 供 month_utils 计算后回传给页面的一揽子结果
public class CalendarMonthResult {

    public let label: String
    public let cells: ArrayList<BillCell>
    public let selectedIdx: Int64
    public let selectedDay: BillCell
    public let selectedDetails: ArrayList<BillDetail>
    public let selectedIncome: Float64
    public let selectedExpense: Float64
    public let normalizedSelectedDate: DateTime
    
    public init(label: String, cells: ArrayList<BillCell>, selectedIdx: Int64, selectedDay: BillCell, selectedDetails: ArrayList<BillDetail>,
        selectedIncome: Float64, selectedExpense: Float64, normalizedSelectedDate: DateTime) {
    	this.label = label
        this.cells = cells
        this.selectedIdx = selectedIdx
        this.selectedDay = selectedDay
        this.selectedDetails = selectedDetails
        this.selectedIncome = selectedIncome
        this.selectedExpense = selectedExpense
        this.normalizedSelectedDate = normalizedSelectedDate
    }

}
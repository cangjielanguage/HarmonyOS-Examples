package ohos_app_cangjie_entry.pages

import ohos.base.*
import ohos.component.*
import ohos.state_macro_manage.*
import ohos.state_manage.*
import cj_res_entry.app
import std.format.*
import std.time.DateTime
import std.collection.ArrayList
import std.time.TimeZone
import ohos_app_cangjie_entry.model.*
import ohos_app_cangjie_entry.utils.buildMonthResult
import ohos_app_cangjie_entry.types.CalendarMonthResult
import ohos_app_cangjie_entry.ui.WeekHeader
import ohos_app_cangjie_entry.ui.SummaryBar
import ohos_app_cangjie_entry.ui.DetailsList
import ohos_app_cangjie_entry.ui.TopBar
import ohos_app_cangjie_entry.ui.MonthPickerRow

@Entry
@Component
public class Calendar {
    private let FULL_MONTH: Int64 = 12

    //? 未初始化可能报错？
    @State
    var year: Int64 = 1970
    @State
    var month: Int64 = 1
    @State
    var selectedDate: DateTime = DateTime.of(year: 1970, month: 1, dayOfMonth: 1, timeZone: TimeZone.Local)

    @State
    var selectedMonthLabel: String = ""
    @State
    var flowCells: ArrayList<BillCell> = ArrayList<BillCell>()
    @State
    var selectedDayCell: BillCell = BillCell(1, false)

    // 高亮下标
    @State
    var selectedIdx: Int64 = -1

    // 流水展示用
    @State
    var selectedDetails: ArrayList<BillDetail> = ArrayList<BillDetail>()
    @State
    var selectedIncome: Float64 = 0.0
    @State
    var selectedExpense: Float64 = 0.0

    @State
    var showPicker: Bool = false

    @State
    var pickerDate: DateTime = DateTime.of(year: 1970, month: 1, dayOfMonth: 1, timeZone: TimeZone.Local)

    // 内存数据源 后续可接服务
    var sourceData: ArrayList<SourceData> = ArrayList<SourceData>()

    public func aboutToAppear() {
        let now = DateTime.now()
        this.year = now.year
        this.month = now.monthValue
        this.selectedDate = DateTime.of(year: this.year, month: this.month, dayOfMonth: now.dayOfMonth,
            timeZone: TimeZone.Local)
        this.pickerDate = this.selectedDate

        this.sourceData = this.mockSourceData()
        this.updateMonth()
    }

    // 生成当月格子，并填充流水
    func updateMonth() {
        let res: CalendarMonthResult = buildMonthResult(this.year, this.month, this.selectedDate, this.sourceData)

        this.selectedMonthLabel = res.label
        this.flowCells = res.cells
        this.selectedIdx = res.selectedIdx
        this.selectedDayCell = res.selectedDay
        this.selectedDetails = res.selectedDetails
        this.selectedIncome = res.selectedIncome
        this.selectedExpense = res.selectedExpense
        this.selectedDate = res.normalizedSelectedDate
        this.pickerDate = this.selectedDate
    }

    public func build() {
        Column {
            // 顶栏
            TopBar()

            // 月份选择
            MonthPickerRow(
                monthLabel: this.selectedMonthLabel,
                selectedDate: this.selectedDate,
                showPicker: this.showPicker, // @Link
                pickerDate: this.pickerDate // @Link
            )

            // DatePicker
            if (this.showPicker) {
                Column {
                    DatePicker(
                        start: DateTime.of(year: 2000, month: 1, dayOfMonth: 1, timeZone: TimeZone.Local),
                        end: DateTime.of(year: 2100, month: 12, dayOfMonth: 31, timeZone: TimeZone.Local),
                        selected: this.pickerDate
                    ).onDateChange(
                        {
                            res => this.pickerDate = DateTime.of(
                                year: Int64(res.year),
                                month: Int64(res.month),
                                dayOfMonth: Int64(res.day),
                                timeZone: TimeZone.Local
                            )
                        })

                    Row {
                        Button(@r(app.string.cancel)).onClick({_ => this.showPicker = false}).layoutWeight(1)
                        Button(@r(app.string.confirm))
                            .backgroundColor(@r(app.color.selected_date_cell_background))
                            .onClick(
                                {
                                    _ =>
                                    this.selectedDate = this.pickerDate
                                    this.year = this.selectedDate.year
                                    this.month = this.selectedDate.monthValue
                                    this.updateMonth()
                                    this.showPicker = false
                                }
                            )
                            .layoutWeight(1)
                    }.height(40).margin(top: 12)
                }
                    .padding(16)
                    .backgroundColor(Color.WHITE)
                    .borderRadius(12)
                    .width(100.percent)
                    .margin(left: 16, bottom: 12)
            }
            // 星期
            WeekHeader()

            // 网格 拆分后更大
            Grid {
                ForEach(
                    this.flowCells,
                    itemGeneratorFunc: {
                        cell: BillCell, idx: Int64 => GridItem {
                            Column {
                                // 选中态和补充日的样式用内联 if 计算，避免 let 语句
                                Text(cell.day.toString())
                                    .width(100.percent)
                                    .height(24)
                                    .textAlign(TextAlign.Center)
                                    .fontColor(
                                        if (idx == this.selectedIdx) {
                                            @r(app.color.selected_date_font_color)
                                        } else {
                                            if (cell.isSupplemental) {
                                                @r(app.color.supplemental_date_font_color)
                                            } else {
                                                @r(app.color.scoped_date_font_color)
                                            }
                                        })
                                    .backgroundColor(
                                        if (idx == this.selectedIdx) {
                                            @r(app.color.selected_date_cell_background)
                                        } else {
                                            if (cell.isSupplemental) {
                                                @r(app.color.background_color)
                                            } else {
                                                @r(app.color.scoped_date_cell_background)
                                            }
                                        })
                                    .borderRadius(12)

                                Text(cell.expense.format(".2"))
                                    .height(14)
                                    .fontSize(12)
                                    .textAlign(TextAlign.Center)
                                    .fontColor(Color.BLUE)
                                    .visibility(if (cell.expense > 0.0) {
                                        Visibility.Visible
                                    } else {
                                        Visibility.Hidden
                                    })

                                Text(cell.income.format(".2"))
                                    .height(14)
                                    .fontSize(12)
                                    .textAlign(TextAlign.Center)
                                    .fontColor(Color.RED)
                                    .visibility(if (cell.income > 0.0) {
                                        Visibility.Visible
                                    } else {
                                        Visibility.Hidden
                                    })
                            }.onClick({_ => this.handleCellClick(cell, idx)})
                        }
                    },
                    keyGeneratorFunc: {c: BillCell, i: Int64 => "${this.year}-${this.month}-${c.day}-${i}"}
                )
            }
                .columnsTemplate("1fr 1fr 1fr 1fr 1fr 1fr 1fr")
                .rowsTemplate(if (this.flowCells.size > 35) {
                    "1fr 1fr 1fr 1fr 1fr 1fr"
                } else {
                    "1fr 1fr 1fr 1fr 1fr"
                })
                .height(if (this.flowCells.size > 35) {
                    360
                } else {
                    300
                })
                .width(100.percent)
                .columnsTemplate("1fr 1fr 1fr 1fr 1fr 1fr 1fr")
                .rowsTemplate(if (this.flowCells.size > 35) {
                    "1fr 1fr 1fr 1fr 1fr 1fr"
                } else {
                    "1fr 1fr 1fr 1fr 1fr"
                })
                .height(if (this.flowCells.size > 35) {
                    360
                } else {
                    300
                })
                .width(100.percent)

            // 当日汇总
            SummaryBar(dayCell: this.selectedDayCell)
            //?! 为什么这样子传对象的两个属性就不行？
            //            SummaryBar(income: this.selectedDayCell.income, expense: this.selectedDayCell.expense)

            // 明细 / 空态
            DetailsList(details: this.selectedDetails)
        }
            .padding(left: 16, right: 16)
            .backgroundColor(@r(app.color.background_color))
            .width(100.percent)
            .height(100.percent)
    }

    private func handleCellClick(cell: BillCell, idx: Int64) {
        if (cell.isSupplemental) {
            if (idx <= 21) {
                this.year = if (this.month == 1) {
                    this.year - 1
                } else {
                    this.year
                }
                this.month = if (this.month == 1) {
                    12
                } else {
                    this.month - 1
                }
            } else {
                this.year = if (this.month == 12) {
                    this.year + 1
                } else {
                    this.year
                }
                this.month = if (this.month == 12) {
                    1
                } else {
                    this.month + 1
                }
            }
            this.selectedDate = DateTime.of(year: this.year, month: this.month, dayOfMonth: cell.day,
                timeZone: TimeZone.Local)
            this.updateMonth()
            return
        }

        this.selectedIdx = idx
        this.selectedDayCell = cell
        this.selectedDate = DateTime.of(year: this.year, month: this.month, dayOfMonth: cell.day,
            timeZone: TimeZone.Local)

        let tmp = ArrayList<BillDetail>()
        for (d in cell.flowDetails) {
            tmp.append(d)
        }
        this.selectedDetails = tmp
        this.selectedIncome = cell.income
        this.selectedExpense = cell.expense
    }

    // mock数据
    private func mockSourceData(): ArrayList<SourceData> {
        let list = ArrayList<SourceData>()
        let tz = TimeZone.Local
        list.append(
            SourceData(false, "慈善捐助", 10.0, "现金", "159****1700",
                DateTime.of(year: 2025, month: 6, dayOfMonth: 12, hour: 9, minute: 24, timeZone: tz),
                @r(app.media.heart)))
        list.append(
            SourceData(false, "晚餐", 24.3, "现金", "159****1700",
                DateTime.of(year: 2025, month: 6, dayOfMonth: 12, hour: 18, minute: 23, timeZone: tz),
                @r(app.media.knives)))
        list.append(
            SourceData(true, "工资", 3000.0, "现金", "159****1700",
                DateTime.of(year: 2025, month: 6, dayOfMonth: 15, hour: 15, minute: 39, timeZone: tz),
                @r(app.media.heart)))
        list.append(
            SourceData(false, "午餐", 56.8, "现金", "159****1700",
                DateTime.of(year: 2025, month: 6, dayOfMonth: 15, hour: 11, minute: 39, timeZone: tz),
                @r(app.media.knives)))
        list.append(
            SourceData(true, "退款", 123.0, "现金", "159****1700",
                DateTime.of(year: 2025, month: 6, dayOfMonth: 25, hour: 10, minute: 35, timeZone: tz),
                @r(app.media.heart)))
        list.append(
            SourceData(false, "晚餐", 56.8, "现金", "159****1700",
                DateTime.of(year: 2025, month: 6, dayOfMonth: 25, hour: 17, minute: 59, timeZone: tz),
                @r(app.media.knives)))
        return list
    }
}

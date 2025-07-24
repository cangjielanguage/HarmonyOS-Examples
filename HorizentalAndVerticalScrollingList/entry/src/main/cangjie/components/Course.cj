/**
 * Created on 2025/7/17
 */
package ohos_app_cangjie_entry.components

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import cj_res_entry.*
import std.collection.*
import ohos_app_cangjie_entry.dataModel.CourseItem

@Builder
public func courseBuilder(msg: CJResource, curHeight: Int64, curWidth: Int64, curBackgroundColor: Color, curFontColor: Color) {
    Row {
        Column {
            Stack {
                Column {
                }
                .backgroundColor(curBackgroundColor)
                .width(100.percent)
                .height(100.percent)
                .opacity(0.7)

                Text(msg)
                .fontSize(12)
                .fontWeight(FontWeight.W400)
                .textAlign(TextAlign.Center)
                .fontColor(curFontColor)
                .opacity(0.9)
                .width(100.percent)
                .height(100.percent)
                .padding(6)
            }
        }
        .padding(6)
        .justifyContent(FlexAlign.Center)
        .width(curWidth)
        .height(curHeight)
        .backgroundColor(Color.WHITE)
    }
}

@Component
public class Course {

    let COURSE_MODEL = ArrayList<CourseItem>([CourseItem(@r(app.string.empty), Color.WHITE),
        CourseItem(@r(app.string.course8), Color(0xEDC7FF)),CourseItem(@r(app.string.course5_1), Color(0xFFE1E8)),
        CourseItem(@r(app.string.course2), Color(0xE1F9FF)),CourseItem(@r(app.string.course1_1), Color(0xE5F0E1)),
        CourseItem(@r(app.string.course7), Color(0xFFDACC)),CourseItem(@r(app.string.course6), Color(0xECFC9A)),
        CourseItem(@r(app.string.course5), Color(0xFFE1E8)),CourseItem(@r(app.string.course4_1), Color(0xFFFCA3)),
        CourseItem(@r(app.string.course4), Color(0xFBF0FF)),CourseItem(@r(app.string.course3), Color(0xFFE4C7)),
        CourseItem(@r(app.string.course1), Color(0xFFF0F0)),CourseItem(@r(app.string.course9), Color(0xECDC96))])

    let data_1: ArrayList<CourseItem> = ArrayList<CourseItem>([COURSE_MODEL[0], COURSE_MODEL[1], COURSE_MODEL[4], COURSE_MODEL[1], COURSE_MODEL[10], COURSE_MODEL[2], COURSE_MODEL[0]])
    let data_2: ArrayList<CourseItem> = ArrayList<CourseItem>([COURSE_MODEL[3], COURSE_MODEL[1], COURSE_MODEL[4], COURSE_MODEL[1], COURSE_MODEL[10], COURSE_MODEL[2], COURSE_MODEL[0]])
    let data_3: ArrayList<CourseItem> = ArrayList<CourseItem>([COURSE_MODEL[5], COURSE_MODEL[8], COURSE_MODEL[9], COURSE_MODEL[0], COURSE_MODEL[0], COURSE_MODEL[7], COURSE_MODEL[10]])
    let data_4: ArrayList<CourseItem> = ArrayList<CourseItem>([COURSE_MODEL[5], COURSE_MODEL[8], COURSE_MODEL[9], COURSE_MODEL[0], COURSE_MODEL[0], COURSE_MODEL[7], COURSE_MODEL[10]])
    let data_5: ArrayList<CourseItem> = ArrayList<CourseItem>([COURSE_MODEL[11], COURSE_MODEL[1], COURSE_MODEL[2], COURSE_MODEL[0], COURSE_MODEL[0], COURSE_MODEL[0], COURSE_MODEL[0]])
    let data_6: ArrayList<CourseItem> = ArrayList<CourseItem>([COURSE_MODEL[11], COURSE_MODEL[12], COURSE_MODEL[2], COURSE_MODEL[12], COURSE_MODEL[0], COURSE_MODEL[0], COURSE_MODEL[0]])
    let data_7: ArrayList<CourseItem> = ArrayList<CourseItem>([COURSE_MODEL[11], COURSE_MODEL[12], COURSE_MODEL[2], COURSE_MODEL[12], COURSE_MODEL[4], COURSE_MODEL[5], COURSE_MODEL[0]])
    let data_8: ArrayList<CourseItem> = ArrayList<CourseItem>([COURSE_MODEL[0], COURSE_MODEL[0], COURSE_MODEL[6], COURSE_MODEL[1], COURSE_MODEL[4], COURSE_MODEL[5], COURSE_MODEL[6]])

    let data: ArrayList<ArrayList<CourseItem>> = ArrayList<ArrayList<CourseItem>>([data_1, data_2, data_3, data_4, data_5, data_6, data_7, data_8])

    @Prop var horizontalScroller: Scroller
    @Prop var verticalScroller: Scroller
    @Prop var classScroller: Scroller
    @Prop var timeScroller: Scroller
    @Prop var weekdaysScroller: Scroller

    let arr: ArrayList<Int64> = ArrayList<Int64>([0, 1, 2, 3, 4, 5, 6, 7])

    public func build() {
        Column {
            Scroll(this.horizontalScroller) {
                Column {
                    Scroll(this.verticalScroller) {
                        Column {
                            ForEach(arr, { index: Int64, idx: Int64 =>
                                Row {
                                    ForEach(data[arr[index]], { item: CourseItem, idx: Int64 =>
                                        courseBuilder(item.name, 100, 120, item.backColor, Color.BLACK)
                                    })
                                }
                            })
                        }
                    }
                    .scrollBar(BarState.Off)
                    .scrollable(ScrollDirection.Vertical)
                    .height(100.percent)
                    .width(7 * 120 - 10)
                    .onScrollFrameBegin({ offset, state =>
                        this.classScroller.scrollBy(xOffset: 0.0, yOffset: offset)
                        this.timeScroller.scrollBy(xOffset: 0.0, yOffset: offset)
                        return offset
                    })
                }
            }
            .padding(top: 4, left: 4, right: 4, bottom: 20)
            .scrollBar(BarState.Off)
            .scrollable(ScrollDirection.Horizontal)
            .onScrollFrameBegin({ offset, state =>
                this.weekdaysScroller.scrollBy(xOffset: offset, yOffset: 0.0)
                return offset
            })
        }
        .zIndex(-100)
        .width(70.percent)
    }
}
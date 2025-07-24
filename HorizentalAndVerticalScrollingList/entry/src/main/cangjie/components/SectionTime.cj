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

extend Text {
    func sectionText() {
        this.fontSize(14)
            .fontWeight(FontWeight.W400)
            .textAlign(TextAlign.Center)
            .fontColor(Color.BLACK)
            .width(100.percent)
            .height(30.percent)
            .align(Alignment.Bottom)
            .lineHeight(10)
    }

    func timeText() {
        this.fontSize(12)
            .textAlign(TextAlign.Start)
            .fontColor(Color.BLACK)
            .width(100.percent)
            .height(30.percent)
            .align(Alignment.Bottom)
            .lineHeight(10)
    }

}

extend Column {
    func sectionCol() {
        this.padding(4)
            .justifyContent(FlexAlign.Center)
            .width(50)
            .height(100)
            .backgroundColor(Color.WHITE)
    }
}

@Component
public class SectionTime {

    @Prop var classIndex: Array<String>
    @Prop var classScroller: Scroller
    @Prop var verticalScroller: Scroller
    @Prop var timeScroller: Scroller
    @Prop var classTime: Array<String>

    public func build() {

        Column {
            Row {
                Column {
                    Scroll(classScroller) {
                        Column {
                            ForEach(classIndex, {item: String, _: Int64 =>
                                Column {
                                    Text(item).sectionText()
                                }
                                .padding(4)
                                .justifyContent(FlexAlign.Center)
                                .width(50)
                                .height(100)
                                .backgroundColor(Color.WHITE)
                            })
                        }
                    }
                    .backgroundColor(Color(0xF8F8FF))
                    .scrollBar(BarState.Off)
                    .onScrollFrameBegin({ offset, state =>
                        this.verticalScroller.scrollBy(xOffset: 0.0, yOffset: offset)
                        this.timeScroller.scrollBy(xOffset: 0.0, yOffset: offset)
                        return offset
                    })
                }

                Column {
                    Scroll(timeScroller) {
                        Column {
                            ForEach(this.classTime, {item: String, _: Int64 =>
                                Column {
                                    Text(item.split('-')[0] + ' -')
                                    .timeText()
                                    Text(item.split('-')[1])
                                    .timeText()
                                }
                                .padding(top: 10, bottom: 10, left: 6, right: 6)
                                .justifyContent(FlexAlign.Center)
                                .width(60)
                                .height(100)
                                .backgroundColor(Color.WHITE)
                            })
                        }
                    }
                    .backgroundColor(Color(0xF8F8FF))
                    .scrollBar(BarState.Off)
                    .onScrollFrameBegin({ offset, state =>
                        this.verticalScroller.scrollBy(xOffset: 0.0, yOffset: offset)
                        this.classScroller.scrollBy(xOffset: 0.0, yOffset: offset)
                        return offset
                    })
                }
            }
        }
        .width(110)
        .height(100.percent)
        .backgroundColor(Color.WHITE)
        .shadow(radius: 45, color: Color(0x25000000), offsetY: -15)
        .padding(top: 4, bottom: 20)
    }
}
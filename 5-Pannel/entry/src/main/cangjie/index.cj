package ohos_app_cangjie_entry

import std.math.abs
import std.collection.ArrayList

import kit.ArkUI.*
import ohos.resource.*
import ohos.arkui.state_macro_manage.*

import ohos_app_cangjie_entry.model.*
import ohos_app_cangjie_entry.components.*

@Entry
@Component
class EntryView {
    @State var isShow: Bool = false
    @State var isShowDown: Bool = true
    @State var msgTxt: String = 'AIS信息'
    @State var miniTxt: String = '微档案'
    @State var weatherTxt: String = '气象信息'
    @State var msgData: ArrayList<Array<String>> = shipInfo
    var xStart: Float64 = 0.0
    var xEnd: Float64 = 0.0

    public var listScroller: Scroller = Scroller()

    func build() {
        Stack(alignContent: Alignment.TopStart) {
            RelativeContainer {
                if (!this.isShow) {
                    Title(isShow: isShow, isShowDown: isShowDown)
                }

                if (this.isShow) {
                    Column {}
                    .id('_padding')
                    .width(100.percent)
                    .height(100.percent)
                    .backgroundColor(Color(0, 0, 0, alpha: 0.4))
                    .alignRules(AlignRuleOption(right: HorizontalAlignParam('__container__', HorizontalAlign.End)))
                    .onClick({
                        evt =>
                            this.isShow = false
                            this.isShowDown = true
                    })

                    StatusHead(isShow: isShow)

                    List(space: 11, scroller: this.listScroller) {
                        ShipImg(isShow: isShow, isShowDown: isShowDown)
                        ShipDirection()
                        MsgItem(msgTxt: msgTxt, data: msgData)
                        MsgItem(msgTxt: miniTxt, data: msgData)
                        MsgItem(msgTxt: weatherTxt, data: msgData)
                    }
                    .alignListItem(ListItemAlign.Start)
                    .id('scrollPart')
                    .alignRules(AlignRuleOption(top: VerticalAlignParam('statusHead', VerticalAlign.Bottom), left: HorizontalAlignParam('__container__', HorizontalAlign.Start)))
                    .width(290)
                    .height(100.percent)
                    .padding(bottom: 60)
                    .edgeEffect(EdgeEffect.None)
                    .scrollBar(BarState.Off)
                    .backgroundColor(Color.White)
                    .onTouch({ event =>
                        match (event.eventType) {
                        	case TouchType.Down => this.xStart = event.touches[0].x
                            case TouchType.Up =>
                                this.xEnd = event.touches[0].x
                                var moveWidth = abs(xStart - xEnd)
                                if (moveWidth >= 90.0 && xEnd < xStart) {
                                    this.isShow = false
                                } else {
                                    this.isShow = true
                                }
                            case _ => ()
                        }
                    })
                    .align(Alignment.Start)
                }
            }
            .backgroundImage(@r(app.media.background_map))
            .transition(TransitionEffect.opacity(0.99))
        }
        .transition(TransitionEffect.opacity(0.99))
    }
}

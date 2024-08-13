/**
 * Created on 2024/8/9
 */
package ohos_app_cangjie_entry.components.index

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos.resource_manager.*
import cj_res_entry.app

class TabData {
    public TabData(let src: CJResource, let title: String) {}
}


@Component
public class TabBtn{
    // 图标
    @Prop var src: CJResource

    // 标题
    @Prop var title: String

    // 字体和图标的颜色
    @Prop var color: UInt32

    func build() {
        Column() {
            Image(src).size(width: 25, height: 25).fillColor(color)
            .margin(bottom:5)

            Text(title).fontSize(10).fontColor(color)
        }
    }
}

@Component
public class TabBar {
    // 当前活跃的Tab的序号
    @Link var activeInd: Int64

    // Tab序号变化
    @Prop var onChange: (Int64) -> Unit

    let dataSource = Array<TabData>([
            TabData(@r(app.media.message), "消息"),
            TabData(@r(app.media.channel), "频道"),
            TabData(@r(app.media.video), "短视频"),
            TabData(@r(app.media.associates), "联系人"),
            TabData(@r(app.media.dynamic), "动态")
        ])

    func build() {
        Row() {
            ForEach(dataSource, itemGeneratorFunc: { elem: TabData, index: Int64 =>
                    Column() {
                        if (index == activeInd) {
                            TabBtn(src: elem.src, title: elem.title, color: 0x3087fb)
                        } else {
                            TabBtn(src: elem.src, title: elem.title, color: 0x000000)
                        }
                    }.onClick({ e: ClickEvent => onChange(index) })
                }
            )
        }.width(100.percent).padding(left: 20, right: 20, top: 10)
        .height(90)
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Top)
        .backgroundColor(0xf8f8f8)
    }
}
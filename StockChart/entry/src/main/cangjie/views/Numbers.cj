/**
 * Created on 2025/7/31
 */
package ohos_app_cangjie_entry.views

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.constants.*

@Component
public class Numbers {

    func build() {
        Column(5) {
            mainData()
            otherData()
            tags()
        }
    }
}

@Builder
func mainData() {
    Row(5) {
        Text("3615.72")
            .numberStyle(color: StyleConstants.INCREASE_COLOR, size: 22)

        Text("+6.01")
            .offset(x: 0, y: -3)
            .numberStyle(color: StyleConstants.INCREASE_COLOR)

        Text("+0.17%")
            .offset(x: 0, y: -3)
            .numberStyle(color: StyleConstants.INCREASE_COLOR)
    }
    .width(StyleConstants.FULL_WIDTH)
    .alignItems(VerticalAlign.Bottom)
}

@Builder
func otherData() {
    Row(20) {
        Row(5) {
            Text("成交量").wordStyle()
            Text("6.37亿手").numberStyle()
        }

        Row(5) {
            Text("成交额").wordStyle()
            Text("8196亿").numberStyle()
        }

        Row(5) {
            Text("振  幅").wordStyle()
            Text("1.18%").numberStyle()
        }
    }
    .width(StyleConstants.FULL_WIDTH)
}

@Builder
func tags() {
    Row(5) {
        Text("综合指数")
            .tagStyle(Color(0xe6f1ff), Color(0x007ef0))

        Text("估值高")
            .tagStyle(Color(0xeeeeee), StyleConstants.GRAY_COLOR)

        Text("景气度较高")
            .tagStyle(Color(0xfff3e5), Color(0xff8900))
    }
    .width(StyleConstants.FULL_WIDTH)
}

extend Text {

    func wordStyle() {
        this.fontSize(12)
            .fontColor(StyleConstants.GRAY_COLOR)
    }

    func numberStyle(color!: Color = Color.BLACK, size!: Int64 = 12) {
        this.fontSize(size)
            .fontColor(color)
            .fontWeight(FontWeight.Medium)
    }

    func tagStyle(bgColor: Color, ftColor: Color) {
        this.padding(3)
            .fontSize(12)
            .borderRadius(3)
            .fontColor(ftColor)
            .backgroundColor(bgColor)
    }
}
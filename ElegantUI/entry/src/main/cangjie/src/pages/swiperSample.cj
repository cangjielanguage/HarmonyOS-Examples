package ohos_app_cangjie_entry.pages

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
import ohos.state_macro_manage.*

const YLH = 0x24271Eu32
@Component
class PageBar {
    var controller: SwiperController // 自定义组件中也可以持有普通成员变量，实例化时仍通过命名参数传递
    func build() {
        Row {
            Button("上一页").margin(right: 100).backgroundColor(YLH).fontColor(Color.WHITE)
            .onClick({ evt => controller.showPrevious() })
            Button("下一页").backgroundColor(YLH).fontColor(Color.WHITE)
            .onClick({ evt => controller.showNext() })
        }
    }
}

extend Text {
    func style(color: UInt32) {
        this.size(width: 100.percent, height: 500.px).backgroundColor(color).fontColor(Color.WHITE)
    }
}

extend Swiper {
    func style() {
        this.width(100.percent).margin(bottom: 20, top: 100)
            .onChange({ index => nativeLog("Swiper onChanged: ${index}") })
    }
}

@Entry
@Component
class SwiperView {
    var ctr1: SwiperController = SwiperController()
    var ctr2: SwiperController = SwiperController()

    func build() {
        Column {
            Swiper(ctr1) {
                Text("铜器青").style(0x283F3E)
                Text("藏花红").style(0xE9A182)
                Text("淡土棕").style(0x824E40)
            }.style().autoPlay(true).duration(500).vertical(true)

            PageBar(controller: ctr1)

            Swiper(ctr2) {
                Text("长石灰").style(0x313534)
                Text("金鸢黄").style(0xF0A72E)
                Text("淡玫灰").style(0xAE7F77)
            }.style().autoPlay(false).digital(true)

            PageBar(controller: ctr2)
        }.width(100.percent)
    }
}
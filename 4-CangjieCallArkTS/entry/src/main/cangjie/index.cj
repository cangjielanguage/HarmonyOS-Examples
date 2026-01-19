package ohos_app_cangjie_entry

import kit.ArkUI.*
import ohos.resource.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_entry.service.LocationService
import ohos_app_cangjie_entry.entity.Location

@Entry
@Component
class EntryView {
    @State var latitude: Float64 = 0.0
    @State var longitude: Float64 = 0.0
    @State var locationSwitch: String = ""
    let locationService = LocationService.getInstance()

    func update() {
        this.locationSwitch = if (locationService.isLocationEnabled()) { "开启" } else { "关闭" }
        locationService.getCurrentLocation() { location: Location =>
            this.latitude = location.latitude
            this.longitude = location.longitude
        }
    }

    func build() {
        Row() {
            Column() {
                Image(@r(app.media.earth)).width(250.lpx).margin(bottom: 40.lpx)

                Column(space: 20.px) {
                    Text("定位服务: ${locationSwitch}").fontSize(18.fp)
                    Text("纬度: ${latitude}").fontSize(18.fp)
                    Text("经度: ${longitude}").fontSize(18.fp)
                }
                .alignItems(HorizontalAlign.Start)
                .margin(bottom: 60.lpx)

                Button("获取当前位置")
                .shape(ButtonType.Normal)
                .fontColor(0x0000).fontSize(16.fp)
                .backgroundColor(0xffffff)
                .border(width: 4.px, color: Color(0x0000), radius: 12.px, style: BorderStyle.Solid)
                .onClick({ _ => update() })
            }
            .width(500.lpx)
            .height(800.lpx)
            .padding(20.lpx)
            .border(width: 6.px, color: Color(0x66a3a3a3), radius: 12.px, style: BorderStyle.Solid)
            .shadow(radius: 6.0, color: Color(0xf5f5f5), offsetX: 20.0, offsetY: 20.0)
        }
        .width(100.percent)
        .height(90.percent)
        .justifyContent(FlexAlign.Center)
    }
}

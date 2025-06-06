/**
 * Created on 2025/5/30
 */
package ohos_app_cangjie_entry.components

import ohos.base.*
import ohos.component.*
import ohos.state_macro_manage.*
internal import ohos.state_manage.ObservedProperty
internal import ohos.state_manage.LocalStorage
internal import ohos.state_manage.SubscriberManager
internal import ohos.state_manage.ViewStackProcessor

@Component
public class startwave {

    func build() {
        Column {
            Text("📷 识别指南")
            .fontSize(24)
            .margin(top: 60)

            Text("· 点击【相机】拍摄照片")
            .fontSize(16)
            .margin(top: 10)

            Text("· 点击【图库】选择已有图片")
            .fontSize(16)
            .margin(top: 10)

            Text("· 点击【文件】选择支持格式的文件")
            .fontSize(16)
            .margin(top: 10)

            Text("( 支持 JPG/PNG/PDF 格式文件 )")
            .fontSize(16)
            .margin(top: 10)

        }.width(100.percent)
        .height(100.percent)
        .padding(top : 5, bottom: 35)
    }
}
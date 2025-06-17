/**
 * Created on 2025/5/29
 */
package ohos_app_cangjie_entry.components

import ohos.state_macro_manage.Component
import ohos.state_macro_manage.r
import ohos.state_macro_manage.State

@Component
public class start_page {

    func build() {
        Column {
            Image(@r(app.media.ocr_1)).height(100).margin(30).padding(top: 20)
            Text("📷 识别指南")
            .fontSize(24)
            .margin(top: 60)

            Text("· 点击【拍照】拍摄照片")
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
        .backgroundColor(0xe0ffff)
        .padding(top : 5, bottom: 35)
    }
}
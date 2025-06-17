package ohos_app_cangjie_entry.pages

import ohos.component.Text
import ohos.component.Button
import ohos.component.Column
import ohos.state_macro_manage.Consume
import ohos.component.CustomView
import ohos.state_manage.LocalStorage
import ohos.state_manage.ObservedProperty
import ohos.state_manage.SubscriberManager
import ohos.state_manage.ViewStackProcessor
import ohos.state_macro_manage.State
import ohos.state_macro_manage.Component
import ohos.state_macro_manage.HybridComponentEntry
import ohos.hybrid_base.CJPageEntry
import ohos.hybrid_base.HybridComponentBase
import cj_res_entry.app
import ohos.base.AppLog
internal import std.collection.*
import ohos_app_cangjie_entry.interop.*
import ohos.component.LegalCallCheck
import ohos_app_cangjie_entry.utils.*
import ohos_app_cangjie_entry.utils.FileType
import ohos.state_macro_manage.Provide
import ohos.state_macro_manage.r
import ohos.state_macro_manage.Watch
import ohos_app_cangjie_entry.utils.GeneralDataSource
import ohos_app_cangjie_entry.components.*
import ohos.base.LengthProp

import ohos_app_cangjie_entry.Data_type.*
import ohos.component.ViewBuilder
import ohos_app_cangjie_entry.components.*
import ohos.component.*


// 主视图组件 - 作为ArkTS页面的入口点
@HybridComponentEntry  // 标记为ArkTS可调用的入口组件
@Component
public class Main_views {

    // 附件数据源
    @Provide
    var attachments: GeneralDataSource<AttachmentInfo> = GeneralDataSource<AttachmentInfo>()

    // 是否显示起始引导页
    @Provide
    var start: Bool = true

    // 是否有文件被选中 - 监听变化
    @Provide @Watch[onAttachmentsChanged]
    var filePicked: Bool = false

    // 所有文件是否有效 - 监听变化
    @Provide @Watch[onAttachmentsChanged]
    var filesAreValid: Bool = false

    // 当附件状态变化时触发的回调
    func onAttachmentsChanged() {
        // 可以在这里添加附件变化时的额外逻辑
        // 例如：更新UI状态、验证文件有效性等
    }

    func build() {
        Column() {
            Row() {
                Text("OCR").fontSize(12)
            }
            .width(100.percent)
            .borderWidth(1).borderColor(0xf0f0f0)
            .justifyContent(FlexAlign.Center)
            .expandSafeArea(
                types: [SafeAreaType.SYSTEM],
                edges: [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM]
            )
            // 根据start状态显示不同内容
            if (start) {
                // 显示起始引导页组件
                start_page()
            } else {
                // 显示文件操作区域
                Column(){
                    // 文件展示行组件 - 显示已选择的文件
                    FileLine()

                }.height(100.percent).width(100.percent)
            }
            // 底部选择器组件（拍照/图库/文件）
            picker()
        }
        .height(680)
        .width(400)

    }
}
/**
 * Created on 2025/5/28
 */
package ohos_app_cangjie_entry.components

import ohos.component.Text
import ohos.component.Button
import ohos.component.Column
import ohos.state_macro_manage.Consume
import ohos.component.CustomView
import ohos.state_manage.LocalStorage
import ohos.state_manage.ObservedProperty
import ohos.state_manage.SubscriberManager
import ohos.state_macro_manage.Builder
import ohos.state_manage.ViewStackProcessor
import ohos.state_macro_manage.State
import ohos.state_macro_manage.Component
import ohos.state_macro_manage.r
import ohos.state_macro_manage.HybridComponentEntry
import ohos.hybrid_base.CJPageEntry
import ohos.hybrid_base.HybridComponentBase
import cj_res_entry.app
import ohos.base.AppLog
internal import std.collection.*
import ohos_app_cangjie_entry.interop.*
import ohos_app_cangjie_entry.utils.*
import ohos_app_cangjie_entry.utils.FileType
import ohos_app_cangjie_entry.utils.GeneralDataSource

import ohos_app_cangjie_entry.Data_type.*
import ohos.component.ViewBuilder
import ohos_app_cangjie_entry.interop.showToast


// 选择器按钮的UI组件
@Builder
public func Selector(image: CJResource, caption: CJResource, onClick!: () -> Unit = {=>}) {
    Column {
        Column {
           Image(image).width(25).height(25)
        }
        .width(110)
        .height(75)
        .backgroundColor(0xf0f0f0)
        .borderRadius(20)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .onClick { _ => onClick() }  // 点击事件处理

        // 按钮文字说明
        Text(caption)
        .fontColor(@r(app.color.text_color))
        .fontSize(12)
        .margin(top: 5)
    }.margin(top:5)
}

// 文件选择器组件
@Component
protected class picker {
    // 从父组件消费的状态变量
    @Consume var filesAreValid: Bool       // 文件是否有效标志
    @Consume var filePicked: Bool          // 是否已选择文件标志
    @Consume var attachments: GeneralDataSource<AttachmentInfo>  // 附件数据源
    @Consume var start: Bool               // 是否显示起始页标志

    // 构建UI
    public func build() {
        Row {
            // 拍照OCR按钮
            Selector(@r(app.media.cam), @r(app.string.photo_ocr), onClick: { =>
                start = false  // 隐藏起始页
                // 调用ARKTS实现的拍照OCR功能
                arkOcrWithCamera() { image, stage =>
                    // 处理OCR结果回调
                    handleOcrResult(image, stage, true)
                }
            })

            // 图片OCR按钮
            Selector(@r(app.media.pic), @r(app.string.image_ocr), onClick: { =>
                start = false
                // 调用ARKTS实现的图片选择OCR功能
                arkOcrWithSelectedImage() { image, stage =>
                    handleOcrResult(image, stage, true)
                }
            })

            // 文档OCR按钮
            Selector(@r(app.media.attachment), @r(app.string.document_label), onClick: { =>
                start = false
                // 调用ARKTS实现的文档选择OCR功能
                arkOcrWithDocument() { doc, stage =>
                    handleOcrResult(doc, stage, false)
                }
            })
        }
        .width(100.percent).borderWidth(1).borderColor(0xf0f0f0)
        .padding(left: 20, right: 20, bottom: 5)
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Bottom)
    }

    // 处理OCR结果回调
    func handleOcrResult(fileInfo: OcrFileInfo, stage: Int8, isImage: Bool) {
        // 确定日志标签（图片或文档）
        let tag = if (isImage) { "OcrWithImage" } else { "OcrWithDoc" }

        // 转换处理阶段枚举
        let ps = ProcessStage.fromInt8(stage)
        AppLog.info("[${tag}] ${ps}, size: ${fileInfo.size}, ocrResult/reason: ${fileInfo.ocrResult}")

        if (let UPLOADING <- ps) {
            var duplicate = false
            var duplicateFileName: String = ""
            for (i in 0..attachments.totalCount()) {
                if (attachments[i].uri == fileInfo.uri) {
                    duplicate = true
                    duplicateFileName = getFileName(fileInfo.uri)  // 获取重复文件的文件名
                    break
                }
            }
            if(!duplicate){
                showToast("开始处理: ${getFileName(fileInfo.uri)}")
                let attachInfo = AttachmentInfo(fileInfo, if (isImage) { FileType.Image } else { FileType.Document }, attachments.totalCount())
                attachments.append(attachInfo)
                // 添加到附件列表后，更新状态
                filePicked = true
                // 初始时认为无效，直到解析完成
                filesAreValid = false
            }else {
                showToast("重复文件: ${duplicateFileName}")
                AppLog.warn("[${tag}] duplicate file: ${fileInfo.uri}, skip adding")
            }
        }
        // 处理其他阶段（解析中/完成/失败）
        else {
            // 查找当前附件列表中与fileInfo.uri相同的附件（因为可能顺序变化，但uri唯一）
            for (i in 0..attachments.totalCount()) {
                let item = attachments[i]
                if (item.uri == fileInfo.uri) {
                    item.stage = ps
                    if (let FINISHED <- ps) {
                        if (!fileInfo.ocrResult.isEmpty()) {
                            showToast("处理完成: ${getFileName(fileInfo.uri)}")
                            item.ocrResult = fileInfo.ocrResult
                        }
                    }
                    attachments.update(i, item, notify: true)
                    break
                }
            }
        }
    }
}
/**
 * Created on 2025/5/28
 */
package ohos_app_cangjie_entry.components

import ohos.state_macro_manage.Consume
import ohos.state_macro_manage.Component
import ohos.state_macro_manage.r
import ohos.state_macro_manage.State

import ohos_app_cangjie_entry.utils.*
import ohos_app_cangjie_entry.interop.OcrFileInfo
import ohos_app_cangjie_entry.interop.ProcessStage
import ohos_app_cangjie_entry.Data_type.*
import ohos_app_cangjie_entry.interop.*

// 每一个附件信息所对应的附件栏中的项，用于调用后者的update函数来更新其中的状态变量。
protected let fileItemsMap = HashMap<AttachmentInfo, FileItem>()

func isValid(info: AttachmentInfo) {
    match (info.stage) {
        case FINISHED =>  // 解析完成状态
            // 检查OCR结果是否为空
            if (info.ocrResult.isEmpty()) {
                false  // 结果为空则无效
            } else {
                true   // 结果非空则有效
            }
        case FAILED => false  // 解析失败状态直接无效
        case _ => true        // 其他状态（上传中/等待中/解析中）视为有效
    }
}

// 获取文件项的提示文本
func getFileItemTips(info: AttachmentInfo) {
    match (info.stage) {
        case PENDING => getResourceString(@r(app.string.pending))
        case PARSING => getResourceString(@r(app.string.parsing))
        case FINISHED =>
            if (info.ocrResult.isEmpty()) {
                getResourceString(@r(app.string.no_text))
            } else {
                "${getFileExt(info.uri)} ${getSizeStr(info.size)}"
            }
        case FAILED => getResourceString(@r(app.string.parse_failed))
        case _ => getResourceString(@r(app.string.uploading))
    }
}

// 附件栏的每一个文件。
@Component
public class FileItem {
    var uri: String = ""
    var icon: CJResource
    var index: Int64
    var kind: FileType
    @State var tips: String = getResourceString(@r(app.string.uploading))
    @State var valid: Bool = true
    @Consume var filePicked: Bool
    @Consume var filesAreValid: Bool
    @Consume var attachments: GeneralDataSource<AttachmentInfo>

    protected func aboutToAppear(): Unit {
        AppLog.info("[Attachment] new FileItem: ${getFileName(uri)}, index=${index}")
        let info = attachments[index]
        fileItemsMap.put(info, this)
    }

    protected func aboutToDisappear(): Unit {
        AppLog.info("[Attachment] delete FileItem: ${getFileName(uri)}, index=${index}")
    }

    func build() {
        Column(){
            // 文件预览图
            if( kind.isImage() && uri != "" ){
                Image(this.uri).width(150).height(150).borderWidth(1).borderColor(@r(app.color.input_box_border)).objectFit(ImageFit.Cover)
            }else{
                Image(icon).width(150).height(150)
            }
            // 文件信息区域
            Stack(Alignment.TopEnd) {
                Row {
                    Image(icon).width(30).height(30)
                    Column {
                        Text(getFileName(uri)).style(getResourceColor(@r(app.color.text_color)), 16, WIDTH - 50)
                        Text(tips).style(if (valid) { Color(0x777777) } else {
                            showToast("文件处理失败 ！！: ${getFileName(uri)}")
                            Color.RED
                        }, 14, WIDTH - 50)
                    }
                    .justifyContent(FlexAlign.Start)
                }
                .borderRadius(10)
                .borderColor(@r(app.color.input_box_border))
                .borderWidth(1)
                .width(WIDTH - 6)
                .height(HEIGHT - 6)
                .margin(top: 6, right: 6)
                .justifyContent(FlexAlign.SpaceAround)
                // 删除按钮
                Image(if (valid) { @r(app.media.close) } else { @r(app.media.close_white) })
                    .width(18)
                    .height(18)
                    .borderWidth(1)
                    .borderRadius(10)
                    .borderColor(if (valid) { getResourceColor(@r(app.color.input_box_border)) } else { Color.RED })
                    .backgroundColor(if (valid) { getResourceColor(@r(app.color.item_background)) } else { Color.RED })
                    .onClick { _ =>
                        let info = attachments[index]
                        let uri = info.uri
                        AppLog.info("[Attachment] remove file ${index}: ${uri}")
                        // 从全局集合中移除
                        fileItemsMap.remove(info)
                        // 从数据源中删除
                        attachments.delete(index)

                        /** 更新后续文件的索引
                        // 这里是由于该组件保存的index无法被刷新，在删除非最后一个元素时，其后的组件中保存的index的值不对，
                        // 所以在这里手动遍历刷新。
                        // 虽然可以在GeneralDataSource::delete的方法中每次都调用notifyChange，但是这会导致在删除最后一个元素时，
                        /  虽然UI上各组件还在原位置，但是实际位置在屏幕顶部，导致无法再点击删除。
                        **/
                        for (i in index..attachments.totalCount()) {
                            if (let Some(v) <- fileItemsMap.get(attachments[i])) {
                                AppLog.info("[Attachment] update index ${v.index} -> ${i}")
                                v.index = i
                            }
                        }
                        onAttachmentsDeleted()
                    }
            }.width(WIDTH)
            .height(HEIGHT)
        }.padding(top: 5)
    }

    /**
     *   处理附件删除后的状态更新
     */
    func onAttachmentsDeleted() {
        if (attachments.totalCount() == 0) {
            showToast("所有文件已清除")
            AppLog.info("[Attachment] all files have been cleared")
            filePicked = false
            filesAreValid = false
        } else {}
    }

}

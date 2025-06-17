/**
 * Created on 2025/2/12
 */
package ohos_app_cangjie_entry.components

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
internal import ohos_app_cangjie_entry.utils.GeneralDataSource
internal import ohos.resource_manager.ResourceManager
internal import ohos.pasteboard.getSystemPasteboard
import ohos.state_macro_manage.r
internal import ohos.pasteboard.createData
internal import std.collection.HashMap
internal import std.collection.HashSet
internal import std.collection.ArrayList
internal import std.time.DateTime
internal import std.time.Duration
internal import std.time.Month
internal import std.fs.Path
internal import std.convert.Parsable
internal import cj_res_entry.app
internal import cj_res_entry.sys

import ohos.state_macro_manage.*

import ohos_app_cangjie_entry.interop.OcrFileInfo
import ohos_app_cangjie_entry.Data_type.*
import ohos.concurrency.launch

extend Text {
    func style(fcolor: Color, fsize: Int64, width: Int64) {
        this.fontColor(fcolor)
        .fontSize(fsize)
        .width(width)
        .maxLines(1)
        .textOverflow(TextOverflow.Ellipsis)
    }
}

const WIDTH: Int64 = 200
const HEIGHT: Int64 = 60

/**
 * FileLine组件
 * 展示用户选择的附件列表和OCR提取的文本内容
*/
@Component
public class FileLine {
    @Provide var fileLineHeight: Int64 = 0 // 附件栏的高度，有文件时非0，没文件时为0
    @Consume var filePicked: Bool          // 聊天页面中定义的状态变量，根据它来控制附件栏高度
    @Consume var attachments: GeneralDataSource<AttachmentInfo>

    let scroller: Scroller = Scroller()
    let now = { => DateTime.now().toString('yyyy-MM-dd HH:mm:ss') }

    func setHeight() {
        if (filePicked) { 100.percent } else { 0.percent }
    }

    func onButtonClick(){
        scroller.scrollEdge(Edge.Top)
    }

    func build() {
        Scroll(scroller) {
            Column(20) {
                LazyForEach(attachments, itemGeneratorFunc: { item: AttachmentInfo, idx: Int64 =>
                    Column {
                        Column(3) {
                            Row() {
                                Text(now()).fontSize(12)
                            }.width(100.percent)
                            .justifyContent(FlexAlign.End)
                            .margin(right: MARGIN)

                            Row() {
                                if( item.kind.isImage() && item.uri != "" ){
                                    Image(item.uri).width(100).height(100).borderWidth(1).objectFit(ImageFit.Cover)
                                }else{
                                    Image(@r(app.media.file)).width(100).height(100)
                                }
                                Row().width(10)
                                Image(Me.icon).width(SIZE).height(SIZE).borderRadius(SIZE / 2).backgroundColor(0xf0f0f0)
                            }.justifyContent(FlexAlign.End)
                             .alignItems(VerticalAlign.Top)
                             .width(100.percent)

                            FileItem(
                                uri: item.uri,
                                icon: item.kind.icon(),
                                index: idx,
                                kind: item.kind,
                                tips: getFileItemTips(item),
                                valid: isValid(item)
                            )
                        }.width(100.percent)
                        .padding(right: 5, left: 10)

                        Column().height(10)

                        if(!item.ocrResult.isEmpty()){
                            ChatBlock(message:item.ocrResult )
                        }

                        Image(@r(app.media.top)).fillColor(0xffffff)
                        .size(width:20,height:20)
                        .onClick({
                            e:ClickEvent => this.onButtonClick()
                        })
                    }.padding(top: 5,right: 8,bottom: 5)
                }
                , keyGeneratorFunc: { item: AttachmentInfo, idx: Int64 =>
                    item.index = idx
                    item.hashCode().toString()
                 })
            }
         }.align(Alignment.TopStart)
          .layoutWeight(1)
          .backgroundColor(0xe0ffff)
    }
}

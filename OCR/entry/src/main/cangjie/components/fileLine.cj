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
import ohos.component.*

import ohos.state_macro_manage.Provide
import ohos.state_macro_manage.Consume
import ohos.state_macro_manage.Component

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

    func setHeight() {
        if (filePicked) { 100.percent } else { 0.percent }
    }


    func build() {
        // 水平滚动容器，允许附件栏横向滚动
        Scroll(scroller){
            Row {
                // 附件列表
                List {
                    LazyForEach(attachments, itemGeneratorFunc: { item: AttachmentInfo, idx: Int64 =>
                        ListItem {
                            // 垂直布局包含三部分：标题、OCR结果、文件信息
                            Column {
                                // 1. 标题行 - "提取文本"
                                Row {
                                    Text("  提取文本  ")
                                    .backgroundColor(Color.GRAY)
                                    .fontColor(Color.WHITE)
                                    .borderRadius(10).height(20)
                                    .fontSize(10)
                                    }.padding(top: 10)

                                // 2. OCR结果展示区域
                                Column {
                                    Scroll(scroller) {
                                        Text(item.ocrResult)
                                            .width(100.percent)
                                            .fontSize(14)
                                            .textAlign(TextAlign.Start)
                                            .textOverflow(TextOverflow.Ellipsis)
                                            .padding(8)
                                            .backgroundColor(0xF5F5F5)
                                            .borderRadius(8)
                                    }.height(500)
                                    .scrollBar(BarState.Auto)
                                    .padding(left: 15, right: 15)
                                }.layoutWeight(1).justifyContent(FlexAlign.Start).padding(top: 10)

                                // 3. 文件信息展示组件
                                FileItem(
                                    uri: item.uri,
                                    icon: item.kind.icon(),
                                    index: idx,
                                    kind: item.kind,
                                    tips: getFileItemTips(item),
                                    valid: isValid(item)
                                )
                            }.padding(top:5, bottom: 5,right: 8).height(100.percent)
                        }.height(660)
                    }, keyGeneratorFunc: { item: AttachmentInfo, idx: Int64 =>
                        item.index = idx
                        item.hashCode().toString()
                    })
                }
                .scrollBar(BarState.Auto)
                .height(setHeight())
                .width(100.percent)
                .listDirection(Axis.Horizontal)
                .align(Alignment.Center)
                .layoutWeight(1)
            }.width(100.percent).height(100.percent).padding(top : 5, bottom : 5)
        }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Auto)
    }
}

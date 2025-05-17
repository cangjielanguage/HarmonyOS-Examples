package ohos_app_cangjie_entry

import ohos.base.*
import ohos.component.*
import ohos.state_macro_manage.*
import ohos.concurrency.launch
import ohos.state_manage.*
import cj_res_entry.*
import ohos.resource_manager.*
import ohos_app_cangjie_entry.utils.*
import ohos_app_cangjie_entry.entities.*
import ohos_app_cangjie_entry.utils.GeneralDataSource
import ohos_app_cangjie_entry.components.message.MessageLine
import std.time.*
import std.io.*
import net.http.*
import net.tls.*
import encoding.json.*
import std.unicode.UnicodeExtension

import std.collection.*
import std.fs.*
import std.sync.*
import std.time.*
import ohos.hilog.*


extend Image {
  public func size() {
    this.size(width: 30, height: 30)
  }
}

@Entry
@Component
class EntryView {
    @State
    var output: String = ''
    @State
    var message: String = ''

    @State
    var messages: GeneralDataSource<Message> = GeneralDataSource<Message>([
       Message("你好，我是仓宝", You, DateTime.now().toString('yyyy-MM-dd HH:mm:ss'))
    ])

    let myAvatar: CJResource = @r(app.media.avatar_08)
    let yourAvatar: CJResource = @r(app.media.avatar_09)

    var Chat: ModelChat = ModelChat(url: 'https://api.deepseek.com/chat/completions',
        key: 'sk-00ec69e9df0e49389215c2b37063f67a',
        model: 'deepseek-chat',
        context: true)

    let scroller: Scroller = Scroller() // 滚动控制器
    var taskThread: Option<Future<Unit>> = None // 异步任务控制

    func appendMessage() {
        if ( !output.isEmpty()) {
            messages.append(Message(output,You,DateTime.now().toString('yyyy-MM-dd HH:mm:ss')))
            output = ''
        }
    }

    func sendMessage() {
        // 更新 UI 状态
        if (message.trim().isEmpty()) {
            return
        }
        let time = DateTime.now().toString('yyyy-MM-dd HH:mm:ss')
        messages.append(Message(message, Me, time))
        message = ''

        // 启动后台任务
        taskThread = spawn {
            // 实际请求逻辑
            Chat.chat(messages[-1].content) { slice: String =>
                launch { // 在主线程中将文本更新到显示组件上{
                    output += slice
                    scroller.scrollEdge(Edge.Bottom)
                }
                return true
            }
            launch {
                appendMessage()
            }
        }
    }

    func build() {
        Column() {
            // 标题栏
            Row() {
                Column() {
                    Text("仓宝")
                    Text("MATE 70 Pro").fontSize(10)
                }.width(100.percent)
            }.width(100.percent)
            .padding(left: 10, right: 10, bottom: 10)
            .justifyContent(FlexAlign.Center)
            .backgroundColor(0xffffff)
            .expandSafeArea(
                types: [SafeAreaType.SYSTEM],
                edges: [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM]
            )

            // 消息容器
            Scroll(scroller) {
                Column(20) {
                    LazyForEach(messages, itemGeneratorFunc: { e: Message, _: Int64 =>
                        if (let Me <- e.who) {
                                MessageLine(src: myAvatar, content: e.content, self: true, time: e.time)
                        } else {
                                MessageLine(src: yourAvatar, content: e.content, self: false, time: e.time)
                        }
                    })
                    if(!output.isEmpty()){
                        MessageLine(src: yourAvatar, content: output, self: false, time : DateTime.now().toString('yyyy-MM-dd HH:mm:ss'))
                    }
                }.padding(top: 20, bottom: 20)
            }
            .align(Alignment.TopStart)
            .layoutWeight(1)
            .backgroundColor(Color(238, 237, 242))

            // 输入区域
            Column(10) {
                Row() {
                    TextInput(text: message)
                    .fontColor(0x000000)
                    .backgroundColor(0xffffff)
                    .layoutWeight(1)
                    .borderRadius(6.fp)
                    .margin(right: 10)
                    .onChange { value =>
                        message = value
                    }

                    Button("发送").shape(ShapeType.Normal)
                    .height(40)
                    .width(60)
                    .fontSize(12)
                    .fontColor(0xffffff)
                    .borderRadius(6.fp)
                    .backgroundColor(Color(67, 151, 247))
                    .onClick {
                        sendMessage()
                    }
                }
            }
            .padding(left: 10, right: 10, top: 5)
            .expandSafeArea(
                types: [SafeAreaType.SYSTEM],
                edges: [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM]
            )
        }
        .width(100.percent)
        .height(100.percent)
        .backgroundColor(Color(242, 241, 247))
        .expandSafeArea(
            types: [SafeAreaType.SYSTEM],
            edges: [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM]
        )
    }
}




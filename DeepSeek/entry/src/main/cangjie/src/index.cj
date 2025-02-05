package ohos_app_cangjie_entry

import ohos.base.*
import ohos.component.*
import ohos.state_macro_manage.*
import ohos.state_manage.*
import cj_res_entry.*
import ohos.resource_manager.*
import ohos_app_cangjie_entry.util.*
import ohos_app_cangjie_entry.components.message.MessageLine
import std.time.*
import std.io.*
import std.collection.*
import net.http.*
import net.tls.*
import encoding.json.*
import ohos.hilog.*
import ohos_app_cangjie_entry.components.badge.*
import ohos_app_cangjie_entry.components.chat.*
import std.collection.ArrayList
import ohos_app_cangjie_entry.entity.*
import ohos_app_cangjie_entry.mock.*
import ohos.router.Router
import ohos_app_cangjie_entry.global.*
import ohos.concurrency.launch

@Entry
@Component
class EntryView {
    @State
    var currentChat: Chat = chat1
    @State
    var input: String = ''
    @State
    var streamOutput: String = ''
    @State
    var chatData: GeneralDataSource<Message> = GeneralDataSource<Message>([])
    let context: StringBuilder = StringBuilder()
    var client: Client = ClientBuilder().build()
    let swiperController: SwiperController = SwiperController()

    // 这会在渲染组件前执行
    protected override func aboutToAppear() {
        currentChat = CURRENT_CHAT.get()
        chatData = GeneralDataSource<Message>(currentChat.msgs)
        currentChat.msgs |> map { item =>
            '{\"role\": \"${item.id}\", \"content\": \"${item.content}\"}'
        } |> reduce { left, right =>
            left + ',' + right
        } |> { option: Option<String> =>
            option.getOrThrow()
        } |> context.append
    }

    func build() {
        Swiper(swiperController) {
            // 侧栏
            Column() {
                ChatList()
                userAvatarLine(src: @r(app.media.user), text: '仓颉')
            }.width(80.percent).height(100.percent).backgroundColor(0xffffff)

            // 主页面
            Column() {
                // 抬头部分
                Row() {
                    Image(@r(app.media.history))
                        .fillColor(0x000000)
                        .size(width: 30, height: 30)
                        .onClick { e: ClickEvent => swiperController.showPrevious() }

                    Row() {
                        Text(currentChat.msgs[0].content)
                            .fontSize(17)
                            .fontWeight(Bold)
                            .maxLines(1)
                            .textOverflow(TextOverflow.Ellipsis)
                    }.width(75.percent).justifyContent(FlexAlign.Center)

                    Image(@r(app.media.add)).fillColor(0x000000).size(width: 30, height: 30)
                }.width(100.percent)
                .padding(left: 5, right: 5, bottom: 10, top: 5)
                .justifyContent(FlexAlign.SpaceBetween)
                .backgroundColor(0xffffff)
                .expandSafeArea(
                    types: [SafeAreaType.SYSTEM],
                    edges: [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM]
                )

                // 聊天列表部分
                Scroll() {
                    Column(20) {
                        LazyForEach(chatData, itemGeneratorFunc: { item: Message, index: Int64 =>
                            if (item.id == "user") {
                                MessageLine(content: item.content, self: true)
                            } else {
                                MessageLine(content: item.content, self: false)
                            }
                        })
                        // 流式输出框使用独立组件控制，可避免整体刷新产生的屏闪问题
                        if (!streamOutput.isEmpty()) {
                            MessageLine(content: streamOutput, self: false)
                        }
                    }.padding(top: 0, bottom: 20)
                }
                .align(Alignment.TopStart)
                .layoutWeight(1)
                .backgroundColor(0xffffff)
                .onClick { e: ClickEvent => swiperController.showNext() }

                // 底部输入及按钮区部分
                Column(10) {
                    Row() {
                        TextInput(text: input, placeholder: '傳送訊息給 DeepSeek')
                        .height(50)
                        .fontColor(0x717171)
                        .backgroundColor(0xf5f5f5)
                        .layoutWeight(1)
                        .borderRadius(50)
                        .margin(bottom: 10)
                        .onChange {
                            value => input = value
                        }
                    }

                    Row() {
                        Row() {
                            bottomImage(src: @r(app.media.deep), text: '深度思考 (R1)')
                            Row().width(5)
                            bottomImage(src: @r(app.media.net), text: '網路搜尋')
                        }.width(70.percent)
                        .justifyContent(FlexAlign.Start)

                        Row() {
                            bottomBtn(src: @r(app.media.jia))
                            Row().width(5)
                            Button()
                            .shape(ShapeType.Normal)
                            .height(30)
                            .width(30)
                            .borderRadius(30)
                            .backgroundImage(src: @r(app.media.send))
                            .backgroundImageSize(width: 30, height: 30)
                            .backgroundColor(0xffffff)
                            .onClick {
                                if (input.isEmpty()) {
                                    return
                                }
                                chatData.append(Message('user', input))
                                context.append(',{\"role\": \"user\", \"content\": \"${input}\"}')
                                input = ''
                                spawn {
                                    client.streamChat(context.toString()) { slice: String =>
                                        launch { streamOutput += slice }
                                    }
                                    // 流式传输完成
                                    launch {
                                        chatData.append(Message('system', streamOutput))
                                        context.append(', {\"role\": \"system\", \"content\": \"${streamOutput}\"}')
                                        streamOutput = ''
                                    }
                                }
                            }
                        }.width(30.percent)
                        .justifyContent(FlexAlign.End)
                    }
                }
                .width(100.percent)
                .justifyContent(FlexAlign.SpaceBetween)
                .alignItems(HorizontalAlign.Start)
            }.padding(left: 10, right: 10, top: 5)
        }
        .width(100.percent)
        .height(100.percent)
        .backgroundColor(0xffffff)
        .expandSafeArea(
            types: [SafeAreaType.SYSTEM],
            edges: [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM]
        )
        .onAppear {
            var config = TlsClientConfig()
            config.verifyMode = TrustAll
            client = ClientBuilder().tlsConfig(config).readTimeout(Duration.Max).build()
        }
        .index(1)
        .displayMode(SwiperDisplayMode.AutoLinear)
        .loop(false)
        .indicator(false)
    }
}

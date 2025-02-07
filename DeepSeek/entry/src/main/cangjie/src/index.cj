package ohos_app_cangjie_entry

import ohos.base.*
import ohos.component.*
import ohos.state_macro_manage.*
import ohos.state_manage.*
import cj_res_entry.*
import ohos.resource_manager.*
import ohos_app_cangjie_entry.util.*
import ohos_app_cangjie_entry.components.message.MessageLine
import ohos_app_cangjie_entry.components.badge.*
import ohos_app_cangjie_entry.components.chat.*
import std.collection.ArrayList
import ohos_app_cangjie_entry.entity.*
import ohos_app_cangjie_entry.mock.*
import ohos.router.Router
import ohos_app_cangjie_entry.global.*
import ohos.concurrency.launch
import ohos.hilog.*
import std.time.*
import std.collection.*
import cj_res_entry.app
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
    // 示例使用 SiliconFlow 提供的服务接口
    var robot: LLM = LLM(url: 'https://api.siliconflow.cn/v1/chat/completions',
        // 如果示例自带的密钥失效，请自行注册，https://cloud.siliconflow.cn/account/ak
        key: 'sk-ujrvulmnsdiolckgtjklhqbwbkfudgeglrkxxbzljagbtrnk',
        model: 'deepseek-ai/DeepSeek-V2.5',
        context: true)
    let swiperController: SwiperController = SwiperController()
    let scrollerForScroll: Scroller = Scroller()
    @State
    var newChat: Bool = false
    @State
    var btnState: Int64 = 0

    func btnStateChange(index: Int64): CJResource {
        match (index) {
            case 0 => @r(app.media.send)
            case 1 => @r(app.media.send2)
            case _ => @r(app.media.conti)
        }
    }

    // 这会在渲染组件前执行
    protected override func aboutToAppear() {
        currentChat = CURRENT_CHAT.get()
        if (currentChat.msgs.size != 0){
            chatData = GeneralDataSource<Message>(currentChat.msgs)
            currentChat.msgs |> map { item =>
                (item.id, item.content)
            } |> collectArray |> robot.preset
        } else {
            this.newChat = true
        }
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
                        Text(if (this.newChat) { "新对话" } else { currentChat.msgs[0].content })
                            .fontSize(17)
                            .fontWeight(Bold)
                            .maxLines(1)
                            .textOverflow(TextOverflow.Ellipsis)
                    }.width(75.percent).justifyContent(FlexAlign.Center)

                    Image(@r(app.media.add)).fillColor(0x000000).size(width: 30, height: 30)
                    .onClick { e: ClickEvent =>
                        NEXT_CHAT_INDEX.set(NEXT_CHAT_INDEX.get()+1)
                        CURRENT_CHAT.set(Chat(NEXT_CHAT_INDEX.get(),"", []))
                        CURRENT_INDEX.set(NEXT_CHAT_INDEX.get())
                        Router.push(url: "EntryView")
                    }
                }.width(100.percent)
                .padding(left: 5, right: 5, bottom: 15, top: 5)
                .justifyContent(FlexAlign.SpaceBetween)
                .backgroundColor(0xffffff)
                .expandSafeArea(
                    types: [SafeAreaType.SYSTEM],
                    edges: [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM]
                )

                if (this.newChat) {
                    Column() {
                        Image(@r(app.media.logo)).width(80).height(60).margin(top:20).borderRadius(20)
                        Text("嗨！我是 DeepSeek")
                        .fontSize(20)
                        .fontWeight(Bold)
                        .margin(top:20)

                        Text("我可以幫你搜尋、解答問题、寫作，请把你的任務交給我吧~").margin(top:15).fontColor(0x999999).width(300).textAlign(TextAlign.Center)
                    }.width(100.percent).height(70.percent)
                    .justifyContent(FlexAlign.Center)
                }
                // 聊天列表部分
                Scroll(scrollerForScroll) {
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
                            if (input != '' && btnState != 2) {
                                this.btnState = 1
                            } else if (input == '' && btnState != 2) {
                                this.btnState = 0
                            }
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
                            .backgroundImage(src: btnStateChange(this.btnState))
                            .backgroundImageSize(width: 30, height: 30)
                            .backgroundColor(0xffffff)
                            .onClick {
                                if (input.isEmpty()) {
                                    return
                                }
                                chatData.append(Message('user', input))
                                if (this.newChat) {
                                    let time = DateTime.now().toString('yyyy/MM/dd')
                                    CURRENT_CHAT.set(Chat(NEXT_CHAT_INDEX.get(), time, Message('user', input)))
                                    currentChat = CURRENT_CHAT.get()
                                    CHATDATASOURSE.append(currentChat)
                                    this.newChat = false
                                }
                                let message = input
                                input = ''
                                this.btnState = 2
                                spawn {
                                    robot.chat(message) { slice: String =>
                                        launch {
                                            streamOutput += slice
                                            scrollerForScroll.scrollEdge(Edge.Bottom)
                                        }
                                    }
                                    // 流式传输完成
                                    launch {
                                        chatData.append(Message('system', streamOutput))
                                        streamOutput = ''
                                        CHATDATASOURSE.set(CURRENT_INDEX.get() - 1, Chat(CURRENT_INDEX.get(), currentChat.time, Array<Message>(chatData.backToArray())))
                                        if (input == '') {
                                            this.btnState = 0
                                        } else {
                                            this.btnState = 1
                                        }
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
        .index(1)
        .displayMode(SwiperDisplayMode.AutoLinear)
        .loop(false)
        .indicator(false)
    }
}

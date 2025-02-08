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
import ohos_app_cangjie_entry.chat.*
import ohos_app_cangjie_entry.mock.*
import ohos.router.Router
import ohos_app_cangjie_entry.global.*
import ohos.concurrency.launch
import ohos.hilog.*
import std.time.*
import std.collection.*
import cj_res_entry.app

enum ChatState {
    Empty | Input | Output

    func icon(): CJResource {
        match (this) {
            case Empty => @r(app.media.send)
            case Input => @r(app.media.send2)
            case Output => @r(app.media.conti)
        }
    }
}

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
    var state: ChatState = Empty

    // 这会在渲染组件前执行
    protected override func aboutToAppear() {
        currentChat = CURRENT_CHAT.get()
        if (currentChat.msgs.size != 0){
            chatData = GeneralDataSource<Message>(currentChat.msgs)
            currentChat.msgs |> map { item =>
                (item.role, item.content)
            } |> collectArray |> robot.preset
        } else {
            newChat = true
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
                        Text(if (newChat) { "新对话" } else { currentChat.msgs[0].content })
                            .fontSize(17)
                            .fontWeight(Bold)
                            .maxLines(1)
                            .textOverflow(TextOverflow.Ellipsis)
                    }.width(75.percent).justifyContent(FlexAlign.Center)

                    Image(@r(app.media.add)).fillColor(0x000000).size(width: 30, height: 30)
                    .onClick { e: ClickEvent =>
                        NEXT_CHAT_INDEX.set(NEXT_CHAT_INDEX.get() + 1)
                        CURRENT_CHAT.set(Chat(NEXT_CHAT_INDEX.get(), "", []))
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

                if (newChat) {
                    Column() {
                        Image(@r(app.media.logo))
                            .width(80).height(60).margin(top: 20).borderRadius(20)
                        Text("嗨！我是 DeepSeek")
                            .fontSize(20)
                            .fontWeight(Bold)
                            .margin(top: 20)

                        Text("我可以帮你搜索、答疑、写作，请把你的任务交给我吧~")
                            .margin(top: 15).fontColor(0x999999).width(300).textAlign(TextAlign.Center)
                    }.width(100.percent).height(70.percent).justifyContent(FlexAlign.Center)
                }

                // 聊天列表部分
                Scroll(scrollerForScroll) {
                    Column(20) {
                        LazyForEach(chatData, itemGeneratorFunc: { item: Message, index: Int64 =>
                            if (let AI <- item.role) {
                                MessageLine(content: item.content, self: false)
                            } else {
                                MessageLine(content: item.content, self: true)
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
                        TextInput(text: input, placeholder: '给 DeepSeek 发送消息')
                        .height(50)
                        .fontColor(0x717171)
                        .backgroundColor(0xf5f5f5)
                        .layoutWeight(1)
                        .borderRadius(50)
                        .margin(bottom: 10)
                        .onChange { value =>
                            input = value
                            match (state) {
                                case Output => ()
                                case _ => state = if (input.isEmpty()) { Empty } else { Input }
                            }
                        }
                    }

                    Row() {
                        Row() {
                            bottomImage(src: @r(app.media.deep), text: '深度思考 (R1)')
                            Row().width(5)
                            bottomImage(src: @r(app.media.net), text: '联网搜索')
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
                            .backgroundImage(src: state.icon())
                            .backgroundImageSize(width: 30, height: 30)
                            .backgroundColor(0xffffff)
                            .onClick {
                                match (state) {
                                    case Input => state = Output
                                    case _ => return
                                }
                                chatData.append(Message(I, input))
                                if (newChat) {
                                    let time = DateTime.now().toString('yyyy/MM/dd')
                                    CURRENT_CHAT.set(Chat(NEXT_CHAT_INDEX.get(), time, Message(I, input)))
                                    currentChat = CURRENT_CHAT.get()
                                    CHATDATASOURSE.append(currentChat)
                                    newChat = false
                                }
                                let message = input
                                input = ''
                                spawn {
                                    robot.chat(message) { slice: String =>
                                        launch {
                                            streamOutput += slice
                                            scrollerForScroll.scrollEdge(Edge.Bottom)
                                        }
                                    }
                                    // 流式传输完成
                                    launch {
                                        chatData.append(Message(AI, streamOutput))
                                        streamOutput = ''
                                        CHATDATASOURSE.set(CURRENT_INDEX.get() - 1, Chat(CURRENT_INDEX.get(), currentChat.time, Array<Message>(chatData.backToArray())))
                                        state = if (input.isEmpty()) { Empty } else { Input }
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

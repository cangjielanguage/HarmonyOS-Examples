package ohos_app_cangjie_entry

import ohos.base.*
import ohos.component.*
import ohos.state_macro_manage.*
import ohos.state_manage.*
import ohos.resource_manager.*
import ohos.hilog.*
import ohos.concurrency.launch
import cj_res_entry.*

import ohos_app_cangjie_entry.components.*
import ohos_app_cangjie_entry.chat.*
import ohos_app_cangjie_entry.mock.*
import ohos_app_cangjie_entry.util.*

import std.collection.*
import std.sync.*
import std.time.*

enum ChatState {
    New | History | Modified
}

enum IOState {
    Empty | Input | Output

    func icon(): CJResource {
        match (this) {
            case Empty => @r(app.media.send_disable)
            case Input => @r(app.media.send_enable)
            case Output => @r(app.media.stop)
        }
    }
}

type State = (ChatState, IOState)

@Entry
@Component
class EntryView {
    @State
    var input: String = ''
    @State
    var output: String = ''
    @State
    var caption: String = '新对话'
    @State
    var state: State = (New, Empty)
    @State
    var currentChat: GeneralDataSource<Message> = GeneralDataSource<Message>()
    @State
    var chatHistory: GeneralDataSource<Chat> = GeneralDataSource<Chat>([chat1, chat2, chat3, chat4, chat5, chat6, chat7, chat8, chat9])
    // 示例使用 SiliconFlow 提供的服务接口
    var robot: LLM = LLM(url: 'https://api.siliconflow.cn/v1/chat/completions',
        // 如果示例自带的密钥失效，请自行注册，https://cloud.siliconflow.cn/account/ak
        key: 'sk-ujrvulmnsdiolckgtjklhqbwbkfudgeglrkxxbzljagbtrnk',
        model: 'deepseek-ai/DeepSeek-V2.5',
        context: true)
    var taskThread: Option<Future<Unit>> = None
    let swiperController: SwiperController = SwiperController()
    let scroller: Scroller = Scroller()

    func loadChat(index: Int64) {
        currentChat.set(chatHistory[index].messages)
        chatHistory[index].messages |> map { item =>
            (item.role, item.content)
        } |> collectArray |> robot.preset
    }

    func stopTask() {
        if (let Some(future) <- taskThread) {
            future.cancel()
            future.get()
            taskThread = None
        }
    }

    func resetIOState() {
        let stateIO = if (input.isEmpty()) { Empty } else { Input }
        state = (state[0], stateIO)
    }

    func appendMessage() {
        if (!output.isEmpty()) {
            currentChat.append(Message(AI, output))
            output = ''
        }
    }

    func appendHistory() {
        match (state) {
            case (Modified, _) =>
                let time = DateTime.now().toString('yyyy/MM/dd')
                chatHistory.append(Chat(time, currentChat.get()))
            case _ => ()
        }
    }

    func reset(state_: State) {
        stopTask()
        appendMessage()
        appendHistory()
        currentChat.clear()
        robot.reset()
        input = ''
        state = state_
    }

    func build() {
        Swiper(swiperController) {
            // 侧栏
            Column() {
                ChatList(chatData: chatHistory, onSelect: { index =>
                    reset((History, Empty))
                    loadChat(index)
                    caption = currentChat[0].content
                    swiperController.showNext()
                })
                userAvatarLine(src: @r(app.media.user), text: '仓颉')
            }.width(80.percent).height(100.percent).backgroundColor(0xffffff)

            // 主页面
            Column() {
                // 抬头部分
                Row() {
                    Image(@r(app.media.history))
                        .fillColor(0x000000)
                        .size(width: 30, height: 30)
                        .onClick { _ => swiperController.showPrevious() }

                    Row() {
                        Text(caption)
                            .fontSize(17)
                            .fontWeight(Bold)
                            .maxLines(1)
                            .textOverflow(TextOverflow.Ellipsis)
                    }.width(75.percent).justifyContent(FlexAlign.Center)

                    Image(@r(app.media.add)).fillColor(0x000000).size(width: 30, height: 30)
                    .onClick { _ =>
                        reset((New, Empty))
                        caption = '新对话'
                    }
                }.width(100.percent)
                .padding(left: 5, right: 5, bottom: 15, top: 5)
                .justifyContent(FlexAlign.SpaceBetween)
                .backgroundColor(0xffffff)
                .expandSafeArea(
                    types: [SafeAreaType.SYSTEM],
                    edges: [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM]
                )

                if (let (New, _) <- state) {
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
                Scroll(scroller) {
                    Column(20) {
                        LazyForEach(currentChat, itemGeneratorFunc: { item: Message, _: Int64 =>
                            if (let AI <- item.role) {
                                MessageLine(content: item.content, self: false)
                            } else {
                                MessageLine(content: item.content, self: true)
                            }
                        })
                        // 流式输出框使用独立组件控制，可避免整体刷新产生的屏闪问题
                        if (let (Modified, Output) <- state) {
                            MessageLine(content: output, self: false)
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
                            match (state[1]) {
                                case Output => ()
                                case _ => resetIOState()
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
                            .backgroundImage(src: state[1].icon())
                            .backgroundImageSize(width: 30, height: 30)
                            .backgroundColor(0xffffff)
                            .onClick {
                                match (state) {
                                    case (chatState, Input) =>
                                        if (let New <- chatState) { caption = input }
                                        state = (Modified, Output)
                                    case (_, Output) => // 终止当前请求
                                        stopTask()
                                        appendMessage()
                                        resetIOState()
                                        return
                                    case _ => return
                                }
                                currentChat.append(Message(I, input))
                                taskThread = spawn {
                                    robot.chat(currentChat[-1].content) { slice: String =>
                                        if (Thread.currentThread.hasPendingCancellation) {
                                            return false
                                        }
                                        launch {
                                            output += slice
                                            scroller.scrollEdge(Edge.Bottom)
                                        }
                                        return true
                                    }
                                    if (Thread.currentThread.hasPendingCancellation) {
                                        return
                                    }
                                    // 流式传输完成
                                    launch {
                                        appendMessage()
                                        resetIOState()
                                    }
                                }
                                input = ''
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

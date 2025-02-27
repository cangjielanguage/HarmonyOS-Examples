package ohos_app_cangjie_entry

import ohos.base.*
import ohos.component.*
import ohos.concurrency.launch
import ohos.hilog.*
import ohos.resource_manager.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import cj_res_entry.*
import ohos_app_cangjie_entry.components.*
import ohos_app_cangjie_entry.chat.*
import ohos_app_cangjie_entry.data.*
import ohos_app_cangjie_entry.util.*
import ohos_app_cangjie_entry.pages.*
import ohos.router.Router

import std.collection.*
import std.sync.*
import std.time.*
import std.fs.*
import ohos.hilog.*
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

// 管理对话状态
type State = (ChatState, IOState)

extend Button {
    func style(src: CJResource) {
        this.shape(ShapeType.Normal)
        .height(30)
        .width(30)
        .borderRadius(30)
        .backgroundImage(src: src)
        .backgroundImageSize(width: 30, height: 30)
        .backgroundColor(0xffffff)
    }
}

extend ImageSpan {
    func style() {
        this.width(18)
        .height(18)
        .objectFit(ImageFit.Contain)
        .verticalAlign(ImageSpanAlignment.CENTER)
        .margin(right:5)
    }
}

extend Span {
    func style(font: Color, background: Color) {
        this.fontColor(font)
        .backgroundColor(background)
        .layoutWeight(1)
        .borderRadius(50)
        .fontSize(14)
    }
}

extend Text {
    func style() {
        this.fontColor(0x717171)
        .fontSize(14)
        .margin(top:5)
    }
    func switchStyle(color: Color) {
        this.backgroundColor(color)
        .borderRadius(50)
        .padding(top:7,bottom:7,left:10,right:10)
    }
}

extend Column {
    func style() {
        this.width(110)
        .height(75)
        .backgroundColor(0xf5f5f5)
        .borderRadius(20)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
    }
}

@Entry
@Component
class EntryView {
    let filePath = Path("/data/storage/el2/base/haps/entry/files/dataset.json")
    @State
    var input: String = ''
    @State
    var output: String = ''
    @State
    var reasons: String = ''
    @State
    var caption: String = '新对话'
    @State
    var state: State = (New, Empty)
    @State
    var expand: Bool = false
    @State
    var currentChat: GeneralDataSource<Message> = GeneralDataSource<Message>()
    @State
    var chatHistory: GeneralDataSource<Chat> = GeneralDataSource<Chat>(readHistory(filePath))
    @State
    var attachments: GeneralDataSource<(String, FileType)> = GeneralDataSource<(String, FileType)>()
    // 示例使用 SiliconFlow 提供的服务接口
    var robot: LLM = LLM(url: 'https://api.siliconflow.cn/v1/chat/completions',
        // 如果示例自带的密钥失效，请自行注册，https://cloud.siliconflow.cn/account/ak
        key: 'sk-ujrvulmnsdiolckgtjklhqbwbkfudgeglrkxxbzljagbtrnk',
        model: 'deepseek-ai/DeepSeek-V2.5',
        context: true)
    var taskThread: Option<Future<Unit>> = None
    let swiperController: SwiperController = SwiperController()
    let scroller: Scroller = Scroller()
    @State
    var choiceState: Bool = false
    @State
    var deepThink: Bool = false

    func loadChat(index: Int64) {
        currentChat.set(chatHistory[index].messages.toArray())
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
        if (!output.isEmpty() || !reasons.isEmpty()) {
            currentChat.append(Message(AI, output, reasons))
            if (!output.isEmpty()) {
                output = ''
            }
            if (!reasons.isEmpty()) {
                reasons = ''
            }
        }
    }

    func appendHistory() {
        match (state) {
            case (Modified, _) =>
                let time = DateTime.now().toString('yyyy/MM/dd')
                let newChat = Chat(time, ArrayList(currentChat.get()))
                chatHistory.append(newChat)
                writeHistory(newChat, filePath)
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
            Column {
                ChatList(chatData: chatHistory, onSelect: { index =>
                    reset((History, Empty))
                    loadChat(index)
                    caption = currentChat[0].content
                    swiperController.showNext()
                })
                UserAvatarLine(src: @r(app.media.user), text: '仓颉')
            }.width(72.percent).height(100.percent).backgroundColor(0xffffff)

            // 主页面
            Column {
                // 标题栏
                Row {
                    Image(@r(app.media.history))
                        .fillColor(0x000000)
                        .size(width: 30, height: 30)
                        .onClick { _ => swiperController.showPrevious() }

                    Row {
                        Text(caption)
                            .fontSize(17)
                            .fontWeight(Bold)
                            .maxLines(1)
                            .textOverflow(TextOverflow.Ellipsis)
                    }.width(75.percent).justifyContent(FlexAlign.Center)

                    Image(@r(app.media.new)).fillColor(0x000000).size(width: 30, height: 30)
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

                // 新聊天 Slogan 展示
                if (let (New, _) <- state) {
                    Slogan()
                }

                // 对话消息气泡
                Scroll(scroller) {
                    Column(20) {
                        LazyForEach(currentChat, itemGeneratorFunc: { item: Message, _: Int64 =>
                            if (let AI <- item.role) {
                                MessageLine(content: item.content, reason: item.reason, self: false)
                            } else {
                                MessageLine(content: item.content, reason: item.reason, self: true)
                            }
                        })
                        // 流式输出框使用独立组件控制，可避免整体刷新产生的屏闪问题
                        if (let (Modified, Output) <- state) {
                            MessageLine(content: output, reason: reasons, self: false)
                        }
                    }.padding(top: 0, bottom: 20)
                }
                .align(Alignment.TopStart)
                .layoutWeight(1)
                .backgroundColor(0xffffff)
                .onClick { _ => swiperController.showNext() }

                // 底部控制栏
                Column(10) {
                    FileLine(dataList: attachments, choiceState: choiceState) // 选中的文件/图片浮动在输入栏上面
                    Row {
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

                    Row {
                        Row {
                            Text {
                                ImageSpan(if (deepThink) { @r(app.media.deep_) } else { @r(app.media.deep) }).style()
                                Span('深度思考 (R1)').style(if (deepThink) { Color(0x3f82ee) } else { Color(0x717171) }, if (deepThink) { Color(0xe7f0fe) } else { Color(0xf5f5f5) })
                            }.switchStyle(if (deepThink) { Color(0xe7f0fe) } else { Color(0xf5f5f5) })
                            .onClick { _ =>
                                deepThink = !deepThink
                                robot.changeModel(if (deepThink) { 'deepseek-ai/DeepSeek-R1' } else { 'deepseek-ai/DeepSeek-V2.5' })
                            }

                            Row().width(5)

                            Text {
                                ImageSpan(@r(app.media.net)).style()
                                Span('联网搜索').style(Color(0x717171), Color(0xf5f5f5))
                            }.switchStyle(Color(0xf5f5f5))
                        }.width(70.percent)
                        .justifyContent(FlexAlign.Start)

                        Row {
                            Button()
                                .style(if (expand) { @r(app.media.close) } else { @r(app.media.add) })
                                .onClick { expand = !expand }
                            Row().width(5)
                            // 发送&终止按钮
                            Button().style(state[1].icon())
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
                                currentChat.append(Message(I, input, ''))
                                if (attachments.totalCount() != 0) {
                                    attachments.clear()
                                    choiceState = false
                                }
                                input = ''
                                taskThread = spawn {
                                    robot.chat(currentChat[-1].content) { reason: String, slice: String =>
                                        if (Thread.currentThread.hasPendingCancellation) {
                                            return false
                                        }
                                        launch {
                                            reasons += reason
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
                            }
                        }.width(30.percent)
                        .justifyContent(FlexAlign.End)
                    }
                    // 图片&文件选择栏
                    if (expand) {
                        Row {
                            Selector(@r(app.media.cam), "拍照识文字")
                            Selector(@r(app.media.pic), "图片识文字", onClick: { =>
                                for (uri in getImages()) {
                                    attachments.append((uri, FileType.Image))
//                                    choiceState = true // 选择器能够正常返回后需加回
                                }
                            })
                            Selector(@r(app.media.attachment), "文件", onClick: getFiles)
                        }
                        .width(100.percent)
                        .padding(left: 5, right: 5, top: 12)
                        .justifyContent(FlexAlign.SpaceBetween)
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

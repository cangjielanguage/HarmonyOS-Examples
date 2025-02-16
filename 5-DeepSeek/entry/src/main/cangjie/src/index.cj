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
import ohos_app_cangjie_entry.pages.*
import ohos.file_picker.*
import ohos.router.Router

import std.collection.*
import std.sync.*
import std.time.*
import std.fs.*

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

enum AddState {
    Appear | Hide

    func icon(): CJResource {
        match (this) {
            case Appear => @r(app.media.cha)
            case Hide => @r(app.media.jia)
        }
    }
}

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

extend Row {
    func style() {
        this.backgroundColor(0xffffff)
        .padding(top:10,bottom:10,left:15)
        .borderStyle(BorderStyle.Solid)
        .borderWidth(EdgeWidths(top:1.vp,bottom:1.vp))
        .borderColor(0xf2f2f2)
    }
}

extend Text {
    func style() {
        this.fontColor(0x717171)
        .fontSize(14)
        .margin(top:5)
    }
}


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
    @State
    var unfold: AddState = Hide
    @State
    var choiceList: GeneralDataSource<(String, FileType)> = GeneralDataSource<(String, FileType)>()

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

    func dealWithFileName (name: String) {
        return Path(name).fileName.getOrDefault{''}
    }

    func openPicture() {
        let actualContext: AbilityContext = getContext()
        let picker = PhotoViewPicker(actualContext)
        let option = PhotoSelectOptions(MIMEType: PhotoViewMIMETypes.IMAGE_TYPE, maxSelectNumber: 20)
        let photoResultCallback = {
            errorCode: Option<AsyncError>, data: Option<PhotoSelectResult> => match (errorCode) {
                case Some(e) =>
                    AppLog.info("photo select error: errcode is ${e.code}")
                case _ =>
                    match (data) {
                        case Some(value) =>
                            Hilog.info(0, "hilog_picture", "******Info: ${value.photoUris}******")
                            for (img in value.photoUris) {
                                choiceList.append((dealWithFileName(img), IMG))
                            }
                            AppLog.info("photoUris is ${value.photoUris}")
                            AppLog.info("isOriginalPhoto is ${value.isOriginalPhoto}")
                        case _ => AppLog.info("photo select error: data is null")
                    }
            }
        }
        picker.select(photoResultCallback, option: option)
    }

    func openDocument() {
        let actualContext: AbilityContext = getContext()
        let picker = DocumentViewPicker(actualContext)
        let option = DocumentSelectOptions(selectMode: DocumentSelectMode.FILE, maxSelectNumber:10)
        let documentSelectCallback = {
            errorCode: Option<AsyncError>, data: Option<Array<String>> => match (errorCode) {
                case Some(e) =>
                    Hilog.info(0, "hilog_fold","document select error: errcode is ${e.code}")
                case _ =>
                    match (data) {
                        case Some(value) =>
                            AppLog.info("documentUris is ${value}")
                        case _ => AppLog.info("document select error: data is null")
                    }
            }
        }
        picker.select(documentSelectCallback, option: option)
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
            }.width(72.percent).height(100.percent).backgroundColor(0xffffff)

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
                    }.width(100.percent).height(60.percent).justifyContent(FlexAlign.Center)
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
                    FileLine(dataList: choiceList)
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
                            Button().style(unfold.icon())
                            .onClick {
                                match (unfold) {
                                    case Hide => unfold = Appear
                                    case Appear => unfold = Hide
                                }
                            }
                            Row().width(5)

                            Button().style(state[1].icon())
                            .onClick {
                                if (choiceList.totalCount() != 0) {
                                    choiceList.clear()
                                }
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
                    if (let Appear <- unfold) {
                        Row() {
                            Column(){
                                Column() {
                                   Image(@r(app.media.cam)).width(25).height(25)
                                }.style()

                                Text("拍照識文字").style()
                            }
                            Column(){
                                Column() {
                                   Image(@r(app.media.pic)).width(25).height(25)
                                }.style()
                                .onClick { e =>
                                    openPicture()
                                }

                                Text("圖片識文字").style()
                            }
                            Column(){
                                Column() {
                                   Image(@r(app.media.fold)).width(25).height(25)
                                }.style()
                                .onClick { e =>
                                    openDocument()
                                }

                                Text("檔案").style()
                            }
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

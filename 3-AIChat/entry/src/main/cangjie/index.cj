package ohos_app_cangjie_entry

import kit.ArkUI.*
import ohos.resource.*
import ohos.arkui.state_macro_manage.*

import ohos_app_cangjie_entry.model.*
import ohos_app_cangjie_entry.utils.*
import ohos_app_cangjie_entry.components.ChatBlock
import std.time.*

extend Image {
    public func size() {
        this.size(width: 30, height: 30)
    }
}

@Entry
@Component
class EntryView {
    let now = { => DateTime.now().format('yyyy-MM-dd HH:mm:ss') }
    @State var input: String = ''
    @State var talking: Message = Message('', You, now())

    let messages = GeneralDataSource<Message>([
        Message("你好，我是仓宝", You, now()),
        Message("很高兴认识你", Me, now())
    ])

    let llm = LLM(url: 'https://api.siliconflow.cn/v1/chat/completions',
        key: 'sk-kgljobvzamlpfehvdibcyhyvrjnhdlowlwbzhghamujutlfm',
        model: 'deepseek-ai/DeepSeek-V2.5',
        memory: true)
    let scroller: Scroller = Scroller()

    func build() {
        Column() {
            Row() {
                Column() {
                    Text("仓宝")
                    Text("Mate 70 Pro").fontSize(10)
                }
            }.width(100.percent)
            .padding(left: 10, right: 10, bottom: 10)
            .justifyContent(FlexAlign.Center)
            .backgroundColor(0xffffff)
            .expandSafeArea(
                types: [SafeAreaType.System],
                edges: [SafeAreaEdge.Top, SafeAreaEdge.Bottom]
            )

            Scroll(scroller) {
                Column(space: 20) {
                    LazyForEach(messages, itemGeneratorFunc: { value: Message, _: Int64 =>
                         ChatBlock(message: value)
                    })
                    if (!talking.content.isEmpty()) {
                        ChatBlock(message: talking)
                    }
                }.padding(top: 20, bottom: 20)
            }.align(Alignment.TopStart)
            .layoutWeight(1)
            .backgroundColor(Color(238, 237, 242))

            Column(space: 10) {
                Row() {
                    TextInput(text: input)
                    .fontColor(0x000000)
                    .backgroundColor(0xffffff)
                    .layoutWeight(1)
                    .borderRadius(6.fp)
                    .margin(right: 10)
                    .onChange ({
                        value: String =>
                        input = value
                    })

                    Button("发送",ButtonOptions(shape: ButtonType.Normal))
                    .height(40)
                    .width(60)
                    .fontSize(12)
                    .fontColor(0xffffff)
                    .borderRadius(6.fp)
                    .backgroundColor(Color(67, 151, 247))
                    .onClick ({ evt =>
                        if (input.isEmpty()) {
                            return
                        }
                        messages.append(Message(input, Me, now()))
                        let text = input
                        spawn {
                            llm.chats(text) { slice: String =>
                                launch {
                                    talking = Message(talking.content + slice, You, talking.time)
                                    scroller.scrollEdge(Edge.Bottom)
                                }
                            }
                            launch {
                                messages.append(Message(talking.content, You, now()))
                                talking = Message('', You, now())
                            }
                        }
                        input = ''
                    })
                }

                Row() {
                    Image(@r(app.media.microphones)).size()
                    Image(@r(app.media.image)).size()
                    Image(@r(app.media.camera)).size()
                    Image(@r(app.media.red_gift)).size()
                    Image(@r(app.media.emotion_happy_line)).size()
                    Image(@r(app.media.chatview_add_icon))
                    .size(width: 26, height: 26)
                }.width(100.percent)
                .alignItems(VerticalAlign.Center)
                .justifyContent(FlexAlign.SpaceBetween)
            }.padding(left: 10, right: 10, top: 5)
            .expandSafeArea(
                types: [SafeAreaType.System],
                edges: [SafeAreaEdge.Top, SafeAreaEdge.Bottom]
            )
        }.width(100.percent)
        .height(100.percent)
        .backgroundColor(Color(242, 241, 247))
        .expandSafeArea(
            types: [SafeAreaType.System],
            edges: [SafeAreaEdge.Top, SafeAreaEdge.Bottom]
        )
    }
}

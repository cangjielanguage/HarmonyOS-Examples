package ohos_app_cangjie_entry

import ohos.base.*
import ohos.component.*
import ohos.state_macro_manage.*
import ohos.state_manage.*
import cj_res_entry.*
import ohos.resource_manager.*
import ohos_app_cangjie_entry.entities.*
import ohos_app_cangjie_entry.utils.GeneralDataSource
import ohos_app_cangjie_entry.components.message.MessageLine
import std.time.*
import std.io.*
import net.http.*
import net.tls.*
import encoding.json.*

extend Image {
  public func size() {
    this.size(width: 30, height: 30)
  }
}

@Entry
@Component
class EntryView {
  @State var message: String = ''
  let messages: GeneralDataSource<Message> = GeneralDataSource<Message>([
     Message("你好，我是仓宝", You, DateTime.now().toString('yyyy-MM-dd HH:mm:ss'))
  ])
  var client: Client = ClientBuilder().build()
  let myAvatar: CJResource = @r(app.media.avatar_08)
  let yourAvatar: CJResource = @r(app.media.avatar_09)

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
        types: [SafeAreaType.SYSTEM],
        edges: [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM]
      )

      Scroll() {
        Column(20) {
          LazyForEach(messages, itemGeneratorFunc: { e: Message, index: Int64 =>
            if (let Me <- e.who) {
              MessageLine(src: myAvatar, content: e.content, self: true, time: e.time)
            } else {
              MessageLine(src: yourAvatar, content: e.content, self: false, time: e.time)
            }
          })
        }.padding(top: 20, bottom: 20)
      }.align(Alignment.TopStart)
      .layoutWeight(1)
      .backgroundColor(Color(238, 237, 242))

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
            if (message.isEmpty()) {
              return
            }
            let time = DateTime.now().toString('yyyy-MM-dd HH:mm:ss')
            messages.append(Message(message, Me, time))
            let question = message
            spawn {
              let text = client.chat(question)
              let time = DateTime.now().toString('yyyy-MM-dd HH:mm:ss')
              let answer = Message(text, You, time)
              spawn(Main) {
                messages.append(answer)
              }
            }
            message = ''
          }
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
        types: [SafeAreaType.SYSTEM],
        edges: [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM]
      )
    }.width(100.percent)
    .height(100.percent)
    .backgroundColor(Color(242, 241, 247))
    .expandSafeArea(
      types: [SafeAreaType.SYSTEM],
      edges: [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM]
    )
    .onAppear {
      var config = TlsClientConfig()
      config.verifyMode = TrustAll
      client = ClientBuilder().tlsConfig(config).readTimeout(Duration.Max).build()
    }
  }
}

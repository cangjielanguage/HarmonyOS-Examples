/**
 * Created on 2024年12月10日
 */
package ohos_app_cangjie_entry
import ohos.state_macro_manage.Entry
import ohos.state_macro_manage.Component
import ohos.state_macro_manage.State
import ohos.state_macro_manage.r
import ohos.state_macro_manage.Builder
import ohos.hilog.Hilog
import ohos.router.Router
import ohos_app_cangjie_entry.view.DialogView
import std.time.DateTime
import std.time.DateTimeFormat



@Entry
@Component
class MainView {
    @State
    var dialogs: ObservedArrayList<Dialog> = ObservedArrayList<Dialog>([
        Dialog(0, "test1", "2024-12-12 22:00:00", 2, true),
        Dialog(2, "test3", "2024-12-12 22:00:00", 5, false)
    ]);
    @State
    var selected_index: Int64 = 0;
    func get_now_time(): String {
        return DateTime.now().toString(DateTimeFormat.of("Y-m-d H:M:s"));
    }
    func build() {
        Column {
            // text
            Text("AI Chat").fontSize(24).width(76.percent).textAlign(TextAlign.Center).align(Alignment.Center)
            // history dialog
            Column {
                List() {
                    ForEach(
                        this.dialogs,
                        {
                            dialog: Dialog, index: Int64 =>
                            ListItem() {
                                DialogView(
                                    topic_id: dialog.id,
                                    topic: dialog.topic,
                                    datetime: dialog.datetime,
                                    message_count: dialog.message_count,
                                    is_selected: dialog.is_activate
                                )
                            }.margin(top: 12)
                        }
                    )
                }
            }.height(88.percent)
            Row {
                // setting button
                Row {
                    Button {
                      Image(@r(app.media.ic_public_settings))
                        .width(32)
                        .height(32)
                        .margin(left: 4, right: 4, top: 6, bottom: 6)
                        .align(Alignment.Center)
                    }
                        .backgroundColor(Color(255, 255, 255))
                        .borderColor(Color(242, 241, 247))
                        .shape(ShapeType.CircleType)
                        .onClick({=> Router.push(url: "Settings")})
                }.width(10.percent).margin(left: 5.percent)
                // clear chat button
                Row {
                    Button {
                      Image(@r(app.media.ic_public_clean))
                        .width(32)
                        .height(32)
                        .margin(left: 4, right: 4, top: 6, bottom: 6)
                        .align(Alignment.Center)
                    }
                        .backgroundColor(Color(255, 255, 255))
                        .borderColor(Color(242, 241, 247))
                        .shape(ShapeType.CircleType)
                        .height(100.percent)
                        // .onClick({=> Router.push(url: "Settings")})
                }.width(10.percent).margin(left: 5.percent)
                // empty
                Row {

                }.width(40.percent)
                // new chat button
                Row {
                    Button(@r(app.string.new_chat))
                        .backgroundColor(Color(255, 255, 255))
                        .borderColor(Color(242, 241, 247))
                        .fontColor(Color(0, 0, 0))
                        .onClick({ =>
                            let max_id: Int64 = this.dialogs[this.dialogs.size - 1].id;
                            let dialogs_size = this.dialogs.size;
                            this.dialogs.append(
                                Dialog(
                                    max_id + 1,
                                    "New Chat",
                                    this.get_now_time(),
                                    0,
                                    true
                                )
                            )
                            this.selected_index = dialogs_size;
                        })
                }.width(25.percent).margin(right: 5.percent)
            }.margin(bottom: 10)
            .height(12.percent)
        }.backgroundColor(Color(231, 248, 255))
        .width(100.percent)
        .height(100.percent)
        .expandSafeArea(
            types: [SafeAreaType.SYSTEM, SafeAreaType.KEYBOARD],
            edges: [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM]
        )
    }
}
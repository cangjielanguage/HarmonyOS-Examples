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
import ohos.concurrency.launch
import ohos.component.BorderStyle

@Entry
@Component
class MainView {
    @State
    var dialogs: ObservedArrayList<Dialog> = ObservedArrayList<Dialog>([
        Dialog(id: 0, topic: "test1", datetime: "2024-12-12 22:00:00", message_count: 2, is_selected: true),
        Dialog(id: 1, topic: "test2", datetime: "2024-12-12 22:00:00", message_count: 2, is_selected: false),
        Dialog(id: 2, topic: "test3", datetime: "2024-12-12 22:00:00", message_count: 2, is_selected: false)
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
                                Column {
                                    Text(dialog.topic)
                                        .margin(left: 5)
                                        .fontSize(22)
                                        .width(100.percent)
                                        .padding(top: 10)

                                    Row {
                                        Text("${dialog.message_count}条数据")
                                            .fontSize(14)
                                            .fontColor(Color(200, 200, 200))
                                            .width(50.percent)
                                        Text(dialog.datetime)
                                            .fontSize(14)
                                            .fontColor(Color(200, 200, 200))
                                            .width(50.percent)
                                    }.margin(left: 5).padding(top: 5)
                                }.height(80)
                                .width(90.percent)
                                .backgroundColor(Color(255, 255, 255))
                                .border(width: 1.percent, color: if (dialog.is_selected) {Color(64, 133, 137)} else {Color(255, 255, 255)}, radius: 2.percent, style: BorderStyle.Solid)
                                .padding(left: 5.percent, right: 5.percent)
                                .margin(left: 5.percent, right: 5.percent)
                            }.margin(top: 12)
                            .onClick({
                                e: ClickEvent =>
                                    launch {
                                        // 取消旧数据选中
                                        this.dialogs[this.selected_index].is_selected = false;
                                        // 选中新表格
                                        this.selected_index = index;
                                        this.dialogs[index].is_selected = true;
                                    }
                                    Router.push(url: "ChatView")
                            })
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
                        .margin(left: 4, right: 4, top: 4, bottom: 4)
                        .align(Alignment.Center)
                    }
                        .backgroundColor(Color(255, 255, 255))
                        .borderColor(Color(242, 241, 247))
                        .shape(ShapeType.CircleType)
                        .onClick({=> Router.push(url: "Settings")})
                }.width(10.percent).margin(left: 5.percent)
                // delete dialog button
                Row {
                    Button {
                      Image(@r(app.media.ic_contacts_delete))
                        .width(32)
                        .height(32)
                        .margin(left: 4, right: 4, top: 4, bottom: 4)
                        .align(Alignment.Center)
                    }
                        .backgroundColor(Color(255, 255, 255))
                        .borderColor(Color(242, 241, 247))
                        .shape(ShapeType.CircleType)
                        .height(100.percent)
                        .onClick({
                            =>
                            Hilog.info(0, "=== Delete Button===", "selected_index = ${this.selected_index}")
                            launch {
                                let old_index = this.selected_index;
                                // 判断是否有数据
                                if (this.dialogs.size > 0) {
                                    if (this.dialogs.size > 1)  {
                                        // 判断选中是不是最后一个数据
                                        if (this.dialogs.size - 1 == this.selected_index) {
                                            // 如果是最后一条数据，直接删数据就行，选中行往上走一行
                                            let temp: Dialog = this.dialogs.remove(old_index);
                                            this.selected_index -= 1;
                                            this.dialogs[this.selected_index].is_selected = true;
                                        } else {
                                            // Todo: 删除选中,删除后，貌似UI会将最后面的清掉
                                            // 临时解决办法：将数值依次从下一个传递到当前数值，然后删除掉最后一个，就可以实现这个功能
                                            // 将将要被删除的数据行的后续行均往前移一格
                                            for (i in this.selected_index..(this.dialogs.size - 1)) {
                                                this.dialogs[i].id = this.dialogs[i + 1].id;
                                                this.dialogs[i].topic = this.dialogs[i + 1].topic;
                                                this.dialogs[i].datetime = this.dialogs[i + 1].datetime;
                                                this.dialogs[i].message_count = this.dialogs[i + 1].message_count;
                                            }
                                            // 删除最后一条多余数据
                                            this.dialogs.remove(this.dialogs.size - 1);
                                            // 下面这个方法不行，对于复合数据类型，数据和UI会错位
                                            // this.dialogs.remove(this.selected_index);
                                        }
                                    } else {
                                        // 只有一条数据，直接删就行
                                        let temp: Dialog = this.dialogs.remove(old_index);
                                    }
                                }
                            }
                        })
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
                            launch {
                                // 取消旧数据选中
                                this.dialogs[this.selected_index].is_selected = false;
                                // 添加新数据并选中
                                this.dialogs.append(
                                    Dialog(
                                        id: max_id + 1,
                                        topic: "New Chat",
                                        datetime: this.get_now_time(),
                                        message_count: 0,
                                        is_selected: true,
                                    )
                                )
                                this.selected_index = dialogs_size;
                            }
                            Router.push(url: "ChatView")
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
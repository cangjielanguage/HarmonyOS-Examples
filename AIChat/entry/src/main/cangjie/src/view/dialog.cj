/**
 * Created on 2024年12月10日
 */
package ohos_app_cangjie_entry.view
import ohos.component.CustomView
import ohos.state_macro_manage.Component
import ohos.state_manage.LocalStorage
import ohos.state_macro_manage.Prop
import ohos.state_manage.ObservedProperty
import ohos.state_manage.SubscriberManager
import ohos.state_manage.ViewStackProcessor
import ohos.component.Column
import ohos.component.Row
import ohos.component.Text
import ohos.component.FontWeight
import ohos.component.BorderStyle
import ohos.base.Color
import ohos.base.CJResource
import ohos.base.LengthProp
import ohos.base.Length

@Component
public class DialogView {
    @Prop var topic_id: Int64
    @Prop var topic: String
    @Prop var datetime: String
    @Prop var message_count: Int64
    @Prop var is_selected: Bool

    func build() {
        Column {
            Text(this.topic)
                .margin(left: 5)
                .fontSize(22)
                .width(100.percent)
                .padding(top: 10)

            Row {
                Text("${this.message_count}条数据")
                    .fontSize(14)
                    .fontColor(Color(200, 200, 200))
                    .width(50.percent)
                Text(datetime)
                    .fontSize(14)
                    .fontColor(Color(200, 200, 200))
                    .width(50.percent)
            }.margin(left: 5).padding(top: 5)
        }.height(80)
        .width(90.percent)
        .backgroundColor(Color(255, 255, 255))
        // .border(width: 1.percent, color: Color(64,133,137), radius: 2.percent, style: BorderStyle.Solid)
        .border(width: 1.percent, color: if (this.is_selected) {Color(64, 133, 137)} else {Color(255, 255, 255)}, radius: 2.percent, style: BorderStyle.Solid)
        .padding(left: 5.percent, right: 5.percent)
        .margin(left: 5.percent, right: 5.percent)
    }
}

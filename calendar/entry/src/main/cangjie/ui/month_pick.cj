/**
 * Created on 2025/7/31
 */
package ohos_app_cangjie_entry.ui

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import std.time.DateTime
import cj_res_entry.app

@Component
public class MonthPickerRow {
    @Prop
    var monthLabel: String
    @Prop
    var selectedDate: DateTime

    @Link
    var showPicker: Bool
    @Link
    var pickerDate: DateTime

    public func build() {
        Row {
            Text(this.monthLabel).fontSize(18).fontWeight(W500).layoutWeight(1)
            Image(@r(app.media.arrow_bottom)).size(width: 18, height: 18)
        }
            .height(32)
            .width(50.percent)
            .margin(16)
            .onClick(
                {
                    _ =>
                    this.pickerDate = this.selectedDate
                    this.showPicker = if (this.showPicker) {
                        false
                    } else {
                        true
                    }
                }
            )
    }
}

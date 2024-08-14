/**
 * Created on 2024/8/11
 */
package ohos_app_cangjie_entry.components.home


internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos.resource_manager.*
import ohos_app_cangjie_entry.constants.*
import cj_res_entry.app

@Component
public class HomeHeader {
    func build() {
        Row(BaseConstants.ROW_SPACE_4) {
            HomePosition()

            HomeSearch()

            Image(@r(app.media.ic_scan))
                .width(@r(app.float.icon_width_two))
                .height(@r(app.float.icon_height_two))
        }
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Start)
        .height(HomeConstants.HOME_HEADER_HEIGNT)
        .width(100.percent)
        .padding(top: BaseConstants.BASE_PADDING, right: BaseConstants.BASE_PADDING,
            bottom: 0, left: BaseConstants.BASE_PADDING)
//        .backgroundColor(@r(app.color.background_primary))
    }
}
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
import ohos_app_cangjie_entry.models.{HomeMenuModel}

@Component
public class HomeMenu {
    func build() {
        Row() {
            List() {
                ForEach(HomeConstants.HOME_MENU_LIST, itemGeneratorFunc: {homeMenuModel: HomeMenuModel, index: Int64 =>
                    ListItem() {
                        Column() {
                            Image(homeMenuModel.getIcon())
                                .width(100.percent)
                                .aspectRatio(1)
                                .objectFit(ImageFit.ScaleDown)

                            Text(homeMenuModel.getTitle())
                                .fontSize(@r(app.float.font_size_small))
                        }
                        .width(20.percent)
                        .height(HomeConstants.HOME_MENU_HEIGHT / 2)
                        .padding(top: HomeConstants.HOME_MENU_PADDING, right: HomeConstants.HOME_MENU_PADDING,
                                bottom: HomeConstants.HOME_MENU_PADDING, left: HomeConstants.HOME_MENU_PADDING)
                    }
                })
            }
            .listDirection(Axis.Horizontal) // 排列方向
            .scrollBar(BarState.Off)
            .width(100.percent)
            .height(100.percent)
            .lanes(2)
        }
        .width(100.percent)
        .height(HomeConstants.HOME_MENU_HEIGHT)
        .padding(top: BaseConstants.BASE_PADDING, right: BaseConstants.BASE_PADDING, bottom: 0, left: BaseConstants.BASE_PADDING)
//        .backgroundColor(@r(app.color.background_primary))
    }
}
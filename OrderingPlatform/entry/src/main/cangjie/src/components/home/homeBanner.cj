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
public class HomeBanner {
    func build() {
        Row() {
            Swiper() {
                ForEach(HomeConstants.HOME_BANNER_LIST, itemGeneratorFunc: {item: CJResource, _: Int64 =>
                    Image(item)
                        .height(100.percent)
                        .width(100.percent)
                })
            }
            .cachedCount(2)
            .autoPlay(true)
            .interval(4000)
            .loop(true)
            .duration(1000)
            .itemSpace(0)
            .curve(Curve.Linear)
            .vertical(false)
            .indicator(true)
            .layoutWeight(1)
        }
        .width(100.percent)
        .height(HomeConstants.HOME_BANNER_HEIGHT)
        .padding(top: BaseConstants.BASE_PADDING, right: HomeConstants.HOME_BANNER_PADDING,
            bottom: 0, left: HomeConstants.HOME_BANNER_PADDING)
//        .backgroundColor(@r(app.color.background_primary))
    }
}
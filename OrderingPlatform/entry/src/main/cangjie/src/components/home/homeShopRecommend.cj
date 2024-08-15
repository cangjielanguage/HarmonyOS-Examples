/**
 * Created on 2024/8/11
 */
package ohos_app_cangjie_entry.components.home

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos.resource_manager.*
import cj_res_entry.app
import ohos_app_cangjie_entry.constants.*
import ohos_app_cangjie_entry.models.{ShopInfoModel}
import std.collection.ArrayList

@Component
public class HomeShopRecommend {

    @Builder
    func shopInfo(shopInfoModel: ShopInfoModel) {
        Column(BaseConstants.COLUMN_SPACE_4) {
            Stack(Alignment.Bottom) {
                Image(shopInfoModel.getIcon())
                .width(100.percent)
                .aspectRatio(1)

                Text(shopInfoModel.getScore() + " 分")
                    .fontSize(@r(app.float.font_size_small))
                    .fontColor(@r(app.color.font_color_highlight))
            }

            Text(shopInfoModel.getTitle())
                .fontSize(@r(app.float.font_size_normal))
        }
        .width(100.percent)
        .height(100.percent)
    }

    @Builder
    func shopSwiper(shopInfos: ArrayList<ShopInfoModel>, showNumber: Int32) {
        Swiper() {
            ForEach(shopInfos, itemGeneratorFunc: {item: ShopInfoModel, _: Int64 =>
                shopInfo(item)
            })
        }
        .displayCount(showNumber)
        .cachedCount(2)
        .autoPlay(true)
        .interval(4000)
        .loop(true)
        .duration(1000)
        .itemSpace(Length(BaseConstants.SWIPER_SPACE_8))
        .curve(Curve.Linear)
        .vertical(false)
        .indicator(false)
        .width(100.percent)
        .layoutWeight(1)
    }

    @Builder
    func shopRecommend(title: String, shopInfos: ArrayList<ShopInfoModel>, showNumber: Int32) {
        Column() {
            Text(title)
                .width(100.percent)
                .textAlign(TextAlign.Start)
                .fontSize(@r(app.float.font_size_large))
                .fontWeight(BaseConstants.FONT_WEIGHT_WIDE)
            shopSwiper(shopInfos, showNumber)
        }
        .width(100.percent)
        .height(100.percent)
    }

    func build() {
        Column(BaseConstants.COLUMN_SPACE_8) {
            Row() {
                shopRecommend("附近商家", HomeConstants.NEARBY_SHOP_LIST, 4)
            }
            .height(HomeConstants.HOME_SHOP_RECOMMEND_HEIGHT)
            .width(100.percent)
            .padding(top: BaseConstants.BASE_PADDING, right: BaseConstants.BASE_PADDING,
                bottom: BaseConstants.BASE_PADDING, left: BaseConstants.BASE_PADDING)
            .backgroundColor(@r(app.color.background_primary))

            Row(BaseConstants.ROW_SPACE_8) {
                Row() {
                    shopRecommend("优惠专区", HomeConstants.DISCOUNT_SHOP_LIST, 2)
                }
                .height(100.percent)
                .layoutWeight(1)
                .backgroundColor(@r(app.color.background_primary))
                .padding(top: BaseConstants.BASE_PADDING, right: BaseConstants.BASE_PADDING,
                    bottom: BaseConstants.BASE_PADDING, left: BaseConstants.BASE_PADDING)

                Row() {
                     shopRecommend("秒杀专区", HomeConstants.SECKILL_SHOP_LIST, 2)
                }
                .height(100.percent)
                .layoutWeight(1)
                .backgroundColor(@r(app.color.background_primary))
                .padding(top: BaseConstants.BASE_PADDING, right: BaseConstants.BASE_PADDING,
                    bottom: BaseConstants.BASE_PADDING, left: BaseConstants.BASE_PADDING)
            }
            .height(HomeConstants.HOME_SHOP_RECOMMEND_HEIGHT)
            .width(100.percent)

            Row() {
                shopRecommend("新品商家", HomeConstants.NEW_SHOP_LIST, 4)
            }
            .height(HomeConstants.HOME_SHOP_RECOMMEND_HEIGHT)
            .width(100.percent)
            .backgroundColor(@r(app.color.background_primary))
            .padding(top: BaseConstants.BASE_PADDING, right: BaseConstants.BASE_PADDING,
                bottom: BaseConstants.BASE_PADDING, left: BaseConstants.BASE_PADDING)
        }
        .padding(top: BaseConstants.BASE_PADDING, right: BaseConstants.BASE_PADDING, bottom: 0, left: BaseConstants.BASE_PADDING)
        .width(100.percent)
    }
}
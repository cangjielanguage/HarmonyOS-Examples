/**
 * Created on 2024/8/27
 */
package ohos_app_cangjie_entry.component.commonComponent

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.common.Constants
import cj_res_entry.app

//底部导航栏
@Component
public class BottomTab {
    @Link var currentIndex: Int64

    let bottomTabList: Array<CJResource> = [@r(app.string.home), @r(app.string.friend),@r(app.media.ic_plus_square),@r(app.string.message), @r(app.string.my)]

    func build() {
        List() {
            ForEach(
                bottomTabList,
                itemGeneratorFunc: {
                    item: CJResource, index: Int64 => ListItem() {
                        Row() {
                            Text(item).fontSize(16.vp).fontColor(Color.WHITE)
                            if (index == 2) {
                                Image(item).width(28.vp).aspectRatio(1).fillColor(Color.WHITE)
                            }
                        }.padding(top: 15.vp).width(20.percent).height(Constants.FULL_SIZE)
                        .justifyContent(FlexAlign.Center)
                        .onClick({evt=> this.currentIndex = index})
                    }
                }
            )
        }.id("bottomTabList")
        .listDirection(Axis.Horizontal)
        .height(Constants.FULL_SIZE)
        .width(Constants.FULL_SIZE)
    }
}

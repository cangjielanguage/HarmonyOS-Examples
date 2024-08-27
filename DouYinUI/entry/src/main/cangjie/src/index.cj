package ohos_app_cangjie_entry

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
import ohos.image.PixelMap
import ohos.state_macro_manage.*
import ohos.concurrency.*
import std.collection.*
import ohos_app_cangjie_entry.model.{TopTabListData}
import ohos_app_cangjie_entry.common.Constants
import ohos_app_cangjie_entry.component.follow.Follow
import ohos_app_cangjie_entry.component.recommended.Recommended
import ohos_app_cangjie_entry.component.videohall.VideoHall
import ohos.hilog.*
import ohos_app_cangjie_entry.util.HttpUtil

@Entry
@Component
class MyView {
    //记录用户点击
    @State
    var currentIndex: Int64 = 1

    //顶部tabList
    let topTabList: ArrayList<String> = ArrayList<String>(["关注", "推荐", "放映厅"])

    //修改字体颜色
    private func changeFontColor(idx: Int64): CJResource {
        match (this.currentIndex == idx) {
            case true => @r(app.color.start_window_background)
            case _ => @r(app.color.font_color)
        }
    }
    //修改Divider的宽度
    private func changeDividerWidth(idx: Int64): Length {
        match (this.currentIndex == idx) {
            case true => 30.vp
            case _ => 0.vp
        }
    }

    //修改Divider的颜色
    private func changeDividerColor(idx: Int64): Color {
        match (this.currentIndex == idx) {
            case true => Color.WHITE
            case _ => Color.GRAY
        }
    }

    // 文档的 aboutToAppear()
    protected override func aboutToAppear() {
        //获取网络图片
        //let httpRes: HttpUtil = HttpUtil()
        //httpRes.getHttpRequest("https://val.qq.com/game-data.html?pageType=1&&heroId=1")
    }

    func build() {
        Stack(Alignment.Top) {
            if (this.currentIndex == 0) {
                //关注页
                Follow()
            }else if(this.currentIndex == 1) {
            	//推荐页
                Recommended()
            }else if(this.currentIndex == 2){
                //放映厅
                VideoHall()
            }
            Row {
                Image(@r(app.media.search_icon)).width(20.vp).height(20.vp)
                List() {
                    ForEach(
                        topTabList,
                        itemGeneratorFunc: {
                            item: String, index: Int64 => ListItem() {
                                Column() {
                                    Text(item).fontSize(16.vp).fontColor(changeFontColor(index))
                                    Divider().width(changeDividerWidth(index)).strokeWidth(2.vp).color(
                                        changeDividerColor(index)).margin(top: 5.vp)
                                }.padding(top: 15.vp).width(Constants.LIST_ITEM_WIDTH).onClick(
                                    {evt => this.currentIndex = index})
                            }
                        }
                    )
                }.id("topTabList").listDirection(Axis.Horizontal).height(Constants.FULL_SIZE).width(
                    Constants.LIST_WIDTH)

                Image(@r(app.media.add1)).width(20.vp).height(20.vp)
            }.height(50.vp).width(Constants.FULL_SIZE).alignItems(VerticalAlign.Center).justifyContent(
                FlexAlign.SpaceAround)
        }.width(Constants.FULL_SIZE).height(Constants.FULL_SIZE)
    }
}

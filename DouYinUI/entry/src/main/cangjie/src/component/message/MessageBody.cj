/**
 * Created on 2024/8/29
 */
package ohos_app_cangjie_entry.component.message

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
import ohos.state_macro_manage.*
import cj_res_entry.app
import ohos_app_cangjie_entry.model.{FriendList, FriendModel}

@Component
public class MessageBody {
    func build() {
        Column() {
            //好友状态列表
            List(space: 15) {
                ListItem() {
                    otherInfoColumn(@r(app.media.ic_other_img), "黑马喽")
                }
                ListItem() {
                    otherInfoColumn(@r(app.media.ic_other_img), "黑马喽")
                }
                ForEach(
                    FriendList,
                    itemGeneratorFunc: {
                        item: FriendModel, index: Int64 => ListItem() {
                            friendInfoColumn(item)
                        }
                    }
                )
            }.width(95.percent).listDirection(Axis.Horizontal)
            //TODO:完成余下部分开发 2024/8/30
        }.width(100.percent).height(100.percent)
    }

    //好友信息
    @Builder
    func friendInfoColumn(item: FriendModel) {
        Column(5) {
            Stack() {
                Row() {
                    Image(item.getImg()).width(50).height(50).borderRadius(50)
                }.width(100.percent).height(100.percent).justifyContent(FlexAlign.Center).alignItems(
                    VerticalAlign.Center)
                if (item.getStatus() == "在线") {
                    Row() {
                        Image(@r(app.media.ic_status)).width(18).height(18).objectFit(ImageFit.Fill)
                    }.borderRadius(50).padding(2).backgroundColor(Color.WHITE)
                }
            }.width(59).height(59).alignment(Alignment.BottomEnd)
            Text(item.getName()).fontSize(14.vp).fontWeight(FontWeight.Medium)
        }
    }

    //其他信息组件
    @Builder
    func otherInfoColumn(image: CJResource, lable: String) {
        Column(5) {
            Row() {
                Image(image).width(50).height(50).borderRadius(50)
            }.borderWidth(2).borderColor(Color.BLUE).borderRadius(50).padding(2)
            Text(lable).fontSize(14.vp).fontWeight(FontWeight.Medium)
        }
    }
}

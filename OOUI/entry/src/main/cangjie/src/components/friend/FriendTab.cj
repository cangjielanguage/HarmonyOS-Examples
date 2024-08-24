/**
 * Created on 2024/8/23
 */
package ohos_app_cangjie_entry.components.friend
import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.mock.*
import ohos_app_cangjie_entry.entity.*

@Component
public class FriendTab {
    @State var activeInd: Int64 = 0;

    let tabBarArr = ["好友", "分组"]

    let userList = [user2, user3, user4, user5, user6, user7, user8, user9, user10]

    func onSwipe(index: Int32) {
        this.activeInd = Int64(index)
    }

    @Builder
    func swiperContent() {
        Column(10) {
            ForEach(userList, itemGeneratorFunc: { user: User, index: Int64 =>
                        FriendListItem(user: user);
            })
        }.width(100.percent)
        .padding(left: 12, right: 12)
    }

    func build() {
        Column(20) {
            Row(10) {
                ForEach(tabBarArr, itemGeneratorFunc:{content: String, ind: Int64 =>
                    if(ind == activeInd) {
                        Text(content).fontColor(Color(68, 147, 230))
                        .decoration(decorationType: TextDecorationType.Underline, color: Color(68, 147, 230))
                    } else {
                        Text(content)
                    }
                })
            }.width(100.percent).padding(left: 12, right: 12)

            Swiper() {
                swiperContent()

                swiperContent()
            }.loop(false)
            .indicator(false)
            .onChange({
                index => onSwipe(index)
            })
        }.backgroundColor(0xffffff)
        .padding(top: 20, bottom: 20)
    }
}
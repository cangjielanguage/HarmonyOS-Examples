/**
 * Created on 2024/8/26
 */
package ohos_app_cangjie_entry.components.chat

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import cj_res_entry.app
import ohos.resource_manager.*
import ohos_app_cangjie_entry.util.*
import ohos_app_cangjie_entry.entity.*
import ohos_app_cangjie_entry.mock.*
import ohos.router.Router
import ohos_app_cangjie_entry.global.*
import std.collection.ArrayList
@Component
public class ChatList {
    @Builder
    public func ChatListItem(
        id !: Int64,
        time!: String,
        msg!: String,
        foWeight !: FontWeight,
        foColor !: Color,
        backColor !: Color,
        date !: Bool,
        bindItem!: Chat,
        onClick!: (Chat) -> Unit
    )
    {
        Row() {
            Column() {
                if(!date) {
                    Row() {
                        Row() {
                            Text(time)
                            .fontSize(16)
                            .textOverflow(TextOverflow.Ellipsis)
                            .fontWeight(FontWeight.Medium)
                            .fontColor(0xa3a3a3)
                            .maxLines(1)
                            .margin(left:15)
                        }
                        .layoutWeight(1)
                    }
                    .justifyContent(FlexAlign.Center)
                    .alignItems(VerticalAlign.Bottom)
                    .margin(bottom: 5)
                }

                Row() {
                    Text(msg)
                    .fontSize(17)
                    .fontColor(foColor)
                    .textOverflow(TextOverflow.Ellipsis)
                    .maxLines(1)
                    .layoutWeight(1)
                    .fontWeight(foWeight)
                }
                .justifyContent(FlexAlign.Center)
                .alignItems(VerticalAlign.Center)
                .width(100.percent)
                .backgroundColor(backColor)
                .borderRadius(10)
                .padding(top:15,bottom:15,left:15,right:15)
            }
            .layoutWeight(1)
        }
        .padding(top: 2, bottom: 2,left:5,right:5)
        .width(100.percent)
        .margin(top: 5)
        .onClick({ e: ClickEvent =>
            onClick(bindItem)
            tabOnClick(id)
        })
    }

    @State var curIndex: Int64 = CURRENT_INDEX.get()
    @State var curDate: String = ""

    public func tabOnClick(index: Int64) {
        this.curIndex = index
    }

    // 聊天项点击的回调
    func privateChatOnClick(target: Chat) {
        CURRENT_CHAT.set(target)
        CURRENT_INDEX.set(target.id)
        Router.push(url: "EntryView")
    }

    func ifSameDate(date: String): Bool {
        let flag = this.curDate == date
        if (!flag) {
            this.curDate = date
        }
        match (flag) {
            case true => true
            case _ => false
        }
    }

    func changeFoColorByIndex(index: Int64): Color {
        match (this.curIndex == index) {
            case true => Color(0x3e81d3)
            case _ => Color(0x000000)
        }
    }

    func changebackColorByIndex(index: Int64): Color {
        match (this.curIndex == index) {
            case true => Color(0xe3f1fe)
            case _ => Color(0xffffff)
        }
    }

    func changeFoWeightByIndex(index: Int64): FontWeight {
        match (this.curIndex == index) {
            case true => FontWeight.Bold
            case _ => FontWeight.Normal
        }
    }

    @State
    var privateChatDataSource: GeneralDataSource<Chat> = CHATDATASOURSE

    func build() {
        Column() {
            List() {
                LazyForEach(privateChatDataSource, itemGeneratorFunc: {elem: Chat, index: Int64 =>
                    ListItem() {
                        ChatListItem(
                            id:elem.id,
                            time: elem.time,
                            msg: elem.msgs[0].content,
                            foWeight: this.changeFoWeightByIndex(elem.id),
                            foColor: this.changeFoColorByIndex(elem.id),
                            backColor: this.changebackColorByIndex(elem.id),
                            date: this.ifSameDate(elem.time),
                            bindItem: elem,
                            onClick: privateChatOnClick
                        )
                    }
                    .backgroundColor(0xffffff)
                })
            }
            .padding(left: 0, right: 0, bottom: 0)
        }
        .width(100.percent)
        .height(90.percent)
    }
}
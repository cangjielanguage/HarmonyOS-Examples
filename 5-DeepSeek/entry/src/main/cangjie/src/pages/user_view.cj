/**
 * Created on 2025/2/13
 */
package ohos_app_cangjie_entry.pages
import ohos.base.*
import ohos.component.*
import ohos.state_macro_manage.*
import ohos.state_manage.*
import ohos.resource_manager.*
import cj_res_entry.*
import ohos.router.Router
import ohos_app_cangjie_entry.components.smallTitle
import ohos_app_cangjie_entry.components.radios
import encoding.json.*

extend Text {
    func style(color!: Color = Color(0x000000), size!: Int64 = 12, weight!: FontWeight = FontWeight.Medium) {
        this.fontColor(color)
        .fontSize(size)
        .fontWeight(weight)
    }
}

extend Row {
    func style() {
        this.width(100.percent)
        .padding(left: 5, right: 5, bottom: 15, top: 10)
        .justifyContent(FlexAlign.SpaceBetween)
    }
}

extend Column {
    func style() {
        this.padding(left: 20, right: 20, top:5, bottom: 5)
        .margin(left:10, right:10)
        .backgroundColor(0xffffff)
        .borderRadius(15)
    }
}

@CustomDialog
class colorDialog {
    var controller: Option<CustomDialogController> = Option.None
    func build() {
        Column() {
            Text("颜色主题").style(size: 18, weight: FontWeight.Bold).height(60)
            Divider().strokeWidth(1).color(0xd5d5d5)
            Column() {
                radios(group: "radioGroup", text: "系统", bottom: 25)
                radios(group: "radioGroup", text: "浅色", bottom: 25)
                radios(group: "radioGroup", text: "深色", bottom: 0)
            }.padding(20)

            Divider().strokeWidth(1).color(0xd5d5d5)

            Button("确定")
            .backgroundColor(0xffffff)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(0x3f7cdc)
            .margin(top: 10)
            .onClick { e =>
                controller?.close()
            }

        }
        .height(280)
        .justifyContent(FlexAlign.Center)
    }
}

@Entry
@Component
public class userView {
    public func noEvent () {}

    @Builder
    public func userListItem(src!: CJResource, name!: String, text!: String = "", color!: Color = Color(0x000000), next!: Bool = true, event!: () -> Unit = noEvent) {
        Row() {
            Row() {
                Image(src).size(width: 15, height: 15).margin(right: 10)
                Text(name)
                .fontColor(color)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
            }.justifyContent(FlexAlign.Start)

            Row() {
                if (text != "") {
                    Text(text)
                    .fontColor(color)
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .margin(right: 5)
                }
                if (next) {
                    Image(@r(app.media.next)).size(width: 20, height: 20)
                }
            }.justifyContent(FlexAlign.End)
        }.width(100.percent)
        .backgroundColor(0xffffff)
        .padding(left: 0, right: 0, bottom: 10, top: 10)
        .justifyContent(FlexAlign.SpaceBetween)
        .onClick ({ e =>
            event()
        })
    }

    // 回退的按钮点击
    func onBackBtnClick() {
        Router.back()
    }

    func toUserAgreementPage() {
        var params: JsonObject = JsonObject()
        params.put("title", JsonString("DeepSeek 用户协议"))
        params.put("src", JsonString("https://cdn.deepseek.com/policies/zh-CN/deepseek-terms-of-use.html"))
        Router.push(url: "aboutView", params: params)
    }

    func toPrivacyPolicyPage() {
        var params: JsonObject = JsonObject()
        params.put("title", JsonString("DeepSeek 隐私政策"))
        params.put("src", JsonString("https://cdn.deepseek.com/policies/zh-CN/deepseek-privacy-policy.html"))
        Router.push(url: "aboutView", params: params)
    }

    func toThirdPartyInfoSharingListPage() {
        var params: JsonObject = JsonObject()
        params.put("title", JsonString("DeepSeek 第三方信息共享清单"))
        params.put("src", JsonString("https://cdn.deepseek.com/policies/zh-CN/third-party-info-sharing-list.html"))
        Router.push(url: "aboutView", params: params)
    }

    func toAppPermissionsPage() {
        var params: JsonObject = JsonObject()
        params.put("title", JsonString("应用权限申请与使用情况说明"))
        params.put("src", JsonString("https://cdn.deepseek.com/policies/zh-CN/app-permissions.html"))
        Router.push(url: "aboutView", params: params)
    }

    var colorDialogController: CustomDialogController = CustomDialogController(CustomDialogControllerOptions(builder: colorDialog()))

    func openColorDialog() {
        colorDialogController.`open`()
    }

    func build() {
        Scroll(){
            Column() {
                Row() {
                    Image(@r(app.media.prev)).size(width: 22, height: 22).fillColor(0x000000)
                    .onClick({
                        e: ClickEvent => this.onBackBtnClick()
                    })

                    Text("账户").style(size: 16, weight: FontWeight.Bold)

                    Column().width(22)
                }.style()

                Column() {
                    smallTitle(text: "账户")
                    Column() {
                        userListItem(src: @r(app.media.phone), name: "手机号码", text: "138****3838", next: false)
                        userListItem(src: @r(app.media.wechat), name: "手机号码", text: "已绑定", next: false)
                    }.style()
                }.margin(bottom: 10)

                Column() {
                    smallTitle(text: "关于")
                    Column() {
                        userListItem(src: @r(app.media.agreement), name: "用户协议", event: toUserAgreementPage)
                        userListItem(src: @r(app.media.privacy), name: "隐私政策", event: toPrivacyPolicyPage)
                        userListItem(src: @r(app.media.share), name: "第三方资讯共享清单", event: toThirdPartyInfoSharingListPage)
                        userListItem(src: @r(app.media.limit), name: "应用程式权限", event: toAppPermissionsPage)
                        userListItem(src: @r(app.media.update), name: "检查更新", text: "1.0.7(36)")
                    }.style()
                }.margin(bottom: 10)

                Column() {
                    smallTitle(text: "应用")
                    Column() {
                        userListItem(src: @r(app.media.color), name: "颜色主题", text: "系统", event: openColorDialog)
                        userListItem(src: @r(app.media.language), name: "应用语言", text: "中文(繁体中文)")
                    }.style()
                }.margin(bottom: 18)

                Column() {
                    Column() {
                        userListItem(src: @r(app.media.us), name: "联络我们")
                    }.style()
                }.margin(bottom: 18)

                Column() {
                    Column() {
                        userListItem(src: @r(app.media.out), name: "登出", next: false)
                    }.style()
                }.margin(bottom: 18)

                Column() {
                    Column() {
                        userListItem(src: @r(app.media.deletehistory), name: "删除所有历史对话", color: Color(0xd74c47), next: false)
                        userListItem(src: @r(app.media.deleteuser), name: "删除账户", color: Color(0xd74c47), next: false)
                    }.style()
                }.margin(bottom: 22)

                Column() {
                    Text("模型名称: Deepseek Chat").style(color: Color(0x737373))
                    Text("备案号: Beijing-DeepseekChat-202404280016").style(color: Color(0x737373))
                    Text("浙ICP备2023025841号-3A").style(color: Color(0x737373))
                    Text("應用程式内容由AI生成，請勿從事反法律法规的活動。").style(color: Color(0x737373))
                }.margin(bottom: 36)
            }
        }
        .backgroundColor(0xfafafa)
        .width(100.percent)
        .height(100.percent)

    }
}
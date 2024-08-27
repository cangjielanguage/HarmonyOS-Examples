package ohos_app_cangjie_entry

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
internal import ohos.{router.*, prompt_action.*}
import ohos.state_macro_manage.*

@Entry
@Component
class MyView {
    @State
    var url: String = ""
    @State
    var verify: Bool = false
    @State
    var user: String = ""
    @State
    var password: String = ""
    func build() {
        Column {
            Column {
                Text("OPDS for Next").fontSize(38).fontColor(0x334155).margin(46) //.fontWeight(FontWeight.Bold)
            }.flexGrow(3).justifyContent(FlexAlign.End)
            Column {
                TextInput(placeholder: '输入OPDS地址', text: this.url).margin(8).width(80.percent).height(48).onChange(
                    {
                    value: String => this.url = value
                }).onSubmit({
                    key => this.enterContent()
                })
                if (verify) {
                    TextInput(placeholder: '用户名', text: this.user).margin(8).width(80.percent).height(48).onChange(
                        {
                        value: String => this.user = value
                    })
                    TextInput(placeholder: '密码', text: this.password).margin(8).width(80.percent).setType(
                        InputType.Password).height(48).onChange({
                        value: String => this.password = value
                    }).onSubmit({
                        key => this.enterContent()
                    })
                }
                Row {
                    Button("验证方式").onClick {
                        evt => verify = !verify
                    }.margin(top: 40).fontSize(18).fontColor(0x334155).height(48).backgroundColor(0xE2E8F0)
                    Button("访问链接").onClick {
                        evt => this.enterContent()
                    }.margin(top: 40, left: 32).fontSize(18).height(48).backgroundColor(0x334155)
                }
            }.flexGrow(5)
        }.width(100.percent).height(100.percent)
    }

    func enterContent() {
        AppStorage.setOrCreate("user", user)
        AppStorage.setOrCreate("password", password)
        if (this.url != "") {
            Router.push(url: "Content", params: this.url)
        } else {
            PromptAction.showToast(message: "地址不应为空")
        }
    }
}

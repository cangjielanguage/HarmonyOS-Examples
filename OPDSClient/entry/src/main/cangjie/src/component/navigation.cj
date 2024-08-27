/**
 * Created on 2024/8/24
 */
package ohos_app_cangjie_entry.component
// metadata.cj

import ohos.state_macro_manage.*

@Component
protected class NavigationComponent {
    @Link
    var navigation: Link

    func build() {
        Column() {
            //            Text(navigation.title).fontSize(16).fontWeight(FontWeight.Medium).margin(8)
            Button(navigation.title).shape(ShapeType.Normal).borderRadius(8).stateEffect(true).fontSize(14).fontColor(0x475569).
                backgroundColor(0xE2E8F0).margin(4).onClick({
                evt => Router.push(url: "Content", params: navigation.href)
            })
        }
    }
}

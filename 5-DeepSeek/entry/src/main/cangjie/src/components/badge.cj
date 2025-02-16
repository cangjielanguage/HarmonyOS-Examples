/**
 * Created on 2025/1/29
 */
package ohos_app_cangjie_entry.components

import ohos.base.*
import ohos.component.*
import ohos.state_macro_manage.*
import ohos.state_manage.*
import ohos.router.Router
import cj_res_entry.*
@Builder
public func ChatAvatar(src!: CJResource, size!: Int64 = 50) {
    Image(src).width(size).height(size).borderRadius(size / 2)
}

@Builder
public func TheOptions(src!: CJResource, text!: String) {
    Row() {
        Text(text)
        .fontWeight(FontWeight.Medium)
        .fontSize(17)
        .width(270)

        Image(src)
        .size(width: 25, height: 25)
    }
    .borderRadius(20)
    .borderColor(0x6d767e)
    .shadow(radius: 50, color:Color(0xececec))
    .padding(25)
    .margin(bottom:20)
    .width(90.percent)
}

@Builder
public func bottomImage(src!: CJResource, text!: String) {
    Text() {
        ImageSpan(src)
        .width(18)
        .height(18)
        .objectFit(ImageFit.Contain)
        .verticalAlign(ImageSpanAlignment.CENTER)
        .margin(right:5)
        Span(text)
        .fontColor(0x717171)
        .backgroundColor(0xf5f5f5)
        .layoutWeight(1)
        .borderRadius(50)
        .fontSize(14)
    }
    .backgroundColor(0xf5f5f5)
    .borderRadius(50)
    .padding(top:7,bottom:7,left:10,right:10)
}


@Builder
public func userAvatarLine(src!: CJResource, text!: String) {
    Row(){
        ChatAvatar(src: src,size:40)
        Text(text)
        .height(50)
        .fontColor(0x000000)
        .backgroundColor(0xffffff)
        .layoutWeight(1)
        .margin(left:10)
    }
    .backgroundColor(0xffffff)
    .padding(top:10,bottom:10,left:15)
    .borderStyle(BorderStyle.Solid)
    .borderWidth(EdgeWidths(top:1.vp,bottom:1.vp))
    .borderColor(0xf2f2f2)
    .onClick { _ =>
        Router.push(url: "userView")
    }
}

@Builder
public func smallTitle(text!: String) {
    Row() {
        Text(text).fontColor(0x9ba2a8)
        .fontSize(12)
        .fontWeight(Bold)
    }.width(90.percent)
    .justifyContent(FlexAlign.Start)
    .margin(left:20)
    .padding(top:5, bottom:5)
}

@Builder
public func radios(group!: String, text!: String, bottom!: Int64) {
    Row() {
        Radio(group: "radioGroup", value: text).checked(true).height(22).width(22).margin(right: 15, left: 20)
        Text(text).fontSize(16).fontWeight(Bold)
    }
    .width(100.percent)
    .justifyContent(FlexAlign.Start)
    .margin(bottom: bottom)
}
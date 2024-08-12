///**
// * Created on 2024/8/7
// */
package ohos_app_cangjie_entry.components.friend
//
//import ohos.base.*
//import ohos.component.*
//import ohos.state_manage.*
//import ohos.state_macro_manage.*
//import ohos_app_cangjie_entry.components.avatar.*
//import ohos_app_cangjie_entry.components.badge.*
//
//@Builder
//public func FriendListItem(
//    src!: CJResource,
//    name!: String,
//    msg!: String,
//    time!: String,
//    count!: Int64,
//    inform!: Bool = true,
//
//) {
//    ListItem() {
//        Row() {
//            Avatar(src: src)
//
//            Column() {
//                Row() {
//                    Text(name).textOverflow(TextOverflow.Ellipsis)
//                    .maxLines(1).layoutWeight(1)
//
//                    Text(time).width(80).textAlign(TextAlign.End)
//                }.justifyContent(FlexAlign.Center).alignItems(VerticalAlign.Bottom)
//
//                Row() {
//                    Text(msg).textOverflow(TextOverflow.Ellipsis)
//                    .maxLines(1).layoutWeight(1)
//
//                    Row() {
//                        FreeChatBadge(count: count, inform: inform)
//                    }.width(80).justifyContent(FlexAlign.End)
//                }.justifyContent(FlexAlign.Center).alignItems(VerticalAlign.Center)
//            }.layoutWeight(1)
//        }
//    }
//}
//
//@Builder
//public func FriendListItem(
//    src!: CJResource,
//    groupName!: String,
//    name!: String,
//    msg!: String,
//    time!: String,
//    count!: Int64,
//    inform!: Bool = true
//) {
//    FriendListItem(
//        src: src,
//        name: "${groupName}: ${name}",
//        msg: msg,
//        time: time,
//        count: count,
//        inform: inform
//    )
//}
//

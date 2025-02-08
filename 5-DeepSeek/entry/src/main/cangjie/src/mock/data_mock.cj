/**
 * Created on 2024/8/26
 */
package ohos_app_cangjie_entry.mock

import ohos_app_cangjie_entry.chat.*
import cj_res_entry.*
import ohos.resource_manager.*
import ohos.state_manage.*
import ohos.component.*
import ohos.state_macro_manage.*
import std.collection.HashMap
import ohos.base.*
import ohos_app_cangjie_entry.components.badge.*

public var userAvatar = @r(app.media.user)
public var systemAvatar = @r(app.media.system)

public let chat1 = Chat(1,"2018/08/08", [
    Message(AI, "嗨，我是你的新朋友 DeepSeek！初次见面很开心。我呢，可以回答你的各种问题，给你工作学习上提供帮助，还能随时陪你聊天。嗯，你想问点什么呢？")
])

public let chat2 = Chat(2,"2019/08/09", [
    Message(AI, "想体验高难度单人剧本杀游戏吗？")
])

public let chat3 = Chat(3,"2020/08/10", [
    Message(System, "我们玩个游戏吧，请你根据我的描述猜出一样东西，你可以不断向我询问细节"),
    Message(I, "手机和平板都需要的一种辅助工具，一般是长方体形态"),
    Message(AI, "一般卖多少钱"),
    Message(I, "几十元到上百元"),
    Message(AI, "是手机壳/平板套吗")
])

public let chat4 = Chat(4,"2021/08/11", [
    Message(System, "敬请期待")
])

public let chat5 = Chat(5,"2022/08/12", [
    Message(System, "敬请期待")
])

public let chat6 = Chat(6,"2023/08/13", [
    Message(System, "敬请期待")
])

public let chat7 = Chat(7,"2025/08/15", [
    Message(System, "敬请期待")
])

public let chat8 = Chat(8,"2025/08/15", [
    Message(System, "你是一个夸夸机，会给我无限鼓励和能量")
])

public let chat9 = Chat(9,"2025/08/15", [
    Message(System, "你会用林黛玉的风格回复哥哥所有问题")
])


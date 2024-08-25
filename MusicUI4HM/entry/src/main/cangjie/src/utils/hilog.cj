/**
 * Created on 2024/8/24
 */
package ohos_app_cangjie_entry.utils

internal import ohos.hilog.*

public class HiLog { // 打印日志
    public init() {
    }

    public static func info(tag: String, msg: String): Unit {
        Hilog.info(0x0001, tag, msg)
    }

    public static func error(tag: String, msg: String): Unit {
        Hilog.error(0x0001, tag, msg)
    }
}

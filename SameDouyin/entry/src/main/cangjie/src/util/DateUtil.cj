/**
 * Created on 2024/8/25
 */
package ohos_app_cangjie_entry.util

import std.time.*

//计算时间差值
public func calTimeDifference(value: String): String {
    //准备结果
    var result: String = ""
    //获取当前日期
    let todayTime: DateTime = DateTime.now()
    //将字符串格式的时间格式化成DateTime格式
    var date: DateTime = DateTime.parse(value,"yyyy/MM/dd HH:mm:ss")
    //使用Duration计算时间差返回Duration实例
    var calDate: Duration = Duration.since(date)
    //匹配计算出的时间差值，并返回对应的字符串
    if (todayTime.year - date.year > 0) {
        result = "${todayTime.year - date.year}年前"
    }
    if (calDate.toDays() > 0 && calDate.toDays() <= 30) {
        result = "${calDate.toDays()}天前"
    }
    if (calDate.toHours() > 0 && calDate.toHours() < 24) {
        result = "${calDate.toHours()}小时前"
    }
    if (calDate.toMinutes() > 0 && calDate.toMinutes() < 60) {
        result = "${calDate.toMinutes()}分钟前"
    }
    if (calDate.toSeconds() > 0 && calDate.toMinutes() < 60) {
        result = "${calDate.toMinutes()}秒前"
    } else {
        result = "刚刚"
    }
    return result
}

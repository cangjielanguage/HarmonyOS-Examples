/**
 * Created on 2024/8/24
 */
package ohos_app_cangjie_entry.utils

internal import ohos.window.*
internal import ohos.display.*

public func getDeviceWidth(windowStage: WindowStage): UInt32 { // 用于获取当前设备的宽度，单位非vp
    let windowProp: Window = windowStage.getMainWindow() // 获取主窗口
    let properties: WindowProperties = windowProp.getWindowProperties() // 获取窗口属性
    let width: UInt32 = properties.windowRect.width
    HiLog.info("Windows", "Device`s width is ${width}xp")
    return width
}

public func updateBreakPoint(width: UInt32): String { // 用于判断设备属于什么类型，“xs”｜“sm”｜“md”｜“lg”
    let widthVp: Float32 = Float32(width) / getDefaultDisplaySync().densityPixels // 将单位转换为vp
    HiLog.info("Windows", "Device`s width is ${widthVp}vp")
    var bp: String = ""
    if (widthVp < 320.0) { // 根据宽度判断设备类型
        bp = 'xs'
    } else if (widthVp < 600.0) {
        bp = 'sm'
    } else if (widthVp < 840.0) {
        bp = 'md'
    } else {
        bp = 'lg'
    }
    HiLog.info("Windows", "Device`s type is ${bp}")
    return bp
}

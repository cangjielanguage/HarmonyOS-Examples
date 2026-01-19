package ohos_app_cangjie_entry.service

import ohos.ark_interop.*
import ohos.app.ability.ui_ability.UIAbilityContext
import ohos.ability_access_ctrl.{ AtManager, AbilityAccessCtrl }
import ohos.business_exception.BusinessException
import ohos.hilog.Hilog
import ohos.security.permission_request_result.PermissionRequestResult
import ohos_app_cangjie_entry.entity.*

public class LocationService {
    private let jsRuntime: JSRuntime // ArkTS 运行时
    private let jsContext: JSContext // ArkTS 代码执行上下文
    private let jsModule: JSObject // 位置服务模块
    private static var instance: ?LocationService = None

    private init() {
        this.jsRuntime = JSRuntime()
        this.jsContext = jsRuntime.mainContext // 保存默认执行上下文，便于互操作代码引用
        // 加载位置服务模块
        let module: JSValue = jsContext.requireSystemNativeModule("geoLocationManager")
        if (!module.isObject()) {
            throw Exception("Failed to load module: geoLocationManager")
        }
        this.jsModule = module.asObject()
    }

    // 单例模式
    public static func getInstance() {
        if (let None <- instance) {
            instance = LocationService()
        }
        return instance.getOrThrow()
    }

    // 为了使用位置服务，需要在两处做权限申请
    // 1: 在 module.json5 的 requestPermissions 字段登记申请位置访问权限
    // 2: 在运行时主动向用户申请位置访问授权，代码如下
    public static func requestPermissions(context: UIAbilityContext): Unit {
        let permissions = [
            "ohos.permission.APPROXIMATELY_LOCATION",
            "ohos.permission.LOCATION"
        ]
        let atManager: AtManager = AbilityAccessCtrl.createAtManager()
        atManager.requestPermissionsFromUser(context, permissions) {
                error: ?BusinessException, result: ?PermissionRequestResult =>
            if (error.isSome()) {
                Hilog.error(0, "LocationService", "requestPermissions failed: ${error}")
                return
            }

            let prResult: PermissionRequestResult = result.getOrThrow()
            for (i in 0..prResult.permissions.size) {
                let permission = prResult.permissions[i]
                let auth = prResult.authResults[i]
                if (auth != 0) { // 用户不授予某个权限
                    Hilog.error(0, "LocationService", "Permission denied: ${permission}")
                    return
                }
            }
        }
    }

    public func isLocationEnabled(): Bool {
        // 调用同步函数，将 JSValue 类型返回值转为 JSBoolean 类型
        let result = jsModule.callMethod("isLocationEnabled").asBoolean()
        return result.toBool()
    }

    // 这里为避免冗余编码，为 Promise.then 回调函数的共性代码做了简单封装
    private func jsCallback(task: (JSObject) -> Unit) {
        jsContext.function({ context: JSContext, callInfo: JSCallInfo =>
            let arg: JSValue = callInfo[0] // 回调参数
            task(arg.asObject())
            return context.undefined().toJSValue() // 仅用于占位的返回值
        })
    }

    public func getCurrentLocation(onSuccess: (Location) -> Unit): Unit {
        let promise: JSPromise = jsModule.callMethod("getCurrentLocation").asPromise()
        promise.then(
            jsCallback { object => Location(object) |> onSuccess }, // onFulfilled 回调函数
            onRejected: jsCallback { error =>
                Hilog.error(0x0000, "LocationService",
                    "Failed to call getCurrentLocation: ${error['message'].asString()}")
            }
        )
    }
}
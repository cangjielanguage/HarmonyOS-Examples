# 加载和调用 ArkTS 模块

本应用示例演示了如何加载和调用 ArkTS 位置服务模块[@ohos.geoLocationManager ](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-geolocationmanager)，获取服务状态和位置信息。

### 效果预览

<img src="./screenshots/demo.png" width="30%">

### 互操作实现步骤

`src/main/cangjie/service/LocationService.cj`中实现了对 ArkTS 位置服务模块`@ohos.geoLocationManager`的加载和调用。

#### 初始化互操作环境

在`LocationService.cj`中定义了一个名为`LocationService`的类，它持有用于互操作的`JSRuntime`实例，为保证`JSRuntime`实例的唯一性和生命周期安全，这里使用了单例设计模式。

在构造函数中，我们进行如下初始化操作：

1. 创建`JSRuntime`实例（ArkTS 运行时）
2. 将默认执行上下文（`mainContext`）保存到成员变量`jsContext`中，便于互操作代码引用。
3. 调用`requireSystemNativeModule`函数加载`geoLocationManager`模块（不用写`@ohos`前缀），并转为`JSObject`类型，后面作为对象访问其成员函数或属性。

```cangjie
import ohos.ark_interop.*

public class LocationService {
    private let jsRuntime: JSRuntime // ArkTS 运行时
    private let jsContext: JSContext // ArkTS 代码执行上下文
    private let jsModule: JSObject // 位置服务模块
    private static var instance: ?LocationService = None

    private init() {
        this.jsRuntime = JSRuntime()
        this.jsContext = jsRuntime.mainContext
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
}
```

#### 查询位置服务状态

`geoLocationManager`模块中的[isLocationEnabled](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-geolocationmanager#geolocationmanagerislocationenabled)函数用于查询位置服务是否开启（用户在控制中心是否点亮了定位图标），这是一个同步函数，返回`boolean`类型值，调用比较简单：

```cangjie
public func isLocationEnabled(): Bool {
	// 调用同步函数，将 JSValue 类型返回值转为 JSBoolean 类型
    let result = jsModule.callMethod("isLocationEnabled").asBoolean()
    return result.toBool()
}
```

#### 查询设备位置信息

如果位置服务开启且获得了访问设备位置权限，就可以通过`geoLocationManager`模块中的`getCurrentLocation`函数获取设备当前位置信息，这是一个异步函数，调用后返回`Promise`类型值，需要进一步注册`then`回调函数（`onFulfilled`和`onRejected`），以获取查询结果或错误信息。

```cangjie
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
            Hilog.error(1, "LocationService",
                "Failed to call getCurrentLocation: ${error['message'].asString()}")
        }
    )
}
```

其中`Location`是仓颉侧表示位置信息的数据类型，定义在`src/main/cangjie/entity/Location.cj`文件中：

```cangjie
public class Location  {
    public var latitude: Float64 = 0.0
    public var longitude: Float64 = 0.0

    public init(object: JSObject) {
        if (object["latitude"].isNumber()) {
            latitude = object["latitude"].asNumber().toFloat64()
        }
        if (object["longitude"].isNumber()) {
            longitude = object["longitude"].asNumber().toFloat64()
        }
    }
}
```

> [!NOTE]
>
> 本示例需要访问设备位置信息，因此要向用户申请位置信息授权，相关配置和代码请参看完整示例项目。


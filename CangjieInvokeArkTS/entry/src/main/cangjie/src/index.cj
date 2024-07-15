package ohos_app_cangjie_entry

internal import ohos.base.LengthProp
internal import ohos.component.Column
internal import ohos.component.Row
internal import ohos.component.Button
internal import ohos.component.Text
internal import ohos.component.CustomView
internal import ohos.component.CJEntry
internal import ohos.component.loadNativeView
internal import ohos.state_manage.SubscriberManager
internal import ohos.state_manage.ObservedProperty
import ohos.state_macro_manage.*
internal import ohos.ark_interop.*
internal import ohos.ability.*
internal import ohos.ark_interop_helper.*
internal import ohos.prompt_action.*

var runtime = Option<JSRuntime>.None;
var globalAbilityContext: ?AbilityContext = None
func getRuntime() {
    return match (runtime) {
        case Some(v) => v
        case None =>
            let v = JSRuntime()
            runtime = v
            v
    }
}

func getContext(): AbilityContext {
    match (globalAbilityContext) {
        case Some(context) =>
            context
        case _ =>
            AppLog.error("####getContext err ")
            throw Exception("get globalAbilityContext failed")
    }
}

func getJSContext(runtime: JSRuntime): JSValue {
    let abilityContext = getContext()
    getJSContext(runtime, abilityContext)
}

enum CameraPosition {
    | CAMERA_POSITION_BACK
    | CAMERA_POSITION_FRONT
}

func loadJsModule() {
    getContext()
    var hasContext = match(globalAbilityContext) {
        case Some(_) => true
        case None => false
    }
    getRuntime()
    var hasRuntime = match(runtime) {
        case Some(_) => true
        case None => false
    }
    return hasContext && hasRuntime
}

func getCameraPicker(cameraPosition: CameraPosition) {
    let context = getRuntime().mainContext
    let picker = context.requireSystemNativeModule("multimedia.cameraPicker").asObject(context)
    let camera = context.requireSystemNativeModule("multimedia.camera").asObject(context)

    let pickerProfile = context.object()
    pickerProfile["cameraPosition"] = match(cameraPosition) {
        case CAMERA_POSITION_BACK => camera["CameraPosition"].asObject(context)["CAMERA_POSITION_BACK"]
        case CAMERA_POSITION_FRONT => camera["CameraPosition"].asObject(context)["CAMERA_POSITION_FRONT"]
    }
    let mediaTypes = context.array([picker["PickerMediaType"].asObject(context)["PHOTO"], picker["PickerMediaType"].asObject(context)["VIDEO"]])
    let promise = picker["pick"].asFunction(context).call([getJSContext(getRuntime()), mediaTypes.toJSValue(), pickerProfile.toJSValue()]).asPromise(context)

    let onResolved = context.function({context2: JSContext, callInfo: JSCallInfo =>
        AppLog.info("getCameraPicker success")
        context2.void
    })
    let onRejected = context.function({context2: JSContext, callInfo: JSCallInfo =>
        AppLog.info("getCameraPicker fail")
        context2.void
    })
    promise.then(onResolved, onRejected: onRejected)
}

@Entry
@Component
class MyView {
    @State var isLoaded: Bool = false

    func build() {
        Column(20) {
            Text("仓颉调用 ArkTS 接口").fontSize(25).margin(top: 100, bottom: 30)

            Button("加载 ArkTS 模块").onClick { event =>
                isLoaded = loadJsModule()
                if (isLoaded) {
                    PromptAction.showToast(message: "加载成功")
                } else {
                    PromptAction.showToast(message: "加载失败")
                }
            }

            Button("启动前置相机").onClick {
                evt =>
                if (isLoaded) {
                    getCameraPicker(CAMERA_POSITION_FRONT)
                } else {
                    PromptAction.showToast(message: "请先加载 ArkTS 模块")
                }

            }

            Button("启动后置相机").onClick {
                evt =>
                if (isLoaded) {
                    getCameraPicker(CAMERA_POSITION_BACK)
                } else {
                    PromptAction.showToast(message: "请先加载 ArkTS 模块")
                }
            }
        }.width(100.percent)
    }
}
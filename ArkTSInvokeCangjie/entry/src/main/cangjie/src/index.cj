package entry

internal import ohos.ark_interop.JSModule
internal import ohos.ark_interop.JSContext
internal import ohos.ark_interop.JSCallInfo
internal import ohos.ark_interop.JSValue
internal import std.sort.*
import cj_res_entry.app

func CJStrSort(runtime: JSContext, callInfo: JSCallInfo): JSValue {
    let value = callInfo[0].toString(runtime)
    var result: String = ""
    if(value.size == 0) {
       result = "NA"
    } else {
        let arr = value.split(",")
        arr.sort()
        for(i in arr) {
            result = result + i + "\n"
        }

    }
    runtime.string(result).toJSValue()

}

let EXPORT_MODULE = JSModule.registerModule {
    runtime, exports => exports["CJStrSort"] = runtime.function(CJStrSort).toJSValue()
}

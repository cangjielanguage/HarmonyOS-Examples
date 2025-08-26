/**
 * Created on 2025/8/26
 */
package ohos_app_cangjie_entry.interop.framework

import ohos.ark_interop.*
import ohos.base.BusinessException

import ohos_app_cangjie_entry.interop.*

public open class ArkTSMethod<T> where T <: JSConvertible<T> {
    protected let parentObj: JSObject
    protected let ctx: JSContext
    protected let name: String

    public init(parent: JSObject, ctx: JSContext, name: String) {
        this.parentObj = parent
        this.ctx = ctx
        this.name = name
    }

    protected func convertArgs(args: Array<ToJSValue>): Array<JSValue> {
        Array<JSValue>(args.size) { index =>
            args[index].toJSV(this.ctx)
        }
    }
}

public class ArkTSSyncMethod<T> <: ArkTSMethod<T> where T <: JSConvertible<T> {
    public init(parent: JSObject, ctx: JSContext, name: String) {
        super(parent, ctx, name)
    }

    public func call(args: Array<ToJSValue>): T {
        let jsArgs: Array<JSValue> = super.convertArgs(args)
        let jsResult: JSValue = parentObj.callMethod(name, jsArgs)

        T.fromJSV(jsResult) ?? throw MethodResultRequiredException(name)
    }
}

public class ArkTSAsyncMethod<T> <: ArkTSMethod<T> where T <: JSConvertible<T> {
    public init(parent: JSObject, ctx: JSContext, name: String) {
        super(parent, ctx, name)
    }

    private func createExceptionFromJSValue(jsError: JSValue, methodName: String): BusinessException {
        let jsTypeStr: String = jsError.typeof().toString()
        match (jsTypeStr) {
            case "object" =>
                let errObj: JSObject = jsError.asObject()
                let code: Int32 = Int32(Number.fromJSV(errObj.tryGetProperty("code")) ?? -1.0)
                let message: String = String.fromJSV(errObj.tryGetProperty("message")) ?? "ArkTS method '${methodName}' failed with an unknown error object."
                BusinessException(code, message)
            case "string" =>
                let message: String = jsError.asString().toString()
                BusinessException(-1, message)
            case _ =>
                BusinessException(-1, "ArkTS method '${methodName}' rejected with an unexpected type: ${jsTypeStr}.")
        }
    }

    private func execute(args: Array<JSValue>, callback: BusinessCallback<T>): Unit {
        let promise: JSPromise = parentObj.callMethod(name, args).asPromise()

        let onFulfilled: JSFunction = ctx.function { _: JSContext, callInfo: JSCallInfo =>
            ctx.postJSTask { callback(None, T.fromJSV(callInfo[0])) }
            ctx.undefined().toJSValue()
        }

        let onRejected: JSFunction = ctx.function { _: JSContext, callInfo: JSCallInfo =>
            let err: BusinessException = createExceptionFromJSValue(callInfo[0], name)
            ctx.postJSTask { callback(err, None) }
            ctx.undefined().toJSValue()
        }

        promise.then(onFulfilled, onRejected: onRejected)
    }

    public func call(args: Array<ToJSValue>, callback!: BusinessCallback<T>): Unit {
        let jsArgs: Array<JSValue> = super.convertArgs(args)
        execute(jsArgs, callback)
    }
}
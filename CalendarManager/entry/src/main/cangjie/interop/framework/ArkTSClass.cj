/**
 * Created on 2025/8/26
 */
package ohos_app_cangjie_entry.interop.framework

import ohos.ark_interop.*

import ohos_app_cangjie_entry.interop.*

public open class ArkTSClass {
    public let jsObj: JSObject
    protected static let ctx: JSContext = ArkInteropHelper.getMainContext()

    public init(jsObj: JSObject) {
        this.jsObj = jsObj
    }

    protected static func createJSObject(properties: Array<(String, ToJSValue)>): JSObject {
        let obj: JSObject = ctx.object()
        for ((name, p) in properties) {
            obj.setProperty(name, p.toJSV(ctx))
        }
        obj
    }
}
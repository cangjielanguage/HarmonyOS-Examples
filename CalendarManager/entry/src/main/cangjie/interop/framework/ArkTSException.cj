/**
 * Created on 2025/8/26
 */
package ohos_app_cangjie_entry.interop.framework

import ohos_app_cangjie_entry.interop.InteropException

public class MethodResultRequiredException <: InteropException {
    public init(name: String) {
        super("Required result from ArkTS method '${name}' is missing or null.")
    }
}

public class PropertyRequiredException <: InteropException {
    public init(name: String) {
        super("Required ArkTS property '${name}' is missing or null.")
    }
}


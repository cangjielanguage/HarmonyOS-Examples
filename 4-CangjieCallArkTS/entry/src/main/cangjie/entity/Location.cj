package ohos_app_cangjie_entry.entity

import ohos.ark_interop.*

public class Location {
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
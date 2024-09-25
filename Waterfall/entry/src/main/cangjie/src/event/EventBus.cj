/**
 * Created on 2024/9/25
 */
package ohos_app_cangjie_entry.event

import std.collection.*

public class EventBus {
    public var callBackMap = HashMap<String, ArrayList<() -> Unit>>()

    public func on(eventName: String, callback: () -> Unit) {
        var callbackArrRes = callBackMap.get(eventName)
        if (let Some(callbackArr) <- callbackArrRes) {
            callbackArr.append(callback)
        } else {
            callBackMap.put(eventName, ArrayList<() -> Unit>([callback]))
        }
    }

    public func emit(eventName: String) {
        var callbackArrRes = callBackMap.get(eventName)
        if (let Some(callbackArr) <- callbackArrRes) {
            let callback: () -> Unit
            for(callback in callbackArr) {
                callback()
            }
        }
    }
}

public let GLOBAL_EVENT_BUS = EventBus()
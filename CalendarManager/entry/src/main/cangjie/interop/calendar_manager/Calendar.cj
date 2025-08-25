/**
 * Created on 2025/8/23
 */
package ohos_app_cangjie_entry.interop.calendar_manager

import std.collection.ArrayList

import ohos.base.*
import ohos.ark_interop.*
import ohos_app_cangjie_entry.interop.*

public class Calendar {
    private let jsObj: JSObject
    private let ctx: JSContext = ArkInteropHelper.getMainContext()

    public init(jsObject: JSObject) {
        this.jsObj = jsObject
    }

    /**
     * In ArkTS:
     * | 名称 | 类型   | 只读 | 可选 | 说明                                                                                                                                      |
     * | :--- | :----- | :--- | :--- | :---------------------------------------------------------------------------------------------------------------------------------------- |
     * | id   | number | 是   | 否   | 日历账户id，日历账户id是日历账户的唯一标识符，是数据库的自增主键，小于0代表日历账户创建失败，大于0代表日历账户创建成功，没有等于0的情况。 |
     */
    public prop id: Number {
        get() {
            Number.fromJSV(jsObj.getProperty("id")) ?? -1.0 // should not happen
        }
    }

    /**
     * In ArkTS:
     * addEvent(event: Event, callback: AsyncCallback<number>): void
     * 创建日程，入参Event不填日程id、instanceStartTime和instanceEndTime，使用callback异步回调。
     * | 参数名   | 类型                  | 必填 | 说明                                                                                                                                |
     * | :------- | :-------------------- | :--- | :---------------------------------------------------------------------------------------------------------------------------------- |
     * | event    | Event                 | 是   | Event对象。                                                                                                                         |
     * | callback | AsyncCallback<number> | 是   | 回调函数，返回日程id，日程id是日程的唯一标识符，是数据库的自增主键，小于0代表日程创建失败，大于0代表日程创建成功，没有等于0的情况。 |
     */
    public func addEvent(event: Event, callback: BusinessCallback<Number>): Unit {
        let eventJSValue: JSValue = event.toJSV(ctx)
        let promise: JSPromise = jsObj.callMethod("addEvent", eventJSValue).asPromise()

        let onFulfilled: JSFunction = ctx.function { _: JSContext, callInfo: JSCallInfo =>
            ctx.postJSTask { callback(None, Number.fromJSV(callInfo[0])) }
            ctx.undefined().toJSValue()
        }
        let onRejected: JSFunction = ctx.function { _: JSContext, _: JSCallInfo =>
            let err: BusinessException = BusinessException(-1, "Failed to addEvent")
            ctx.postJSTask { callback(err, None) }
            ctx.undefined().toJSValue()
        }

        promise.then(onFulfilled, onRejected: onRejected)
    }

    /**
     * In ArkTS:
     * deleteEvent(id: number, callback: AsyncCallback<void>): void
     * 删除指定id的日程，使用callback异步回调。
     * | 参数名   | 类型                | 必填 | 说明                                                                   |
     * | :------- | :------------------ | :--- | :--------------------------------------------------------------------- |
     * | id       | number              | 是   | 日程id，传入的日程id为正整数，表示已创建日程的id，是日程的唯一标识符。 |
     * | callback | AsyncCallback<void> | 是   | 回调函数。                                                             |
     */
    public func deleteEvent(id: Number, callback: BusinessCallback<Unit>): Unit {
        let idJSValue: JSValue = ctx.number(id).toJSValue()
        let promise: JSPromise = jsObj.callMethod("deleteEvent", idJSValue).asPromise()

        let onFulfilled: JSFunction = ctx.function { _: JSContext, _: JSCallInfo =>
            ctx.postJSTask { callback(None, None) }
            ctx.undefined().toJSValue()
        }
        let onRejected: JSFunction = ctx.function { _: JSContext, _: JSCallInfo =>
            let err: BusinessException = BusinessException(-1, "Fail to deleteEvent")
            ctx.postJSTask { callback(err, None) }
            ctx.undefined().toJSValue()
        }

        promise.then(onFulfilled, onRejected: onRejected)
    }

    /**
     * In ArkTS:
     * getEvents(callback: AsyncCallback<Event[]>): void
     * 查询当前日历下所有日程，使用callback异步回调。
     * | 参数名   | 类型                   | 必填 | 说明                              |
     * | :------- | :--------------------- | :--- | :-------------------------------- |
     * | callback | AsyncCallback<Event[]> | 是   | 回调函数，返回的是Event对象数组。 |
     */
    public func getEvents(callback: BusinessCallback<ArrayList<Event>>): Unit {
        let promise: JSPromise = jsObj.callMethod("getEvents").asPromise()

        let onFulfilled: JSFunction = ctx.function { _: JSContext, callInfo: JSCallInfo =>
            ctx.postJSTask { callback(None, ArrayList<Event>.fromJSV(callInfo[0])) }
            ctx.undefined().toJSValue()
        }
        let onRejected: JSFunction = ctx.function { _: JSContext, _: JSCallInfo =>
            let err: BusinessException = BusinessException(-1, "Fail to getEvents")
            ctx.postJSTask { callback(err, None) }
            ctx.undefined().toJSValue()
        }

        promise.then(onFulfilled, onRejected: onRejected)
    }
}
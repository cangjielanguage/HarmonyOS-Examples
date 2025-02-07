/**
 * Created on 2024/8/26
 */
package ohos_app_cangjie_entry.global

import ohos_app_cangjie_entry.entity.*
import ohos_app_cangjie_entry.mock.*
import std.collection.*
import ohos_app_cangjie_entry.util.*
import ohos.base.*
import ohos.component.*
import std.collection.ArrayList
public class DataStore<T> {
    private var _data: T

    public init(data: T) {
        this._data = data
    }

    public func get(): T {
        return this._data;
    }

    public func set(data: T) {
        this._data = data
    }
}

public class DataInt {
    private var _data: Int64

    public init(data: Int64) {
        this._data = data
    }

    public func get(): Int64 {
        return this._data;
    }

    public func set(data: Int64) {
        this._data = data
    }
}

public var CURRENT_CHAT: DataStore<Chat> = DataStore<Chat>(chat1)
public var CURRENT_INDEX: DataInt = DataInt(1)
public var CHATDATASOURSE: GeneralDataSource<Chat> = GeneralDataSource<Chat>([
    chat1, chat2, chat3, chat4, chat5, chat6, chat7, chat8, chat9
])
public var NEXT_CHAT_INDEX: DataInt = DataInt(9)
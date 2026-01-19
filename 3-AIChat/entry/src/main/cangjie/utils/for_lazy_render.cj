/**
 * Created on 2026/1/13
 */
package ohos_app_cangjie_entry.utils

import ohos.arkui.component.lazy_for_each.*
import std.collection.ArrayList

public class GeneralDataSource<T> <: IDataSource<T> {
    public let data: ArrayList<T>
    public var listener: Option<DataChangeListener> = None
    public var listenerOp: ArrayList<DataChangeListener> = ArrayList<DataChangeListener>()//czc

    public init(data: Array<T>) {
        this.data = ArrayList<T>(data)
    }

    public init(data: ArrayList<T>) {
        this.data = data
    }

    public override func totalCount(): Int64 {
        return data.size
    }

    public override func getData(index: Int64): T {
        return data[index]
    }

    public override func registerDataChangeListener(listener: DataChangeListener): Unit {
        for (listeneritem in listenerOp) {
            if (refEq(listeneritem, listener)) {
                return
            }
        }
        listenerOp.add(listener)
    }

    public override func unregisterDataChangeListener(listener: DataChangeListener): Unit {
        var index = 0
        while (index < listenerOp.size) {
            let listeneritem = listenerOp[index]
            if (refEq(listeneritem, listener)) {
                listenerOp.remove(at: index)
            } else {
                index++
            }
        }
    }

    public func append(item: T) {
        data.add(item)
        // 通知所有注册的监听器，而不仅仅是单个listener
        for (listenerItem in listenerOp) {
            listenerItem.onDataReloaded()
        }
        listener?.onDataReloaded()
    }

    public func get(index: Int64): T {
        if (index < 0) {
            data[data.size + index]
        } else {
            data[index]
        }
    }

    public func set(index: Int64, item: T) {
        if (index < 0) {
            data[data.size + index] = item
        } else {
            data[index] = item
        }
        // 通知所有注册的监听器，而不仅仅是单个listener
        for (listenerItem in listenerOp) {
            listenerItem.onDataReloaded()
        }
        listener?.onDataReloaded()
    }
}
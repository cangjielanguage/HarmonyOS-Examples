package ohos_app_cangjie_entry.interop

// 导入ARKTS互操作相关库
internal import ohos.ark_interop.JSModule
internal import ohos.ark_interop.JSContext
internal import ohos.ark_interop.JSCallInfo
internal import ohos.ark_interop.JSValue
internal import cj_res_entry.app

import ohos.base.*
import ohos.ark_interop.*
import ohos.ark_interop_macro.*
import std.collection.*

import std.sync.sleep
import std.time.Duration

internal import ohos.ark_interop.JSFunction
internal import ohos.ark_interop.JSObject
internal import ohos.ark_interop.JSKeyable
internal import ohos.ark_interop.JSCurrentJSContext
internal import ohos.ark_interop.JSInteropType
internal import ohos.ark_interop.SharedObject
import std.collection.HashMap
import ohos.ark_interop_helper.StageContext
import ohos.ark_interop_helper.arkTsValuetoNapiValue
import ohos.ark_interop_helper.isStageMode
import ohos.ark_interop_helper.getContextStageMode
import ohos.base.AppLog
import ohos.hybrid_base.CJPageEntry
import ohos.ark_interop_macro.Interop
import std.collection.ArrayList

/**
 * OCR文件信息类 - 用于在Cangjie和ArkTS之间传递文件信息
 * @param uri 文件URI
 * @param size 文件大小（字节）
 */
@Interop[ArkTS]
public class OcrFileInfo {
    public OcrFileInfo(
        public let uri: String,
        public let size: Int64,
        public let ocrResult: String
    ) {}
}

/**
 * 文件处理阶段枚举 - 表示OCR处理的生命周期状态
 * UPLOADING: 文件上传中
 * PENDING: 等待处理
 * PARSING: 解析中
 * FINISHED: 处理完成
 * FAILED: 处理失败
 * INVALID: 无效状态
 */
protected enum ProcessStage <: Hashable & ToString {
    UPLOADING | PENDING | PARSING | FINISHED | FAILED | INVALID

    // 从Int8转换为枚举值
    public static func fromInt8(o: Int8) {
        match (o) {
            case 0 => UPLOADING
            case 1 => PENDING
            case 2 => PARSING
            case 3 => FINISHED
            case 4 => FAILED
            case _ => INVALID
        }
    }

    // 将枚举值转换为Int8
    public func i8(): Int8 {
        match (this) {
            case UPLOADING => 0
            case PENDING => 1
            case PARSING => 2
            case FINISHED => 3
            case FAILED => 4
            case INVALID => -1
        }
    }

    // 计算哈希值
    public func hashCode() {
        Int64(i8())
    }

    // 转换为字符串表示
    public func toString() {
        match (this) {
            case UPLOADING => "UPLOADING"
            case PENDING => "PENDING"
            case PARSING => "PARSING"
            case FINISHED => "FINISHED"
            case FAILED => "FAILED"
            case INVALID => "INVALID"
        }
    }

    // 枚举值与Int8的比较
    public operator func ==(r: Int8): Bool {
        match (this) {
            case UPLOADING => r == 0
            case PENDING => r == 1
            case PARSING => r == 2
            case FINISHED => r == 3
            case FAILED => r == 4
            case INVALID => r < 0 || r > 4
        }
    }

    public operator func !=(r: Int8): Bool {
        !(this == r)
    }
}

// OCR回调函数类型定义（一个接收文件信息和状态的回调函数）
public type OcrCallBackFunc = (OcrFileInfo, Int8) -> Unit

// 图库选择OCR功能注册变量
var arkOcrWithSelectedImageFunc: ?(OcrCallBackFunc) -> Unit = None

/**
 * 注册图库选择OCR功能
 */
@Interop[ArkTS]
public func registerOcrWithSelectedImage(fn: ((OcrFileInfo, Int8) -> Unit) -> Unit): Unit {
    arkOcrWithSelectedImageFunc = fn
}

/**
 * 调用图库选择OCR功能
 */
public func arkOcrWithSelectedImage(callback: OcrCallBackFunc) {
    if (let Some(fn) <- arkOcrWithSelectedImageFunc) {
        fn(callback)
    } else {
        () // 空操作
    }
}

// 拍照OCR功能注册变量
var arkOcrWithCameraFunc: ?(OcrCallBackFunc) -> Unit = None

/**
 * 注册拍照OCR功能
 */
@Interop[ArkTS]
public func registerOcrWithCamera(fn: ((OcrFileInfo, Int8) -> Unit) -> Unit): Unit {
    arkOcrWithCameraFunc = fn
}

/**
 * 调用拍照OCR功能
 */
public func arkOcrWithCamera(callback: OcrCallBackFunc) {
    if (let Some(fn) <- arkOcrWithCameraFunc) {
        fn(callback)
    } else {
        () // 空操作
    }
}

// 文档OCR功能注册变量
var arkOcrWithDocumentFunc: ?(OcrCallBackFunc) -> Unit = None

/**
 * 注册文档OCR功能
 */
@Interop[ArkTS]
public func registerOcrWithDocument(fn: ((OcrFileInfo, Int8) -> Unit) -> Unit): Unit {
    arkOcrWithDocumentFunc = fn
}

/**
 * 调用文档OCR功能
 */
public func arkOcrWithDocument(callback: OcrCallBackFunc) {
    if (let Some(fn) <- arkOcrWithDocumentFunc) {
        fn(callback)
    } else {
        () // 空操作
    }
}

// Toast提示功能注册变量
var showToastFunc: ?(String) -> Unit = None

/*
 * 注册Toast提示功能
 */
@Interop[ArkTS]
public func registerShowToast(fn: (String) -> Unit): Unit {
    showToastFunc = fn
}

/*
 * 显示Toast提示
 */
public func showToast(msg: String) {
    if (let Some(fn) <- showToastFunc) {
        fn(msg)
    } else {
        () // 空操作
    }
}
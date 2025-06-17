/**
 * Created on 2025/5/30
 */
package ohos_app_cangjie_entry.interop


import ohos.ark_interop.*
import ohos.ark_interop_macro.*
import ohos.base.*
import ohos.component.*
import ohos.hybrid_base.*
import ohos.state_macro_manage.*
import ohos.state_manage.*
import cj_res_entry.app
import ohos.state_macro_manage_ndk.Watch

@Interop[ArkTS]
public class AudioFileInfo{
    public AudioFileInfo(
        public let uri: String,
        public let size: Int64,
        public let recognitionResult: String
    ) {}
}


public type AudioFunc = (AudioFileInfo, Int8) -> Unit
public var AudioCallBackFunc : ? (AudioFunc) -> Unit = None
@Interop[ArkTS]
public func startRecording(fn: ((AudioFileInfo, Int8) -> Unit) -> Unit ): Unit {
    AudioCallBackFunc = fn
}

public func AudioWithStartRecording(callback: AudioFunc) {
    if (let Some(fn) <- AudioCallBackFunc) {
        fn(callback)
    } else {
        ()
    }
}

public var FileCallBackFunc : ? (AudioFunc) -> Unit = None
@Interop[ArkTS]
public func recognizeFromFile(fn: ((AudioFileInfo, Int8) -> Unit) -> Unit ): Unit {
    FileCallBackFunc = fn
}

public func AudioWithRecognizeFromFile(callback: AudioFunc) {
    if (let Some(fn) <- FileCallBackFunc) {
        fn(callback)
    } else {
        ()
    }
}
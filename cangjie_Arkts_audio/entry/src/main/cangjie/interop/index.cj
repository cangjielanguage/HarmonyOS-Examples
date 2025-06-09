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

@Interop[ArkTS]
public func ShutdownEngine(fn: ((AudioFileInfo, Int8) -> Unit) -> Unit ): Unit  {
    AudioCallBackFunc = fn
}

var Stringstore : String = ""

@Interop[ArkTS]
public func getString(fn: String): Unit {
    Stringstore = fn
}

public func arkgetString() {
    Stringstore
}

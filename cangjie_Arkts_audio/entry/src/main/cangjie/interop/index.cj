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
        public let AudioResult: String
    ) {}
}


public var AudioCallBackFunc : ? (AudioFileInfo) -> Unit = None
@Interop[ArkTS]
public func setListener(fn: (AudioFileInfo) -> Unit ): Unit {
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

public var Stringfunc :? (String) -> Unit = None
@Interop[ArkTS]
public func initial(fn: (String) -> Unit) : Unit {
    Stringfunc = fn
}

public func arkgetString_1(){
    if( let Some(fn) <- Stringfunc ) {
        fn
    } else {
        ()
    }
}
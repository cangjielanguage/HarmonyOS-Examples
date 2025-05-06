// 仓颉语言版本
import { HiLog } from '@ohos.hilog'

class Logger {
    let tag: String
    let domain: Int = 0xFF00
    
    init(_ tag: String) {
        self.tag = tag
    }
    
    func debug(_ msg: String) {
        HiLog.debug(domain, tag, msg)
    }
    
    func error(_ msg: String) {
        HiLog.error(domain, tag, msg)
    }
}

// 单例实例
let logger = Logger("WebPDFViewer")
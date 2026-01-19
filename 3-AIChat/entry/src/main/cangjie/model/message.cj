/**
 * Created on 2026/1/13
 */
package ohos_app_cangjie_entry.model

import ohos.resource.*
import ohos.arkui.state_macro_manage.*

public enum Who {
    You | Me
    public prop icon: AppResource {
        get() {
            match(this) {
                case Me => @r(app.media.me)
                case You => @r(app.media.you)
            }
        }
    }
}

public class Message {
    public Message(
        public let content: String,
        public let who: Who,
        public let time: String
    ) {}
}
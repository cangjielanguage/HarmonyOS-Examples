/**
 * Created on 2024/8/26
 */
package ohos_app_cangjie_entry.chat

public enum Role <: ToString {
    I | AI | System
    public func toString() {
        match (this) {
            case I => 'user'
            case AI => 'assistant'
            case System => 'system'
        }
    }
}

public struct Message {
    public Message(
        public let role: Role,
        public let content: String
    ) { }
}

public struct Chat {
    public Chat(
        public let id: Int64,
        public let time: String,
        public let msgs: Array<Message>
    ) { }
}
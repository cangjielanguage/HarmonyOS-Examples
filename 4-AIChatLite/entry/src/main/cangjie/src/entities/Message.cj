/**
 * Created on 2024/10/24
 */
package ohos_app_cangjie_entry.entities

public enum Who {
    You | Me
}

public class Message {
    public Message(
        public let content: String,
        public let who: Who,
        public let time: String
    ) {}
}
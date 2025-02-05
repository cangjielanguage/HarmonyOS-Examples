
package ohos_app_cangjie_entry
import std.time.*
import std.io.*
import net.http.*
import net.tls.*
import encoding.json.*

// 示例自带的密钥可能失效
const API_KEY = 'sk-ujrvulmnsdiolckgtjklhqbwbkfudgeglrkxxbzljagbtrnk'
const API_URL = 'https://api.siliconflow.cn/v1/chat/completions'
const LLM_MODEL = 'deepseek-ai/DeepSeek-V2.5'
extend Client {
    func send(input: String, stream!: Bool = false) {
        let info = """
        {
            "model": "${LLM_MODEL}",
            "messages": [${input}],
            "stream": ${stream}
        }"""
        let request = HttpRequestBuilder()
            .url(API_URL)
            .header('Authorization', 'Bearer ${API_KEY}')
            .header('Content-Type', 'application/json')
            .header('Accept', if (stream) { 'text/event-stream' } else { 'application/json' })
            .body(info)
            .post()
            .build()
        this.send(request)
    }

    func parse(text: String, stream!: Bool = false) {
        let json = JsonValue.fromStr(text).asObject()
        let choices = json.getFields()['choices'].asArray()
        // 流式和非流式情况下，这个字段名称不同
        let key = if (stream) { 'delta' } else { 'message' }
        let message = choices[0].asObject().getFields()[key].asObject()
        let content = message.getFields()['content'].asString().getValue()
        return content
    }

    public func chat(input: String) {
        let response = send(input)
        StringReader(response.body).readToEnd() |> parse
    }

    public func streamChat(input: String, task: (String) -> Unit) {
        let response = send(input, stream: true)
        let buffer = Array<Byte>(1024 * 8, item: 0)
        var length = 0
        do {
            length = response.body.read(buffer)
            let text = String.fromUtf8(buffer[..length])
            const INDEX = 6
            for (line in text.split('\n', removeEmpty: true)) {
                if (line.size > INDEX && line[INDEX] == b'{') {
                    let json = line[INDEX..line.size]
                    parse(json, stream: true) |> task
                }
            }
        } while (length != 0)
    }
}
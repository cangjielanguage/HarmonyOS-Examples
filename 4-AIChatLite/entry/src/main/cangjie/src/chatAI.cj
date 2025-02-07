
package ohos_app_cangjie_entry
import std.io.*
import net.http.*
import net.tls.*
import encoding.json.*

// 本示例演示访问 DeepSeek 大模型，可前往以下网址申请 API Key
// https://platform.deepseek.com/api_keys
const DEEPSEEK_API_KEY = 'sk-00ec69e9df0e49389215c2b37063f67a' // 示例自带的密钥可能失效

extend Client {
    public func chat(question: String) {
        let info = """
        {
            "model": "deepseek-chat",
            "messages": [
                {"role": "system", "content": "你是我的全能助手，你的名字叫仓宝"},
                {"role": "user", "content": "${question}"}
            ],
            "stream": false
        }
        """
        let request = HttpRequestBuilder()
            .url('https://api.deepseek.com/chat/completions')
            .header('Authorization', 'Bearer ${DEEPSEEK_API_KEY}')
            .header('Content-Type', 'application/json')
            .body(info)
            .post()
            .build()
        let response = this.send(request)
        let text = StringReader(response.body).readToEnd()
        return parse(text) + '\n---------------------------'
    }
}

func parse(text: String) {
    let json = JsonValue.fromStr(text).asObject()
    let choices = json.getFields()['choices'].asArray()
    let message = choices[0].asObject().getFields()['message'].asObject()
    let content = message.getFields()['content'].asString().getValue()
    return content
}


/**
 * Created on 2025/4/29
 */
package ohos_app_cangjie_entry.utils

import std.io.StringReader
import std.time.Duration
import encoding.json.*
import net.http.*
import net.tls.*


public enum Role <: ToString {
    I | AI
    public func toString() {
        match (this) {
            case I => 'user'
            case AI => 'assistant'
        }
    }
}

public class ModelChat {
    let client: Client
    let history = StringBuilder()

    public ModelChat(let url!: String, let key!: String, var model!: String,
        let context!: Bool = false) {
        var config = TlsClientConfig()
        config.verifyMode = TrustAll
        client = ClientBuilder()
            .tlsConfig(config)
            .readTimeout(Duration.Max)     // AI 服务响应有时候比较慢，这里设置为无限等待
            .build()
    }

    func encode(role: Role, content: String) {
        '{"role":"${role}","content":${JsonString(content)}}'
    }

    func record(role: Role, message: String) {
        if (context) {
            history.append(encode(role, message) + ',')
        }
    }


    func send(input: String, stream!: Bool = true) {
        let message = encode(I, input)
        let content = """
        {
            "model":"${model}",
            "messages":[
                {"role": "system", "content": "请你记住你是我的全能助手，你的名字叫仓宝,但是不要每次回答都强调一遍，而且回答我的消息需要口语化"},
                ${history}
                ${message}
            ],
            "stream":${stream}
        }
        """
        record(I, input)
        let request = HttpRequestBuilder()
            .url(url)
            .header('Authorization', 'Bearer ${key}')
            .header('Content-Type', 'application/json')
            .header('Accept', if (stream) { 'text/event-stream' } else { 'application/json' })
            .body(content)
            .post()
            .build()
        client.send(request)
    }

    func parse(text: String) {
        let json = JsonValue.fromStr(text).asObject()
        let choices = json.getFields()['choices'].asArray()
        let delta = choices[0].asObject().getFields()['delta'].asObject()
        let content = delta.getFields()['content'].asString().getValue()
        return content
    }

    public func chat(input: String, task: (String) -> Bool) {

        const INDEX = 6
        let buffer = Array<Byte>(1024 * 8, item: 0)
        let response = send(input)
        var length = response.body.read(buffer)

        while (length != 0) {
            let text = String.fromUtf8(buffer[..length])
            for (line in text.split('\n', removeEmpty: true)) {
                if (line.size > INDEX && line[INDEX] == b'{') {
                    let json = line[INDEX..line.size]
                    let slice = parse(json)
                    if (!slice.isEmpty()) {
                        if (!task(slice)) {
                            return
                        }
                    }
                }
            }
            length = response.body.read(buffer)
        }
    }

}
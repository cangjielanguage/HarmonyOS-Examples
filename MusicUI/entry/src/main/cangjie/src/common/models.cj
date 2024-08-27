/**
 * Created on 2024/8/24
 */
package ohos_app_cangjie_entry.common

internal import ohos.base.*

public class MusicListToolBarModel { // 音乐封面工具Model
    private var _icon: CJResource // 图标资源
    private var _content: String // 解释
    public init(icon: CJResource, content: String) {
        this._icon = icon
        this._content = content
    }

    public func getIcon(): CJResource {
        return this._icon
    }

    public func getContent(): String {
        return this._content
    }
}

public class SongModel { // 歌曲Model
    private var _title: String // 歌曲名
    private var _content: String // 专辑名
    public init(title: String, content: String) {
        this._title = title
        this._content = content
    }

    public func getTitle(): String {
        return this._title
    }

    public func getContent(): String {
        return this._content
    }
}

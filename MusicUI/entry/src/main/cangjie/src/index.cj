package ohos_app_cangjie_entry

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.common.*

@Entry
@Component
class MyView {
    @State
    var deviceType: String = AppStorage.get<String>("deviceType").getOrThrow() // 从全局变量中获取存放的设备类型参数
    @State
    var value: Float64 = 0.0

    func build() {
        Column() {
            Head(deviceType: this.deviceType)
            Content()
            PlayerBar(value: this.value)
        }.width(100.percent).height(100.percent).expandSafeArea().backgroundColor(@r(app.color.music_list_bg_color))
    }
}

@Component
class Head { // Demo中头部组件
    @Link
    var deviceType: String
    func build() {
        Row() {
            Text("我的歌单").fontSize(20.fp).fontWeight(FontWeight.Medium)
            Blank()
            Button() {
                Image(@r(app.media.dot_grid)).size(width: 24.vp, height: 24.vp)
            }.shape(ShapeType.Normal).backgroundColor(Color.TRANSPARENT).padding(5.vp).borderRadius(10.vp)
        }.width(100.percent).justifyContent(FlexAlign.Center).padding(10.vp).height(7.percent)
    }
}

@Component
class PlayListCover { // Demo中音乐封面组件
    private let MUSIC_LIST_TOOL_BAR: Array<MusicListToolBarModel> = [MusicListToolBarModel(@r(app.media.heart), "999+"),
        MusicListToolBarModel(@r(app.media.ellipsis_message), "评论"), MusicListToolBarModel(@r(app.media.star), "收藏"),
        MusicListToolBarModel(@r(app.media.trash), "删除")]
    @Link
    var deviceType: String

    func heightChange(_deviceType: String): Length { // 根据不同类型设备设定不同高度
        let height: Length = match (_deviceType) {
            case "xs" => 30.percent
            case "sm" => 30.percent
            case "md" => 100.percent
            case "lg" => 100.percent
            case _ => 100.percent
        }
        return height
    }

    func sizeChange(_deviceType: String): Length { // 根据不同类型设备设定不同音乐封面图片大小
        let size: Length = match (_deviceType) {
            case "xs" => 100.vp
            case "sm" => 100.vp
            case "md" => 200.vp
            case "lg" => 200.vp
            case _ => 200.vp
        }
        return size
    }

    func alignChange(_deviceType: String): HorizontalAlign { // 根据不同类型设备设定不同对齐方式
        let align: HorizontalAlign = match (_deviceType) {
            case "xs" => HorizontalAlign.Start
            case "sm" => HorizontalAlign.Start
            case "md" => HorizontalAlign.Center
            case "lg" => HorizontalAlign.Center
            case _ => HorizontalAlign.Center
        }
        return align
    }

    @Builder
    func musicToolBar(model: MusicListToolBarModel) {
        Column(5.vp) {
            Image(model.getIcon()).size(width: 24.vp, height: 24.vp).fillColor(Color.BLACK)
            Text(model.getContent()).fontSize(14.fp)
        }.layoutWeight(1)
    }

    func build() {
        Column() {
            GridRow() { // 默认分为12栅格
                GridCol() {
                    Image(@r(app.media.music_background)).size(
                        width: this.sizeChange(this.deviceType),
                        height: this.sizeChange(this.deviceType)
                    )
                }.span(GridColColumnOption(sm: 4, md: 12, lg: 12)) // sm类型设备占4个栅格，md类型设备占12个栅格，lg类型设备占12个栅格
                GridCol() {
                    Column(6.vp) {
                        Text("清明雨揽月的歌单").fontSize(22.fp).fontWeight(FontWeight.Medium)
                        Text("创建者很懒，什么都没有留下哦～").fontSize(14.fp)
                    }.width(100.percent).alignItems(this.alignChange(this.deviceType)).justifyContent(FlexAlign.Center).
                        height(this.sizeChange(this.deviceType))
                }.span(GridColColumnOption(sm: 8, md: 12, lg: 12)) // sm类型设备占8个栅格，md类型设备占12个栅格，lg类型设备占12个栅格
                GridCol() {
                    Row() {
                        ForEach(
                            this.MUSIC_LIST_TOOL_BAR,
                            {
                                item: MusicListToolBarModel, _: Int64 => this.musicToolBar(item)
                            }
                        )
                    }.offset(x: 0.vp, y: 5.vp)
                }.span(GridColColumnOption(sm: 12, md: 12, lg: 12)) // sm类型设备占12个栅格，md类型设备占12个栅格，lg类型设备占12个栅格
            }.width(100.percent).onBreakpointChange({ // 断点发生变化时回调
                bp: String => this.deviceType = bp
            })
        }.height(this.heightChange(this.deviceType)).justifyContent(FlexAlign.Center)
    }
}

@Component
class PlayerList { // Demo中音乐列表组件
    @Link
    var deviceType: String

    func heightChange(_deviceType: String): Length { // 根据不同类型设备设定不同高度
        let height: Length = match (_deviceType) {
            case "xs" => 70.percent
            case "sm" => 70.percent
            case "md" => 100.percent
            case "lg" => 100.percent
            case _ => 100.percent
        }
        return height
    }

    @Builder
    func musicItemBuilder(item: SongModel) {
        Row() {
            Column(5.vp) {
                Text(item.getTitle()).fontWeight(FontWeight.Normal).fontSize(16.fp)
                Row(5.vp) {
                    Text("vip").fontSize(12.fp).fontColor(Color.RED).borderColor(Color.RED).borderRadius(5.vp).padding(
                        1.vp).borderWidth(1.vp)
                    Text(item.getContent()).fontSize(12.fp).fontColor(@r(app.color.font_secondary))
                }
            }.alignItems(HorizontalAlign.Start)
            Button() {
                Image(@r(app.media.identify_song)).size(width: 22.vp, height: 22.vp)
            }.shape(ShapeType.Normal).borderRadius(10.vp).padding(5.vp).backgroundColor(Color.WHITE)
        }.width(100.percent).padding(10.vp).justifyContent(FlexAlign.SpaceBetween)
    }

    func build() {
        List() {
            ForEach(
                Constants.MUSIC_LIST,
                {
                    item: SongModel, _: Int64 => ListItem() {
                        this.musicItemBuilder(item)
                    }
                }
            )
        }.divider(strokeWidth: 0.5.vp, color: Color.GRAY).edgeEffect(EdgeEffect.Spring).height(100.percent).height(
            100.percent).scrollBar(BarState.Off).borderRadius(10.vp).height(this.heightChange(this.deviceType)).
            backgroundColor(@r(app.color.bg_primary))
    }
}

@Component
class Content { // Demo中最中间内容，包含音乐封面组件和音乐列表组件
    @State
    var deviceType: String = AppStorage.get<String>("deviceType").getOrThrow() // 从全局变量中获取存放的设备类型参数
    func build() {
        GridRow() { // 默认分为12栅格
            GridCol() {
                PlayListCover(deviceType: deviceType)
            }.span(GridColColumnOption(sm: 12, md: 6, lg: 4)) // sm类型设备占12个栅格，md类型设备占6个栅格，lg类型设备占4个栅格
            GridCol() {
                PlayerList(deviceType: deviceType)
            }.span(GridColColumnOption(sm: 12, md: 6, lg: 8)) // sm类型设备占12个栅格，md类型设备占6个栅格，lg类型设备占8个栅格
        }.width(100.percent).height(83.percent).onBreakpointChange({
            bp: String => this.deviceType = bp
        })
    }
}

@Component
class PlayerBar { // Demo中音乐播放器栏组件
    @Link
    var value: Float64
    private let PLAYER_BAR: Array<CJResource> = [@r(app.media.backward_end_fill),
        @r(app.media.pause_round_triangle_fill), @r(app.media.forward_end_fill)]
    func build() {
        Column() {
            Row(5.vp) {
                Text("0").fontSize(12.fp)
                Slider(min: 0.0, max: 180.0, step: 1.0, value: this.value).width(90.percent).onChange(
                    {
                    value: Float64, _: SliderChangeMode => this.value = value
                })
                Text("${Int64(this.value)}").fontSize(12.fp)
            }.width(90.percent)
            Row(15.vp) {
                ForEach(
                    this.PLAYER_BAR,
                    {
                        item: CJResource, _: Int64 => Button() {
                            Image(item).size(width: 32.vp, height: 32.vp)
                        }.backgroundColor(Color.TRANSPARENT).borderRadius(15.vp).shape(ShapeType.Normal).padding(5.vp)
                    }
                )
            }
        }.height(10.percent).width(100.percent).justifyContent(FlexAlign.Center)
    }
}

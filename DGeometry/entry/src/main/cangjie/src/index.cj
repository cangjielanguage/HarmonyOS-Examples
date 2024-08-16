package ohos_app_cangjie_entry

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
import ohos.state_macro_manage.*
import std.collection.*
import std.math.*

@Entry
@Component
class MyView {
    @State
    var index: ObservedArrayList<Int64> = ObservedArrayList<Int64>()
    var opX: Float64 = 0.0
    var opY: Float64 = 0.0
    @State
    var obj: Option<DPoint> = Option<DPoint>.None
    var tmpPoint: ArrayList<DPoint> = ArrayList<DPoint>()
    @State
    var current = 0
    @State
    var pointList: ObservedArrayList<DPoint> = ObservedArrayList<DPoint>()
    var circleList: ArrayList<DCircle> = ArrayList<DCircle>()
    func build() {
        Column {
            Row {
                Button("移动").onClick({event: ClickEvent => current = 0})
                Button("绘点").onClick({event: ClickEvent => current = 1})
                Button("绘圆").onClick({event: ClickEvent => current = 2})
                Button("双击清空").onClick(
                    {
                        event: ClickEvent =>
                        if (current == 3) {
                            pointList.clear()
                            circleList.clear()
                            index.clear()
                        }
                        current = 3
                    }
                )
            }.zIndex(10)
            Shape() {
                ForEach(
                    pointList,
                    {
                        p: DPoint, _: Int64 => if (p.rule == 0) {
                            Circle(width: 2.0 * pointRadius, height: 2.0 * pointRadius).offset(x: p.x - pointRadius,
                                y: p.y - pointRadius)
                        } else if (p.rule == 1) {
                            if (let Some(c) <- p.theCircle) {
                                // 这里必须明确使用p.theDeg，使用模式匹配定义Some(theta)无法更新
                                Circle(width: 2.0 * pointRadius, height: 2.0 * pointRadius).offset(
                                    x: c.center.x + c.r * cos(p.theDeg.getOrThrow()) - pointRadius,
                                    y: c.center.y + c.r * sin(p.theDeg.getOrThrow()) - pointRadius
                                ).fill(Color.BLUE)
                            }
                        } else if (p.rule == 2 && p.visible) {
                            if (let (Some(c1), Some(c2)) <- (p.c1, p.c2)) {
                                Circle(width: 2.0 * pointRadius, height: 2.0 * pointRadius).offset(
                                    x: p.x - pointRadius,
                                    y: p.y - pointRadius
                                ).fill(Color.GRAY)
                            }
                        }
                    }
                )
                ForEach(
                    // 临时解决方案, 放circleList有严重问题
                    index,
                    {
                        i: Int64, _: Int64 => if (i < circleList.size) {
                            Circle(width: 2.0 * circleList[i].r, height: 2.0 * circleList[i].r).offset(
                                x: circleList[i].center.x - circleList[i].r, y: circleList[i].center.y - circleList[i].r
                            ).fillOpacity(0.0).strokeWidth(2).stroke(Color.RED)
                        }
                    }
                )
            }.width(100.percent).height(100.percent).onTouch(
                // 动态更新
                {
                event: TouchEvent => if (current == 0) {
                    opX = event.touches[0].x
                    opY = event.touches[0].y
                    if (event.eventType.toString() == "Down") {
                        obj = getPoint((opX, opY), pointList)
                    } else if (event.eventType.toString() == "Move") {
                        if (let Some(p) <- obj) {
                            if (p.rule == 0) {
                                // 自由点直接更新坐标
                                p.x = opX
                                p.y = opY
                                // 更新依附点
                                for (f in p.follower) {
                                    if (f.rule == 1) {
                                        if (let Some(c) <- f.theCircle) {
                                            f.x = c.center.x + c.r * cos(f.theDeg.getOrThrow())
                                            f.y = c.center.y + c.r * sin(f.theDeg.getOrThrow())
                                        }
                                    } else if (f.rule == 2) {
                                        // 在无交点时自动隐藏 f
                                        try {
                                            f.x = intersection(f.c1.getOrThrow(), f.c2.getOrThrow())[f.pos].x
                                            f.y = intersection(f.c1.getOrThrow(), f.c2.getOrThrow())[f.pos].y
                                            f.visible = true
                                        } catch (e: Exception) {
                                            f.visible = false
                                        }
                                    }
                                }
                            } else if (p.rule == 1) {
                                if (let Some(c) <- p.theCircle) {
                                    p.theDeg = atan2(opX - c.center.x, opY - c.center.y)
                                    p.x = c.center.x + c.r * cos(p.theDeg.getOrThrow())
                                    p.y = c.center.y + c.r * sin(p.theDeg.getOrThrow())
                                }
                            }
                        }
                    }
                }
            }).onClick(
                // 添加几何对象
                {
                event: ClickEvent => if (current == 1) {
                    opX = event.x
                    opY = event.y
                    if (let Some(obj) <- getPoint((opX, opY), pointList)) {
                    } else if (let Some(c) <- getCircle((opX, opY), circleList)) {
                        // 点击位置在圆上
                        if (let Some((c1, c2)) <- get2Circle((opX, opY), circleList)) {
                            // 两圆交点
                            let i = intersection(c1, c2)
                            let x0 = i[0].x
                            let y0 = i[0].y
                            let x1 = i[1].x
                            let y1 = i[1].y
                            var pos = 0
                            if ((x1 - opX) ** 2 + (y1 - opY) ** 2 < (x0 - opX) ** 2 + (y0 - opY) ** 2) {
                                pos = 1
                            }
                            let newPoint = DPoint(x: i[pos].x, y: i[pos].y)
                            newPoint.pos = pos
                            newPoint.rule = 2
                            newPoint.c1 = c1
                            newPoint.c2 = c2
                            c1.center.follower.append(newPoint)
                            c2.center.follower.append(newPoint)
                            c1.p.follower.append(newPoint)
                            c2.p.follower.append(newPoint)
                            pointList.append(newPoint)
                        } else {
                            // 吸附在圆上
                            let theta = atan2(opX - c.center.x, opY - c.center.y)
                            let newPoint = DPoint(x: c.center.x + c.r * cos(theta), y: c.center.y + c.r * sin(theta))
                            newPoint.rule = 1
                            newPoint.theDeg = theta
                            newPoint.theCircle = c
                            pointList.append(newPoint)
                            c.center.follower.append(newPoint)
                            c.p.follower.append(newPoint)
                        }
                    } else {
                        // 自由点
                        pointList.append(DPoint(x: opX, y: opY))
                    }
                } else if (current == 2) {
                    // 获取两个点构造圆
                    opX = event.x
                    opY = event.y
                    if (let Some(obj) <- getPoint((opX, opY), pointList)) {
                        tmpPoint.append(obj)
                    }
                    if (tmpPoint.size == 2) {
                        circleList.append(DCircle(center: tmpPoint[0], p: tmpPoint[1]))
                        index.append(index.size)
                        tmpPoint.clear()
                    }
                }
            })
        }.width(100.percent).height(100.percent)
    }
}

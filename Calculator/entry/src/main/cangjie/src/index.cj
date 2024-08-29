package ohos_app_cangjie_entry

import std.collection.*
import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import cj_res_entry.app
import std.unicode.*

@Entry
@Component
class MyView {
    private let mainTextSize: Int64 = 48
    private let subTextSize: Int64 = 24
    @State
    var items: ArrayList<KeyBoardItem> = ArrayList()
    @State
    var gridRowsTemplate: String = ""
    @State
    var gridColumnsTemplate: String = ""
    @State
    var expressionText: String = "0"
    @State
    var resultText: String = "0"
    @State
    var expressionTextSize: Int64 = mainTextSize
    @State
    var resultTextSize: Int64 = subTextSize

    private let caculator = CaculatorTool()

    public func aboutToAppear(): Unit {
        preparePortrait()
        caculator.clear()
    }

    func build() {
        RelativeContainer {
            Column() {
                Text(expressionText)
                    .fontWeight(FontWeight.Bold)
                    .animationStart(animateTextSize)
                    .fontSize(expressionTextSize)
                    .animationEnd()
                Text(resultText)
                    .fontWeight(FontWeight.Bold)
                    .animationStart(animateTextSize)
                    .fontSize(resultTextSize)
                    .animationEnd()
            }.alignItems(HorizontalAlign.End).width(100.percent).id("lay_result").padding(16)
                .alignRules(AlignRuleOption(bottom: VerticalAnchor("lay_keyboard", VerticalAlign.Top)))
            Grid() {
                ForEach(items,itemGeneratorFunc: {item: KeyBoardItem, index: Int =>
                    GridItem() {
                        Button(item.entity.text)
                            .shape(ShapeType.Normal).stateEffect(true).borderRadius(8)
                            .width(100.percent).height(100.percent)
                            .onClick({e => onEntityClick(item.entity)})
                            .fontWeight(FontWeight.Medium).fontColor(item.textColor).fontSize(24)
                            .backgroundColor(item.bgColor)
                        }
                    }
                )
            }.id("lay_keyboard")
                .rowsTemplate(this.gridRowsTemplate)
                .columnsTemplate(this.gridColumnsTemplate)
                .columnsGap(8).rowsGap(8)
                .padding(16)
                .width(100.percent)
                .height(50.percent)
                .alignRules(AlignRuleOption(bottom: VerticalAnchor("__container__", VerticalAlign.Bottom),))
        }.height(100.percent).width(100.percent)
    }

    //竖屏布局
    private func preparePortrait() {
        //(     )       ←       ÷
        //7     8       9       ×
        //4     5       6       -
        //1     2       3       +
        //0     .       AC      =
        items = ArrayList(
            KeyBoardItem(Keyboard.LeftBrackets), KeyBoardItem(Keyboard.RightBrackets),
            KeyBoardItem(Keyboard.Pop), KeyBoardItem(Keyboard.Divide), KeyBoardItem(Keyboard.Seven),
            KeyBoardItem(Keyboard.Eight), KeyBoardItem(Keyboard.Nine), KeyBoardItem(Keyboard.Multiply),
            KeyBoardItem(Keyboard.Four), KeyBoardItem(Keyboard.Five), KeyBoardItem(Keyboard.Six),
            KeyBoardItem(Keyboard.Reduce), KeyBoardItem(Keyboard.One), KeyBoardItem(Keyboard.Two),
            KeyBoardItem(Keyboard.Three), KeyBoardItem(Keyboard.Plus), KeyBoardItem(Keyboard.Zero),
            KeyBoardItem(Keyboard.Dot), KeyBoardItem(Keyboard.Clear), KeyBoardItem(Keyboard.Calculating)
        )
        gridColumnsTemplate = "1fr 1fr 1fr 1fr"
        gridRowsTemplate = "1fr 1fr 1fr 1fr 1fr"
    }

    //横屏布局
    private func prepareLandscape() {
    }

    let animateTextSize = AnimateParam(
        duration: 100,
        curve: Curve.Linear
    )

    private func onEntityClick(entity: Entity): Unit {
        match {
            case entity is CalculateEntity => onPush((entity as CalculateEntity).getOrThrow())
            case entity is PopEntity => onPop()
            case entity is ClearEntity => onClear()
            case entity is CalculatingEntity => onCalculate()
            case _ => ()
        }
    }

    private func onPush(entity: CalculateEntity) {
        updateExpression(caculator.push(entity))
        doCalculate(true)
        inCalculating()
    }

    private func onPop() {
        updateExpression(caculator.pop())
        doCalculate(true)
        inCalculating()
    }

    private func onClear() {
        updateExpression("")
        updateResult("")
        caculator.clearAll()
        inCalculating()
    }

    private func onCalculate() {
        updateExpression(caculator.getExpression())
        doCalculate(false)
        caculator.clear()
        afterCalculated()
    }

    private func doCalculate(ignoreError: Bool) {
        let r = try {
            if (ignoreError) {
                caculator.calculating().getOrDefault({=> CalculateFloatEntity.Zero}).value
            } else {
                caculator.calculating().getOrThrow().value
            }
        } catch (e: Exception) {
            "Error"
        }
        updateResult(r)
    }

    private func inCalculating() {
        expressionTextSize = mainTextSize
        resultTextSize = subTextSize
    }

    private func afterCalculated() {
        expressionTextSize = subTextSize
        resultTextSize = mainTextSize
    }

    private func updateExpression(text: String) {
        expressionText = if (text.isEmpty()) {
            "0"
        } else {
            text
        }
    }

    private func updateResult(text: String) {
        resultText = if (text.isEmpty()) {
            "0"
        } else {
            text
        }
    }
}

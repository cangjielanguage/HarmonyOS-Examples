/**
 * Created on 029 2024/8/29
 */
package ohos_app_cangjie_entry

import std.collection.*
import std.convert.*
import std.regex.*
import std.format.*

class CaculatorTool {
    private let list = ArrayList<CalculateEntity>()
    private var expression: String = ""
    private var lastResult: CalculateFloatEntity = CalculateFloatEntity.Zero

    func getExpression(): String {
        expression
    }

    func push(entity: CalculateEntity): String {
        autoComplete(entity)
        list.append(entity)
        updateExpression()
        return getExpression()
    }

    func push(entitys: ArrayList<CalculateEntity>): String {
        if (!entitys.isEmpty()) {
            autoComplete(entitys[0])
            list.appendAll(entitys)
            updateExpression()
        }
        return getExpression()
    }

    private func autoComplete(entity: CalculateEntity) {
        if (list.size < 1 && entity is CalculateOperatorEntity) {
            if (entity.value != Keyboard.LeftBrackets.value && entity.value != Keyboard.RightBrackets.value) {
                push(split(lastResult.value))
            }
        }
    }

    func split(expressionString: String): ArrayList<CalculateEntity> {
        let l = ArrayList<CalculateEntity>()
        let expression = expressionString.toRuneArray()
        for (c in expression) {
            match {
                case c == Caculator.LeftBracketsChar || c == Caculator.RightBracketsChar || c == Caculator.DotChar ||
                    c == Caculator.PlusChar || c == Caculator.ReduceChar || c == Caculator.MultiplyChar || c == Caculator.
                    DivideChar => l.append(CalculateOperatorEntity(c))
                case c.isAsciiNumber() => l.append(CalculateNumberEntity(Int.parse(c.toString())))
                case _ => ()
            }
        }
        return l
    }

    func pop(): String {
        if (list.size > 0) {
            list.remove(list.size - 1)
            updateExpression()
        }
        return getExpression()
    }

    func calculating(): Option<CalculateFloatEntity> {
        if (list.isEmpty()) {
            lastResult = CalculateFloatEntity.Zero
            return lastResult
        }
        try {
            let f = evaluateExpression(getExpression())
            lastResult = CalculateFloatEntity(f)
            return lastResult
        } catch (e: Exception) {
            lastResult = CalculateFloatEntity.Zero
            return Option.None
        }
    }

    func clear(): String {
        list.clear()
        expression = ""
        return getExpression()
    }

    func clearAll() {
        clear()
        lastResult = CalculateFloatEntity.Zero
        return getExpression()
    }

    private func updateExpression(): String {
        var s: String = ""
        for (item in list) {
            s += item.text
        }
        expression = s
        return expression
    }

    private func evaluateExpression(expressionString: String): Float64 {
        let values = ArrayList<Float64>()
        let operators = ArrayList<Rune>()

        func precedence(op: Rune): Int {
            return match (op) {
                case r'+' | r'-' => 1
                case r'*' | r'×' | r'/' | r'÷' => 2
                case _ => 0
            }
        }

        func applyOperation(op: Rune) {
            if (values.size < 2) {
                throw ExpressionException("Incorrect Expression")
            }
            let right = values.remove(values.size - 1)
            let left = values.remove(values.size - 1)
            match (op) {
                case r'+' => values.append(left + right)
                case r'-' => values.append(left - right)
                case r'*' | r'×' => values.append(left * right)
                case r'/' | r'÷' => if (right == 0.0) {
                    throw ExpressionException("Divide By Zero Error")
                } else {
                    values.append(left / right)
                }
                case _ => ()
            }
        }

        var i = 0
        var openBrackets = 0

        let expression = expressionString.toRuneArray()

        while (i < expression.size) {
            match {
                case expression[i].isAsciiWhiteSpace() => i++
                case expression[i].isAsciiNumber() =>
                    var num = 0.0
                    while (i < expression.size && (expression[i].isAsciiNumber() || expression[i] == Caculator.DotChar)) {
                        if (expression[i] == Caculator.DotChar) {
                            i++
                            var decimalPlace = 0.1
                            while (i < expression.size && expression[i].isAsciiNumber()) {
                                num += Float64.parse(expression[i].toString()) * decimalPlace
                                decimalPlace *= 0.1
                                i++
                            }
                        } else {
                            num = num * 10.0 + Float64.parse(expression[i].toString())
                            i++
                        }
                    }
                    values.append(num)

                case expression[i] == Caculator.LeftBracketsChar =>
                    operators.append(expression[i])
                    openBrackets++
                    i++

                case expression[i] == Caculator.RightBracketsChar =>
                    if (openBrackets == 0) {
                        throw ExpressionException("Expression Error")
                    }
                    while (operators.size > 0 && operators[operators.size - 1] != Caculator.LeftBracketsChar) {
                        applyOperation(operators.remove(operators.size - 1))
                    }
                    operators.remove(operators.size - 1) // 移除 '('
                    openBrackets--
                    i++

                case _ =>
                    while (operators.size > 0 && precedence(operators[operators.size - 1]) >= precedence(expression[i])) {
                        applyOperation(operators.remove(operators.size - 1))
                    }
                    operators.append(expression[i])
                    i++
            }
        }

        while (operators.size > 0) {
            applyOperation(operators.remove(operators.size - 1))
        }

        if (openBrackets > 0) {
            throw ExpressionException("Expression Error")
        }
        if (values.size != 1) {
            throw ExpressionException("Expression Error")
        }

        return values[0]
    }
}

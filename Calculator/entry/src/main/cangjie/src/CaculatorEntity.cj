/**
 * Created on 028 2024/8/28
 */
package ohos_app_cangjie_entry

import std.collection.*
import std.convert.*
import std.regex.*
import std.format.*

class ExpressionException <: Exception {
    init(message: String) {
        super(message)
    }
}

abstract sealed class Entity {
    //用于界面显示
    public open prop text: String
}

abstract sealed class CalculateEntity <: Entity {
    //用于计算
    public open prop value: String
}

abstract sealed class CalculateCharEntity <: CalculateEntity {
    private let mValue: String
    private let mText: String

    init(c: Rune) {
        this(c.toString())
    }

    init(c: Rune, text: String) {
        this(c.toString(), text)
    }

    init(value: String) {
        this(value, value)
    }

    init(value: String, text: String) {
        mValue = value
        mText = text
    }

    public prop value: String {
        get() {
            mValue
        }
    }

    public prop text: String {
        get() {
            mText
        }
    }
}

class CalculateNumberEntity <: CalculateCharEntity {
    init(value: Int) {
        super(value.toString())
    }
}

class CalculateFloatEntity <: CalculateCharEntity {
    init(value: Float64) {
        super(floatToString(value))
    }

    static let Zero: CalculateFloatEntity = CalculateFloatEntity(0.0)
}

class CalculateSymbolEntity <: CalculateCharEntity {
    init(value: Rune) {
        super(value)
    }

    init(value: Rune, text: String) {
        super(value, text)
    }
}

class CalculateOperatorEntity <: CalculateCharEntity {
    init(value: Rune) {
        super(value)
    }

    init(value: Rune, text: String) {
        super(value, text)
    }
}

open class OperationEntity <: Entity {
    private let mText: String

    init(text: String) {
        mText = text
    }

    public prop text: String {
        get() {
            mText
        }
    }
}

class PopEntity <: OperationEntity {
    init() {
        super("←")
    }
}

class CalculatingEntity <: OperationEntity {
    init() {
        super("=")
    }
}

class ClearEntity <: OperationEntity {
    init() {
        super("AC")
    }
}

class Caculator {
    static let LeftBracketsChar = r'('
    static let RightBracketsChar = r')'
    static let DotChar = r'.'

    static let PlusChar = r'+'
    static let ReduceChar = r'-'
    static let MultiplyChar = r'*'
    static let DivideChar = r'/'
}

class Keyboard {
    //NumberEntity
    static let Zero = CalculateNumberEntity(0)
    static let One = CalculateNumberEntity(1)
    static let Two = CalculateNumberEntity(2)
    static let Three = CalculateNumberEntity(3)
    static let Four = CalculateNumberEntity(4)
    static let Five = CalculateNumberEntity(5)
    static let Six = CalculateNumberEntity(6)
    static let Seven = CalculateNumberEntity(7)
    static let Eight = CalculateNumberEntity(8)
    static let Nine = CalculateNumberEntity(9)

    static let Dot = CalculateSymbolEntity(Caculator.DotChar)

    static let Plus = CalculateOperatorEntity(Caculator.PlusChar, "+")
    static let Reduce = CalculateOperatorEntity(Caculator.ReduceChar, "-")
    static let Multiply = CalculateOperatorEntity(Caculator.MultiplyChar, "×")
    static let Divide = CalculateOperatorEntity(Caculator.DivideChar, "÷")

    static let LeftBrackets = CalculateOperatorEntity(Caculator.LeftBracketsChar)
    static let RightBrackets = CalculateOperatorEntity(Caculator.RightBracketsChar)

    static let Calculating = CalculatingEntity()
    static let Pop = PopEntity()
    static let Clear = ClearEntity()
}

private func floatToString(f: Float64) {
    let result = f.toString()
    //return f.format("g")
    //let r = Matcher(Regex("\\.(\\d*[1-9])0+$"), Matcher(Regex("\\.0+$"), result).replaceAll("")).replaceAll(".\$1")
    if (!result.contains('.')) {
        return result
    }
    let array = result.split('.')
    if (array.size != 2) {
        return result
    }
    let part1 = array[0]
    let part2 = array[1]
    var length = part2.size
    var trimPart2 = part2
    do {
        length = trimPart2.size
        trimPart2 = trimPart2.trimRight("0")
    } while (trimPart2.size != length)
    if (trimPart2.isEmpty()) {
        return part1
    } else {
        return "${part1}.${trimPart2}"
    }
}

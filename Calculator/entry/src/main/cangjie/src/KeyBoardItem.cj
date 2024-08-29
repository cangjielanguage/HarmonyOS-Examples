/**
 * Created on 029 2024/8/29
 */
package ohos_app_cangjie_entry

import ohos.base.*

class KeyBoardItem {
    public let entity: Entity
    private var _bgColor: Color = Color(0xFFFFFF)
    private var _textColor: Color = Color(0xFFFFFF)

    public prop bgColor: Color {
        get() {
            _bgColor
        }
    }

    public prop textColor: Color {
        get() {
            _textColor
        }
    }

    init(entity: Entity) {
        this(entity, Option.None)
    }

    init(entity: Entity, bgColor: ?Color) {
        this(entity, Option.None, Option.None)
    }

    init(entity: Entity, bgColor: ?Color, textColor: ?Color) {
        this.entity = entity
        this._bgColor = bgColor.getOrDefault(
            {
            => match {
                case entity is CalculatingEntity => Color(0xFF4281F4)
                case _ => Color(0xFFF5F5F5)
            }
        })

        this._textColor = textColor.getOrDefault(
            {
            => match {
                case entity is CalculatingEntity => Color(0xFFFFFF)
                case entity is CalculateOperatorEntity => Color(0xFF4281F4)
                case entity is OperationEntity => Color(0xFF4281F4)
                case _ => Color(0xFF2B2929)
            }
        })
    }
}

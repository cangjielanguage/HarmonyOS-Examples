/**
 * Created on 2026/1/19
 */
package ohos_app_cangjie_entry.constants

import ohos.base.Color

public class AreaInfo {
    public let str: String
    public let fillColor: Color
    public let strokeColor: Color

    init(t: SEAT_TYPE) {
        this(t.toString(), StyleConstants.FILL_COLOR[t], StyleConstants.STROKE_COLOR[t])
    }

    init(str: String, fillColor: Color, strokeColor: Color) {
        this.str = str
        this.fillColor = fillColor
        this.strokeColor = strokeColor
    }
}

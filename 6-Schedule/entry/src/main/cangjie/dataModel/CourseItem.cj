/**
 * Created on 2026/1/16
 */
package ohos_app_cangjie_entry.dataModel

import ohos.base.Color
import ohos.resource.AppResource

public class CourseItem{
    public var name: AppResource
    public var backColor: Color

    public init(name: AppResource, backgroundColor: Color){
        this.name = name
        this.backColor = backgroundColor
    }
}
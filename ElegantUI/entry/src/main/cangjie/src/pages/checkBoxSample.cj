package ohos_app_cangjie_entry.pages

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos.router.*
import ohos_app_cangjie_entry.components.*
import ohos_app_cangjie_entry.components.playground.font.*
import ohos_app_cangjie_entry.components.playground.button.*
import ohos_app_cangjie_entry.utils.*
import ohos_app_cangjie_entry.components.playground.checkbox.*
import ohos_app_cangjie_entry.components.playground.utils.*

@Entry
@Component
class CheckboxView {

    @State var selected: Bool = false

    @State var selectedColor: UInt32 = COLOR_BLUE

    @State var shape: CheckBoxShape = CheckBoxShape.CIRCLE

    func build() {
        Scroll() {
            Column(SECTION_EXTERNAL_SPACE) {
                PageTitle(content: "Checkbox")

                PageDescription(content: "CheckBox呈现多选框")

                Column(SECTION_INTERNAL_SPACE) {
                    SectionTitle(content: "Playground")

                    Column() {
                        Row() {
                            Checkbox().select(selected)
                                .selectedColor(selectedColor)
                                .shape(shape)
                                .onChange({
                                    e: Bool => this.selected = e
                                })

                            Text("${selected}")
                        }.alignItems(VerticalAlign.Center)
                    }.codeCard().playgroundCard()


                    Scroll() {
                         Column(BAR_OUTER_GRID_SIZE) {
                            ColorBand(
                                color: selectedColor,
                                title: 'SelectedColor'
                            )

                            CheckboxShapeBar(checkboxShape: shape)
                         }
                    }.scrollable(ScrollDirection.Vertical)
                    .height(300)
                    .padding(bottom: 50)
                }.section()
            }.pageContainer()
        }
    }
}
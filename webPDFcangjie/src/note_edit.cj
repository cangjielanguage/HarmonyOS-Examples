package webPDFcangjie;

import ui.Widgets;
import ui.Navigator;
import ui.Toast;

@Entry
struct NoteEdit {
    @State content: String = "";
    @State path: String = "";

    func onReceiveParams(params: Map<String, String>) {
        this.path = params["path"];
        this.content = loadNoteDecompressed(this.path) ?? "";
    }

    build() -> Widget {
        return Column {
            TextArea {
                text: this.content,
                onTextChanged: (text) => { this.content = text; }
            }.height(400),
            
            Button {
                text: "保存",
                onClick: () => {
                    if saveNoteCompressed(this.path, this.content) {
                        Toast.show("保存成功！", 2000);
                    }
                }
            }
        };
    }
}
package webPDFcangjie;

import ui.Widgets;
import ui.Navigator;

@Entry
struct NoteList {
    @State notes: Array<String> = [];

    func onMount() {
        var dir = "./notes";
        var files = File.list(dir).filter { it.endsWith(".note") };
        this.notes = files;
    }

    build() -> Widget {
        return Column {
            Text {
                text: "我的笔记",
                fontSize: 24
            },
            
            ListView {
                items: this.notes,
                itemBuilder: (note) => Button {
                    text: note,
                    onClick: () => {
                        Navigator.push("note_edit", { "path": "./notes/${note}" });
                    }
                }
            },
            
            Button {
                text: "+ 新建笔记",
                onClick: () => {
                    var newName = "note_${Date.now()}.note";
                    if saveNoteCompressed("./notes/${newName}", "") {
                        this.notes.append(newName);
                    }
                }
            }
        };
    }
}
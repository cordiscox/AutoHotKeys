#Requires AutoHotkey v2.0
; ============== CommandPalette.ahk ==============

class CommandPalette {
    static Commands := []       ; [{name, desc, fn}]
    static TargetHwnd := 0      ; ventana a la que mandaremos SendInput

    static Add(name, desc, fn) {
        this.Commands.Push({name:name, desc:desc, fn:fn})
    }
    static Clear() {
        this.Commands := []
    }

    static Open() {
        ; guardar a qué ventana queremos enviar luego los comandos
        CommandPalette.TargetHwnd := WinExist("A")

        g := Gui("+AlwaysOnTop +ToolWindow", "Comandos")
        g.SetFont("s10")
        g.Add("Text",, "Buscar:")
        ed := g.Add("Edit", "w440 vFilter")
        lv := g.Add("ListView", "w440 h300 vList", ["Comando", "Descripción"])
        g.Add("Button", "Default", "Ejecutar").OnEvent("Click", (*) => runSelected())
        g.OnEvent("Close", (*) => g.Destroy())
        g.OnEvent("Escape", (*) => g.Destroy())

        ; cargar todos
        for c in CommandPalette.Commands
            lv.Add("", c.name, c.desc)

        ; eventos
        ed.OnEvent("Change", (*) => filter(ed.Value))
        lv.OnEvent("DoubleClick", (*) => runSelected())

        g.Show()
        ed.Focus()
        if (lv.GetCount())
            lv.Modify(1, "Select Focus")

        filter(q) {
            lv.Delete()
            q := StrLower(q)
            for c in CommandPalette.Commands {
                hay := StrLower(c.name " " c.desc)
                if (q = "" || InStr(hay, q))
                    lv.Add("", c.name, c.desc)
            }
            if (lv.GetCount())
                lv.Modify(1, "Select Focus")
        }

        runSelected() {
            row := lv.GetNext()
            if !row
                return
            name := lv.GetText(row, 1)

            ; CERRAMOS la paleta y reactivamos la ventana objetivo
            target := CommandPalette.TargetHwnd
            g.Destroy()
            if target {
                WinActivate(target)
                Sleep(60) ; pequeño respiro para que recupere foco
            }

            ; ejecutar el comando asociado
            for c in CommandPalette.Commands {
                if (c.name = name) {
                    try {
                        c.fn()   ; debe ser lambda/func que haga SendInput(...)
                    } catch as e {
                        MsgBox("Error ejecutando '" name "':`n" e.Message, "CommandPalette", "Icon!")
                    }
                    break
                }
            }
        }
    }
}
; ============ fin CommandPalette.ahk ============

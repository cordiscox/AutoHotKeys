#Requires AutoHotkey v2.0
; ============ paths_menu.ahk ============

#Include %A_ScriptDir%\modules\paths_catalog.ahk

GetPathsMenu() {
    cat := GetPathsCatalog()
    m := Menu()                     
    BuildPathsMenuRecursive(m, cat) 
    return m
}

BuildPathsMenuRecursive(mnu, node) {
    for lbl, val in node {
        if (Type(val) = "Map") {
            subm := Menu()                      
            BuildPathsMenuRecursive(subm, val)  
            mnu.Add(lbl, subm)
        } else {
            mnu.Add(lbl "    " val, ChoosePath.Bind(val))
        }
    }
}

ChoosePath(path, *) {
    ; Shift = editar con nano; normal = cd
    if GetKeyState("Shift", "P") {
        Send('sudo nano "' path '"{Enter}')
    } else {
        Send('cd "' path '"{Enter}')
    }
}

ShowPathsMenu() {
    static pathsMenu := ""
    if !IsObject(pathsMenu) {
        pathsMenu := GetPathsMenu()  
    }
    pathsMenu.Show()                 
}

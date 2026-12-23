#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent
CoordMode "Mouse", "Screen"
SendMode "Input"
SetKeyDelay -1, -1
SetMouseDelay -1
SetDefaultMouseSpeed 0

; Personal Macro v0.2 — records keyboard, mouse buttons and pointer movement.
global gEvents := []
global gRecordHeld := Map()
global gPlaybackHeld := Map()
global gActivationHeld := Map()
global gRecording := false
global gPlaying := false
global gCaptureTarget := ""
global gRecordStart := 0
global gPlaybackStart := 0
global gPlaybackIndex := 1
global gSpeed := 1
global gRepeatCount := 1
global gRepeatInfinite := false
global gRepeatRemaining := 1
global gPaused := false
global gPauseStart := 0
global gRepeatEdit := 0
global gInfiniteCheck := 0
global gLibraryGui := 0
global gMacroList := 0
global gMacroNameEdit := 0
global gMacroDir := A_AppData "\PersonalMacro\Macros"
global gLastMouseX := -1
global gLastMouseY := -1
global gLastMouseTick := 0
global gRecordHotkey := {kind:"key", vk:0x7B, sc:0x058, name:"F12"}
global gPlayHotkey := {kind:"key", vk:0x7A, sc:0x057, name:"F11"}
global gPauseHotkey := {kind:"key", vk:0x79, sc:0x044, name:"F10"}
global gKeyHook := 0
global gMouseHook := 0
global gKeyCallback := 0
global gMouseCallback := 0
global gOptionsGui := 0
global gOptionsTarget := ""
global gSpeedSlider := 0
global gSpeedLabel := 0
gSliderDragging := false

global gGui := Gui("+AlwaysOnTop -MaximizeBox -Theme", "Personal Macro")
gGui.BackColor := "FFFFFF"
gGui.SetFont("s9 c111111", "Segoe UI")
gGui.AddGroupBox("x10 y10 w96 h92")
gGui.AddGroupBox("x110 y10 w96 h92")
global gRecordOptionsButton := gGui.AddButton("x12 y12 w92 h24", "OPTIONS")
global gPlayOptionsButton := gGui.AddButton("x112 y12 w92 h24", "OPTIONS")
global gRecordButton := gGui.AddButton("x12 y36 w92 h64", "● REC")
global gPlayButton := gGui.AddButton("x112 y36 w92 h64", "▶ PLAY")
gRecordOptionsButton.OnEvent("Click", (*) => ShowOptions("record"))
gPlayOptionsButton.OnEvent("Click", (*) => ShowOptions("play"))
gRecordButton.OnEvent("Click", ToggleRecord)
gPlayButton.OnEvent("Click", TogglePlayback)
global gLibraryButton := gGui.AddButton("x12 y106 w92 h28", "MACROS")
global gPauseButton := gGui.AddButton("x112 y106 w92 h28", "Ⅱ PAUSE")
gLibraryButton.OnEvent("Click", (*) => ShowMacroLibrary())
gPauseButton.OnEvent("Click", TogglePause)
global gStatus := gGui.AddText("x12 y138 w192 h18 Center c008040", "READY")
global gInfo := gGui.AddText("x12 y158 w192 h16 Center c111111", "0 events")
gGui.OnEvent("Close", HandleMainClose)
OnMessage(0x201, SpeedSliderMouseDown)
OnMessage(0x200, SpeedSliderMouseMove)
OnMessage(0x202, SpeedSliderMouseUp)
gGui.Show("w216 h184")

gKeyCallback := CallbackCreate(KeyboardProc, "Fast", 3)
gMouseCallback := CallbackCreate(MouseProc, "Fast", 3)
hModule := DllCall("GetModuleHandle", "Ptr", 0, "Ptr")
gKeyHook := DllCall("SetWindowsHookEx", "Int", 13, "Ptr", gKeyCallback, "Ptr", hModule, "UInt", 0, "Ptr")
gMouseHook := DllCall("SetWindowsHookEx", "Int", 14, "Ptr", gMouseCallback, "Ptr", hModule, "UInt", 0, "Ptr")
OnExit(Cleanup)
if !gKeyHook || !gMouseHook {
    SetStatus("Input hook failed. Restart the app.", "FF0000")
    MsgBox("Could not install the keyboard and mouse hooks. The app will now close.", "Personal Macro", "Iconx")
    ExitApp()
}

ShowMacroLibrary() {
    global gLibraryGui, gMacroList, gMacroDir, gGui, gMacroNameEdit
    try gLibraryGui.Destroy()
    DirCreate(gMacroDir)
    gLibraryGui := Gui("+Owner" gGui.Hwnd " +AlwaysOnTop -MaximizeBox -Theme", "Macros")
    gLibraryGui.BackColor := "FFFFFF"
    gLibraryGui.SetFont("s9 c111111", "Segoe UI")
    gLibraryGui.AddText("x10 y8 w280 h18", "Macro name")
    gMacroNameEdit := gLibraryGui.AddEdit("x10 y28 w280 h24", "")
    gLibraryGui.AddText("x10 y57 w280 h18", "Saved macros — select one to load, play or rename")
    gMacroList := gLibraryGui.AddListBox("x10 y78 w280 h150")
    Loop Files, gMacroDir "\*.pmacro", "F" {
        macroName := RegExReplace(A_LoopFileName, "\.pmacro$")
        gMacroList.Add([macroName])
    }
    gMacroList.OnEvent("Change", MacroSelectionChanged)
    saveBtn := gLibraryGui.AddButton("x10 y236 w136 h28", "SAVE / CREATE")
    loadBtn := gLibraryGui.AddButton("x154 y236 w66 h28", "LOAD")
    playBtn := gLibraryGui.AddButton("x224 y236 w66 h28", "PLAY")
    renameBtn := gLibraryGui.AddButton("x10 y270 w88 h28", "RENAME")
    deleteBtn := gLibraryGui.AddButton("x106 y270 w88 h28", "DELETE")
    refreshBtn := gLibraryGui.AddButton("x202 y270 w88 h28", "REFRESH")
    saveBtn.OnEvent("Click", SaveCurrentMacro)
    loadBtn.OnEvent("Click", LoadSelectedMacro)
    playBtn.OnEvent("Click", PlaySelectedMacro)
    renameBtn.OnEvent("Click", RenameSelectedMacro)
    deleteBtn.OnEvent("Click", DeleteSelectedMacro)
    refreshBtn.OnEvent("Click", (*) => ShowMacroLibrary())
    gLibraryGui.Show("w300 h308")
}

MacroSelectionChanged(ctrl, *) {
    global gMacroNameEdit
    if (ctrl.Value && IsObject(gMacroNameEdit))
        gMacroNameEdit.Value := ctrl.Text
}


SelectedMacroPath() {
    global gMacroList, gMacroDir
    if !IsObject(gMacroList) || !gMacroList.Value
        return ""
    return gMacroDir "\" gMacroList.Text ".pmacro"
}

SaveCurrentMacro(*) {
    global gEvents, gRecording, gMacroDir, gMacroNameEdit
    if gRecording
        StopRecording()
    if !gEvents.Length {
        MsgBox("There is no recording to save yet.", "Personal Macro", "Icon!")
        return
    }
    if !IsObject(gMacroNameEdit) {
        MsgBox("Open the Macros tab and enter a name first.", "Personal Macro", "Icon!")
        return
    }
    name := Trim(gMacroNameEdit.Value)
    name := RegExReplace(name, '[<>:"/\\|?*]', "_")
    name := Trim(name, " .")
    if (name = "") {
        MsgBox("Enter a macro name in the field above the list.", "Personal Macro", "Icon!")
        return
    }
    DirCreate(gMacroDir)
    path := gMacroDir "\\" name ".pmacro"
    data := "PERSONALMACRO1" Chr(10)
    for ev in gEvents {
        if (ev.type = "move")
            data .= ev.t "|" ev.type "|" ev.x "|" ev.y "|||||" Chr(10)
        else {
            kind := ev.key.kind
            vk := kind = "key" ? ev.key.vk : 0
            sc := kind = "key" ? ev.key.sc : 0
            keyName := kind = "mouse" ? ev.key.name : ""
            data .= ev.t "|" ev.type "|||" (ev.down ? 1 : 0) "|" kind "|" vk "|" sc "|" keyName Chr(10)
        }
    }
    try {
        if FileExist(path)
            FileDelete(path)
        FileAppend(data, path, "UTF-8")
        SetStatus("SAVED: " name, "008040")
        ShowMacroLibrary()
    } catch as err {
        MsgBox("Could not save macro." Chr(10) err.Message, "Personal Macro", "Iconx")
    }
}

RenameSelectedMacro(*) {
    global gMacroNameEdit, gMacroDir
    oldPath := SelectedMacroPath()
    if (oldPath = "" || !IsObject(gMacroNameEdit))
        return
    newName := Trim(gMacroNameEdit.Value)
    newName := RegExReplace(newName, '[<>:"/\\|?*]', "_")
    newName := Trim(newName, " .")
    if (newName = "") {
        MsgBox("Enter a valid name.", "Personal Macro", "Icon!")
        return
    }
    newPath := gMacroDir "\\" newName ".pmacro"
    if (StrLower(oldPath) = StrLower(newPath))
        return
    if FileExist(newPath) {
        MsgBox("A macro with this name already exists.", "Personal Macro", "Icon!")
        return
    }
    try {
        FileMove(oldPath, newPath)
        ShowMacroLibrary()
        SetStatus("RENAMED: " newName, "008040")
    } catch as err {
        MsgBox("Could not rename macro." Chr(10) err.Message, "Personal Macro", "Iconx")
    }
}


LoadMacroFromPath(path) {
    global gEvents
    if !FileExist(path)
        return false
    try raw := FileRead(path, "UTF-8")
    catch
        return false
    lines := StrSplit(raw, Chr(10), Chr(13))
    if (lines.Length < 2 || lines[1] != "PERSONALMACRO1")
        return false
    events := []
    Loop lines.Length - 1 {
        line := lines[A_Index + 1]
        if (line = "")
            continue
        p := StrSplit(line, "|")
        if (p.Length < 9)
            return false
        t := Integer(p[1])
        type := p[2]
        if (type = "move") {
            events.Push({t:t, type:"move", x:Integer(p[3]), y:Integer(p[4])})
        } else if (type = "key" || type = "mouse") {
            down := p[5] = "1"
            kind := p[6]
            if (kind = "mouse")
                key := {kind:"mouse", name:p[9]}
            else
                key := {kind:"key", vk:Integer(p[7]), sc:Integer(p[8]), name:""}
            events.Push({t:t, type:type, key:key, down:down})
        } else
            return false
    }
    gEvents := events
    UpdateInfo()
    return true
}

LoadSelectedMacro(*) {
    path := SelectedMacroPath()
    if (path = "") {
        MsgBox("Select a macro first.", "Personal Macro", "Icon!")
        return false
    }
    if LoadMacroFromPath(path) {
        SetStatus("LOADED: " gMacroList.Text, "008040")
        return true
    }
    MsgBox("This macro file is damaged or has an unsupported format.", "Personal Macro", "Iconx")
    return false
}

PlaySelectedMacro(*) {
    if LoadSelectedMacro()
        StartPlayback()
}

DeleteSelectedMacro(*) {
    path := SelectedMacroPath()
    if (path = "") {
        MsgBox("Select a macro first.", "Personal Macro", "Icon!")
        return
    }
    if (MsgBox("Delete this saved macro permanently?", "Delete macro", "YesNo Icon!") = "Yes") {
        try FileDelete(path)
        ShowMacroLibrary()
    }
}

ShowOptions(which) {
    global gRecordHotkey, gPlayHotkey, gPauseHotkey, gSpeed, gOptionsGui, gGui, gOptionsTarget
    gOptionsTarget := which
    ResetSpeedSliderState()
    try gOptionsGui.Destroy()
    title := which = "record" ? "Record options" : "Play options"
    gOptionsGui := Gui("+Owner" gGui.Hwnd " +AlwaysOnTop -MaximizeBox -Theme", title)
    gOptionsGui.BackColor := "FFFFFF"
    gOptionsGui.SetFont("s9 c111111", "Segoe UI")
    gOptionsGui.AddGroupBox("x8 y8 w204 h60")
    key := which = "record" ? gRecordHotkey : gPlayHotkey
    global gOptionsKeyLabel
    gOptionsKeyLabel := gOptionsGui.AddText("x12 y12 w104 h20", KeyLabel(key))
    change := gOptionsGui.AddButton("x120 y34 w86 h28", "CHANGE")
    change.OnEvent("Click", (*) => BeginCapture(which))
    if (which = "play") {
        gOptionsGui.AddGroupBox("x8 y72 w204 h64")
        gOptionsGui.AddText("x12 y78 w100 h20", "Playback speed")
        global gSpeedSlider, gSpeedLabel
        gSpeedSlider := gOptionsGui.AddSlider("x12 y100 w150 h28 Range1-100 ToolTip", gSpeed)
        gSpeedLabel := gOptionsGui.AddText("x168 y103 w40 h22", "x" gSpeed)
        gSpeedSlider.OnEvent("Change", (ctrl, *) => SetPlaybackSpeed(ctrl, gSpeedLabel))
        gOptionsGui.AddGroupBox("x8 y142 w204 h76")
        gOptionsGui.AddText("x12 y150 w75 h20", "Repeat count")
        global gRepeatEdit, gInfiniteCheck, gRepeatCount, gRepeatInfinite
        gRepeatEdit := gOptionsGui.AddEdit("x92 y148 w42 h22 Number", gRepeatCount)
        gInfiniteCheck := gOptionsGui.AddCheckBox("x140 y149 w66 h22", "Infinite")
        gInfiniteCheck.Value := gRepeatInfinite
        gOptionsGui.AddText("x12 y180 w190 h18", "Infinite repeats until STOP.")
        gOptionsGui.AddGroupBox("x8 y224 w204 h60")
        gOptionsGui.AddText("x12 y230 w100 h20", "Pause hotkey")
        global gPauseKeyLabel
        gPauseKeyLabel := gOptionsGui.AddText("x12 y254 w104 h20", KeyLabel(gPauseHotkey))
        pauseChange := gOptionsGui.AddButton("x120 y248 w86 h28", "CHANGE")
        pauseChange.OnEvent("Click", (*) => BeginCapture("pause"))
        gOptionsGui.OnEvent("Close", ClosePlayOptions)
    }
    gOptionsGui.Show(which = "play" ? "w220 h294" : "w220 h76")
}

SetPlaybackSpeed(ctrl, label) {
    global gSpeed
    gSpeed := ctrl.Value
    label.Value := "x" gSpeed
}

SpeedSliderMouseDown(wParam, lParam, msg, hwnd) {
    global gSpeedSlider, gSliderDragging
    if !IsObject(gSpeedSlider)
        return
    try sliderHwnd := gSpeedSlider.Hwnd
    catch
        return
    if (hwnd != sliderHwnd)
        return
    gSliderDragging := true
    DllCall("SetCapture", "Ptr", hwnd, "Ptr")
    UpdateSpeedFromSliderX(lParam)
    return 1
}

SpeedSliderMouseMove(wParam, lParam, msg, hwnd) {
    global gSpeedSlider, gSliderDragging
    if !gSliderDragging || !IsObject(gSpeedSlider)
        return
    try sliderHwnd := gSpeedSlider.Hwnd
    catch {
        ResetSpeedSliderState()
        return
    }
    UpdateSpeedFromSliderX(lParam)
    return 1
}

SpeedSliderMouseUp(wParam, lParam, msg, hwnd) {
    global gSliderDragging
    if !gSliderDragging
        return
    try UpdateSpeedFromSliderX(lParam)
    gSliderDragging := false
    DllCall("ReleaseCapture")
    return 1
}

ResetSpeedSliderState() {
    global gSpeedSlider, gSpeedLabel, gSliderDragging
    if gSliderDragging
        try DllCall("ReleaseCapture")
    gSliderDragging := false
    gSpeedSlider := 0
    gSpeedLabel := 0
}

UpdateSpeedFromSliderX(lParam) {
    global gSpeedSlider, gSpeedLabel
    if !IsObject(gSpeedSlider) || !IsObject(gSpeedLabel)
        return
    try {
        sliderHwnd := gSpeedSlider.Hwnd
        labelHwnd := gSpeedLabel.Hwnd
    } catch {
        ResetSpeedSliderState()
        return
    }
    x := lParam & 0xFFFF
    rect := Buffer(16, 0)
    DllCall("GetClientRect", "Ptr", gSpeedSlider.Hwnd, "Ptr", rect)
    width := NumGet(rect, 8, "Int")
    left := 8
    right := width - 8
    if (right <= left)
        return
    x := Max(left, Min(right, x))
    value := Round(1 + (x - left) * 99 / (right - left))
    try {
        gSpeedSlider.Value := value
        SetPlaybackSpeed(gSpeedSlider, gSpeedLabel)
    } catch {
        ResetSpeedSliderState()
    }
}

BeginCapture(which) {
    global gCaptureTarget, gStatus
    gCaptureTarget := which
    SetStatus("Press a key or mouse button...", "B07000")
}

KeyboardProc(nCode, wParam, lParam) {
    global gCaptureTarget, gRecordHotkey, gPlayHotkey, gPauseHotkey, gActivationHeld
    global gRecording, gRecordHeld, gEvents, gRecordStart, gKeyHook
    if (nCode >= 0) {
        vk := NumGet(lParam, 0, "UInt")
        sc := NumGet(lParam, 4, "UInt")
        flags := NumGet(lParam, 8, "UInt")
        isDown := (wParam = 0x0100 || wParam = 0x0104)
        isUp := (wParam = 0x0101 || wParam = 0x0105 || (flags & 0x80) != 0)
        key := {kind:"key", vk:vk, sc:sc, name:GetKeyName(Format("vk{:02X}sc{:03X}", vk, sc))}
        id := "K" vk ":" sc

        if isDown && gCaptureTarget != "" {
            SetActivation(gCaptureTarget, key)
            return CallNext(gKeyHook, nCode, wParam, lParam)
        }
        if isDown {
            if IsHotkey(key, gRecordHotkey) {
                if !gActivationHeld.Has("record") {
                    gActivationHeld["record"] := true
                    ToggleRecord()
                }
                return CallNext(gKeyHook, nCode, wParam, lParam)
            }
            if IsHotkey(key, gPlayHotkey) {
                if !gActivationHeld.Has("play") {
                    gActivationHeld["play"] := true
                    TogglePlayback()
                }
                return CallNext(gKeyHook, nCode, wParam, lParam)
            }
            if IsHotkey(key, gPauseHotkey) {
                if !gActivationHeld.Has("pause") {
                    gActivationHeld["pause"] := true
                    TogglePause()
                }
                return CallNext(gKeyHook, nCode, wParam, lParam)
            }
        }
        if isUp {
            if IsHotkey(key, gRecordHotkey) && gActivationHeld.Has("record")
                gActivationHeld.Delete("record")
            if IsHotkey(key, gPlayHotkey) && gActivationHeld.Has("play")
                gActivationHeld.Delete("play")
            if IsHotkey(key, gPauseHotkey) && gActivationHeld.Has("pause")
                gActivationHeld.Delete("pause")
        }
        if gRecording && !(IsHotkey(key, gRecordHotkey) || IsHotkey(key, gPlayHotkey) || IsHotkey(key, gPauseHotkey)) {
            if isDown && !gRecordHeld.Has(id) {
                gRecordHeld[id] := key
                gEvents.Push({t:A_TickCount-gRecordStart, type:"key", key:key, down:true})
            } else if isUp && gRecordHeld.Has(id) {
                gEvents.Push({t:A_TickCount-gRecordStart, type:"key", key:key, down:false})
                gRecordHeld.Delete(id)
            }
            UpdateInfo()
        }
    }
    return CallNext(gKeyHook, nCode, wParam, lParam)
}

MouseProc(nCode, wParam, lParam) {
    global gCaptureTarget, gRecordHotkey, gPlayHotkey, gPauseHotkey, gActivationHeld
    global gRecording, gRecordHeld, gEvents, gRecordStart, gMouseHook
    global gLastMouseX, gLastMouseY, gLastMouseTick
    if (nCode >= 0) {
        x := NumGet(lParam, 0, "Int")
        y := NumGet(lParam, 4, "Int")
        name := ""
        isDown := false
        isUp := false
        if (wParam = 0x201) {
            name := "LButton"
            isDown := true
        } else if (wParam = 0x202) {
            name := "LButton"
            isUp := true
        } else if (wParam = 0x204) {
            name := "RButton"
            isDown := true
        } else if (wParam = 0x205) {
            name := "RButton"
            isUp := true
        } else if (wParam = 0x207) {
            name := "MButton"
            isDown := true
        } else if (wParam = 0x208) {
            name := "MButton"
            isUp := true
        } else if (wParam = 0x20B) {
            mouseData := NumGet(lParam, 8, "UInt") >> 16
            name := mouseData = 1 ? "XButton1" : "XButton2"
            isDown := true
        } else if (wParam = 0x20C) {
            mouseData := NumGet(lParam, 8, "UInt") >> 16
            name := mouseData = 1 ? "XButton1" : "XButton2"
            isUp := true
        }

        if (name != "") {
            key := {kind:"mouse", name:name}
            id := "M" name
            if isDown && gCaptureTarget != "" {
                SetActivation(gCaptureTarget, key)
                return CallNext(gMouseHook, nCode, wParam, lParam)
            }
            if isDown {
                if IsHotkey(key, gRecordHotkey) {
                    if !gActivationHeld.Has("record") {
                        gActivationHeld["record"] := true
                        ToggleRecord()
                    }
                    return CallNext(gMouseHook, nCode, wParam, lParam)
                }
                if IsHotkey(key, gPlayHotkey) {
                    if !gActivationHeld.Has("play") {
                        gActivationHeld["play"] := true
                        TogglePlayback()
                    }
                    return CallNext(gMouseHook, nCode, wParam, lParam)
                }
                if IsHotkey(key, gPauseHotkey) {
                    if !gActivationHeld.Has("pause") {
                        gActivationHeld["pause"] := true
                        TogglePause()
                    }
                    return CallNext(gMouseHook, nCode, wParam, lParam)
                }
            }
            if isUp {
                if IsHotkey(key, gRecordHotkey) && gActivationHeld.Has("record")
                    gActivationHeld.Delete("record")
                if IsHotkey(key, gPlayHotkey) && gActivationHeld.Has("play")
                    gActivationHeld.Delete("play")
                if IsHotkey(key, gPauseHotkey) && gActivationHeld.Has("pause")
                    gActivationHeld.Delete("pause")
            }
            ; Ignore clicks on this app's own windows. Still record an UP if its DOWN
            ; was recorded outside the app, so held buttons always remain balanced.
            if gRecording && (!IsOwnWindowAt(x, y) || gRecordHeld.Has(id))
                && !(IsHotkey(key, gRecordHotkey) || IsHotkey(key, gPlayHotkey) || IsHotkey(key, gPauseHotkey)) {
                if isDown && !gRecordHeld.Has(id) {
                    gRecordHeld[id] := key
                    gEvents.Push({t:A_TickCount-gRecordStart, type:"mouse", key:key, down:true})
                } else if isUp && gRecordHeld.Has(id) {
                    gEvents.Push({t:A_TickCount-gRecordStart, type:"mouse", key:key, down:false})
                    gRecordHeld.Delete(id)
                }
                UpdateInfo()
            }
        } else if (wParam = 0x200 && gRecording) {
            now := A_TickCount
            if ((x != gLastMouseX || y != gLastMouseY) && (now - gLastMouseTick >= 8)) {
                gEvents.Push({t:now-gRecordStart, type:"move", x:x, y:y})
                gLastMouseX := x
                gLastMouseY := y
                gLastMouseTick := now
                UpdateInfo()
            }
        }
    }
    return CallNext(gMouseHook, nCode, wParam, lParam)
}

IsOwnWindowAt(x, y) {
    global gGui, gOptionsGui, gLibraryGui
    ; WindowFromPoint takes a POINT packed into a 64-bit value.
    point := ((y & 0xFFFFFFFF) << 32) | (x & 0xFFFFFFFF)
    hwnd := DllCall("WindowFromPoint", "Int64", point, "Ptr")
    if !hwnd
        return false
    root := DllCall("GetAncestor", "Ptr", hwnd, "UInt", 2, "Ptr")
    if (root = gGui.Hwnd)
        return true
    if IsObject(gOptionsGui) && root = gOptionsGui.Hwnd
        return true
    if IsObject(gLibraryGui) && root = gLibraryGui.Hwnd
        return true
    return false
}

SetActivation(which, candidate) {
    global gRecordHotkey, gPlayHotkey, gPauseHotkey, gCaptureTarget
    gCaptureTarget := ""
    if (which = "record")
        conflicts := IsHotkey(candidate, gPlayHotkey) || IsHotkey(candidate, gPauseHotkey)
    else if (which = "play")
        conflicts := IsHotkey(candidate, gRecordHotkey) || IsHotkey(candidate, gPauseHotkey)
    else
        conflicts := IsHotkey(candidate, gRecordHotkey) || IsHotkey(candidate, gPlayHotkey)
    if conflicts {
        SetStatus("Choose a different key.", "FF0000")
        return
    }
    if (which = "record")
        gRecordHotkey := candidate
    else if (which = "play")
        gPlayHotkey := candidate
    else
        gPauseHotkey := candidate
    UpdateHotkeyLabels()
    SetStatus("Hotkey: " KeyLabel(candidate), "008040")
}

IsHotkey(a, b) {
    if (a.kind != b.kind)
        return false
    return a.kind = "mouse" ? (a.name = b.name) : (a.sc && b.sc ? a.sc = b.sc : a.vk = b.vk)
}

KeyLabel(key) {
    return key.kind = "mouse" ? key.name : (key.name != "" ? key.name : Format("VK{:02X}/SC{:03X}", key.vk, key.sc))
}

UpdateHotkeyLabels() {
    global gRecordHotkey, gPlayHotkey, gPauseHotkey, gOptionsTarget, gOptionsKeyLabel, gPauseKeyLabel
    if IsSet(gOptionsKeyLabel) {
        key := gOptionsTarget = "record" ? gRecordHotkey : gPlayHotkey
        try gOptionsKeyLabel.Value := KeyLabel(key)
    }
    if IsSet(gPauseKeyLabel)
        try gPauseKeyLabel.Value := KeyLabel(gPauseHotkey)
}

ToggleRecord(*) {
    global gRecording, gPlaying, gEvents, gRecordHeld, gRecordStart
    global gRecordButton, gLastMouseX, gLastMouseY, gLastMouseTick
    if gRecording {
        StopRecording()
        return
    }
    if gPlaying
        StopPlayback()
    gEvents := []
    gRecordHeld := Map()
    gRecordStart := A_TickCount
    gLastMouseX := -1
    gLastMouseY := -1
    gLastMouseTick := 0
    gRecording := true
    gRecordButton.Text := "■ STOP"
    SetStatus("RECORDING", "CC2222")
    UpdateInfo()
}

StopRecording() {
    global gRecording, gRecordHeld, gEvents, gRecordStart, gRecordButton
    if !gRecording
        return
    now := A_TickCount - gRecordStart
    for id, key in gRecordHeld
        gEvents.Push({t:now, type:key.kind, key:key, down:false})
    gRecordHeld := Map()
    gRecording := false
    gRecordButton.Text := "● REC"
    SetStatus("SAVED IN MEMORY", "008040")
    UpdateInfo()
}

TogglePlayback(*) {
    global gPlaying
    if gPlaying
        StopPlayback()
    else
        StartPlayback()
}

StartPlayback() {
    global gRecording, gEvents, gPlaying, gPlaybackHeld, gPlaybackStart, gPlaybackIndex, gSpeed, gPlayButton
    global gRepeatCount, gRepeatInfinite, gRepeatRemaining, gPaused, gPauseButton, gRepeatEdit, gInfiniteCheck
    if gRecording
        StopRecording()
    if !gEvents.Length {
        SetStatus("NOTHING RECORDED", "B07000")
        return
    }
    if gPlaying
        StopPlayback()
    gRepeatRemaining := Max(1, gRepeatCount)
    gPlaybackHeld := Map()
    gPlaybackIndex := 1
    gPlaybackStart := A_TickCount
    gPaused := false
    gPauseButton.Text := "Ⅱ PAUSE"
    gPlaying := true
    gPlayButton.Text := "■ STOP"
    SetStatus("PLAYING x" gSpeed, "008040")
    SetTimer(PlaybackTick, 1)
}

PlaybackTick() {
    global gEvents, gPlaybackIndex, gPlaybackStart, gSpeed, gPlaybackHeld
    elapsed := A_TickCount - gPlaybackStart
    dueTime := elapsed * gSpeed
    pendingMove := 0

    while (gPlaybackIndex <= gEvents.Length) {
        ev := gEvents[gPlaybackIndex]
        ; Compare in recorded-time units to avoid division and keep x1..x100 consistent.
        if (ev.t > dueTime)
            break

        if (ev.type = "move") {
            ; At high speeds many pointer samples become due in one timer tick.
            ; Keep the newest one in a consecutive run instead of needlessly replaying
            ; every obsolete intermediate position.
            pendingMove := ev
        } else {
            if IsObject(pendingMove) {
                DllCall("SetCursorPos", "Int", pendingMove.x, "Int", pendingMove.y)
                pendingMove := 0
            }
            token := ev.type = "mouse" ? ev.key.name : Format("vk{:02X}sc{:03X}", ev.key.vk, ev.key.sc)
            id := ev.type = "mouse" ? "M" ev.key.name : "K" ev.key.vk ":" ev.key.sc
            try SendInput "{" token (ev.down ? " down}" : " up}")
            if ev.down
                gPlaybackHeld[id] := token
            else if gPlaybackHeld.Has(id)
                gPlaybackHeld.Delete(id)
        }
        gPlaybackIndex += 1
    }

    if IsObject(pendingMove)
        DllCall("SetCursorPos", "Int", pendingMove.x, "Int", pendingMove.y)
    if (gPlaybackIndex > gEvents.Length)
        CompletePlaybackCycle()
}

CompletePlaybackCycle() {
    global gPlaybackIndex, gPlaybackStart, gRepeatRemaining, gRepeatInfinite, gPlaybackHeld, gSpeed
    if gRepeatInfinite || gRepeatRemaining > 1 {
        if !gRepeatInfinite
            gRepeatRemaining -= 1
        for id, token in gPlaybackHeld
            try SendInput "{" token " up}"
        gPlaybackHeld := Map()
        gPlaybackIndex := 1
        gPlaybackStart := A_TickCount
        SetStatus("REPEAT " (gRepeatInfinite ? "∞" : gRepeatRemaining) "  x" gSpeed, "008040")
        return
    }
    StopPlayback()
}

TogglePause(*) {
    global gPlaying, gPaused, gPauseStart, gPlaybackStart, gPauseButton
    if !gPlaying
        return
    if !gPaused {
        SetTimer(PlaybackTick, 0)
        gPaused := true
        gPauseStart := A_TickCount
        gPauseButton.Text := "▶ RESUME"
        SetStatus("PAUSED", "B07000")
    } else {
        gPlaybackStart += A_TickCount - gPauseStart
        gPaused := false
        gPauseButton.Text := "Ⅱ PAUSE"
        SetStatus("PLAYING", "008040")
        SetTimer(PlaybackTick, 1)
    }
}

SavePlayOptions(*) {
    global gRepeatEdit, gInfiniteCheck, gRepeatCount, gRepeatInfinite
    if IsObject(gRepeatEdit) {
        try {
            n := Integer(gRepeatEdit.Value)
            if (n > 0)
                gRepeatCount := n
        }
        try gRepeatInfinite := gInfiniteCheck.Value
    }
}

ClosePlayOptions(*) {
    SavePlayOptions()
    ResetSpeedSliderState()
}

StopPlayback() {
    global gPlaying, gPlaybackHeld, gPlayButton, gPaused, gPauseButton
    SetTimer(PlaybackTick, 0)
    for id, token in gPlaybackHeld {
        try SendEvent "{" token " up}"
    }
    gPlaybackHeld := Map()
    gPlaying := false
    gPaused := false
    gPlayButton.Text := "▶ PLAY"
    gPauseButton.Text := "Ⅱ PAUSE"
    SetStatus("READY", "008040")
}

CallNext(hook, nCode, wParam, lParam) {
    return DllCall("CallNextHookEx", "Ptr", hook, "Int", nCode, "UPtr", wParam, "Ptr", lParam, "Ptr")
}

SetStatus(message, color := "008040") {
    global gStatus
    gStatus.Value := message
    gStatus.Opt("c" color)
}

UpdateInfo() {
    global gEvents, gInfo, gRecording
    gInfo.Value := gEvents.Length " events" (gRecording ? "  • REC" : "")
}

HandleMainClose(*) {
    ; Closing the main window must terminate the whole macro, not leave hooks running.
    ExitApp()
}

Cleanup(*) {
    global gKeyHook, gMouseHook, gKeyCallback, gMouseCallback, gPlaybackHeld
    try SetTimer(PlaybackTick, 0)
    for id, token in gPlaybackHeld {
        try SendEvent "{" token " up}"
    }
    if gKeyHook
        DllCall("UnhookWindowsHookEx", "Ptr", gKeyHook)
    if gMouseHook
        DllCall("UnhookWindowsHookEx", "Ptr", gMouseHook)
    if gKeyCallback
        CallbackFree(gKeyCallback)
    if gMouseCallback
        CallbackFree(gMouseCallback)
}

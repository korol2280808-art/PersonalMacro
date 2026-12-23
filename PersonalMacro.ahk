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
global gSettingsPath := A_AppData "\PersonalMacro\settings.ini"
global gClickerGui := 0
global gClickerCps := 30
global gClickerActive := false
global gClickerMacroPlayback := false
global gLoadedClickerMacro := 0
global gCreatorClickerMode := 0
global gCreatorClickerValue := 0
global gClickerRemainder := 0
global gClickerCpsEdit := 0
global gClickerCpsRadio := 0
global gClickerMainValueEdit := 0
global gClickerMainValueLabel := 0
global gClickerStartButton := 0
global gClickerStopButton := 0
global gClickerHotkey := {kind:"key", vk:0x78, sc:0x043, name:"F9"}
global gClickerHotkeyLabel := 0
global gClickerToggleButton := 0
global gClickerNextQpc := 0
global gClickerQpcFrequency := 0
global gClickerTimerResolution := false
global gClickerLastClickQpc := 0
global gClickerIntervalCount := 0
global gClickerIntervalSum := 0
global gClickerIntervalMin := 0
global gClickerIntervalMax := 0
global gClickerLateCount := 0
global gClickerMissedCount := 0
global gClickerDiagLabel := 0
global gClickerDiagStatusLabel := 0
global gClickerWorkerPid := 0
global gClickerWorkerProcess := 0
global gClickerWorkerStopEvent := 0
global gClickerWorkerReadyEvent := 0
global gClickerWorkerMapping := 0
global gClickerWorkerView := 0
global gClickerWorkerPath := ""
global gLastMouseX := -1
global gLastMouseY := -1
global gLastMouseTick := 0
global gPlaybackLastMouseX := ""
global gPlaybackLastMouseY := ""
global gPlaybackUseAbsolute := false
global gLastAbsRecordedX := ""
global gLastAbsRecordedY := ""
global gAbsStreamStarted := false
global gRecordStartX := 0
global gRecordStartY := 0
global gPlaybackHasStart := true
global gRawMouseX := 0
global gRawMouseY := 0
global gRawInputReady := false
global gRawMessageCount := 0
global gRawReadCount := 0
global gRawLastStage := "WAIT"
global gRawLastResult := 0
global gRawLastSize := 0
global gRawLastError := 0
global gRecordHotkey := {kind:"key", vk:0x7B, sc:0x058, name:"F12"}
global gPlayHotkey := {kind:"key", vk:0x7A, sc:0x057, name:"F11"}
global gPauseHotkey := {kind:"key", vk:0x79, sc:0x044, name:"F10"}
global gEmergencyStopHotkey := {kind:"key", vk:0x77, sc:0x042, name:"F8"}
global gKeyHook := 0
global gMouseHook := 0
global gKeyCallback := 0
global gMouseCallback := 0
global gOptionsGui := 0
global gOptionsTarget := ""
global gSpeedSlider := 0
global gSpeedLabel := 0
gSliderDragging := false

LoadSettings()

global gGui := Gui("+AlwaysOnTop -MaximizeBox -Theme", "Personal Macro")
gGui.BackColor := "FFFFFF"
gGui.SetFont("s9 c111111", "Segoe UI")
gGui.AddGroupBox("x10 y10 w206 h124")
gGui.AddGroupBox("x222 y10 w240 h224")
global gRecordOptionsButton := gGui.AddButton("x12 y12 w98 h24", "OPTIONS")
global gPlayOptionsButton := gGui.AddButton("x114 y12 w100 h24", "OPTIONS")
global gRecordButton := gGui.AddButton("x12 y38 w98 h62", "● REC")
global gPlayButton := gGui.AddButton("x114 y38 w100 h62", "▶ PLAY")
gRecordOptionsButton.OnEvent("Click", (*) => ShowOptions("record"))
gPlayOptionsButton.OnEvent("Click", (*) => ShowOptions("play"))
gRecordButton.OnEvent("Click", ToggleRecord)
gPlayButton.OnEvent("Click", TogglePlayback)
global gLibraryButton := gGui.AddButton("x12 y104 w98 h28", "MACROS")
global gPauseButton := gGui.AddButton("x114 y104 w100 h28", "Ⅱ PAUSE")
gLibraryButton.OnEvent("Click", (*) => ShowMacroLibrary())
gPauseButton.OnEvent("Click", TogglePause)

gGui.SetFont("s10 Bold c111111", "Segoe UI")
gGui.AddText("x234 y18 w182 h22", "AUTO CLICKER")
gGui.SetFont("s9 c111111", "Segoe UI")
gClickerMainValueLabel := gGui.AddText("x234 y80 w68 h18", "Clicks/sec")
gClickerMainValueEdit := gGui.AddEdit("x310 y76 w76 h26 Number", gClickerCps)
gClickerCpsEdit := gClickerMainValueEdit
gClickerToggleButton := gGui.AddButton("x234 y112 w184 h30", "▶ START")
gClickerToggleButton.OnEvent("Click", ToggleAutoClickerButton)
gGui.AddText("x234 y148 w210 h18 c666666", "Hotkey toggles clicker:")
gClickerHotkeyLabel := gGui.AddButton("x234 y170 w184 h28", "F9  •  CHANGE KEY")
gGui.SetFont("s8 c666666", "Segoe UI")
gClickerDiagLabel := gGui.AddText("x234 y200 w218 h15", "avg --  min --  max -- ms")
gClickerDiagStatusLabel := gGui.AddText("x234 y215 w218 h15", "late --  |  skip --")
gGui.SetFont("s9 c111111", "Segoe UI")
gClickerHotkeyLabel.OnEvent("Click", (*) => BeginHotkeyCapture("clicker"))

global gStatus := gGui.AddText("x12 y142 w202 h18 Center c008040", "READY")
global gInfo := gGui.AddText("x12 y162 w202 h16 Center c111111", "0 events")
global gRawDiag := gGui.AddText("x12 y180 w202 h16 Center c666666", "RAW: waiting")
global gSaveSettingsButton := gGui.AddButton("x12 y204 w98 h26", "SAVE SETTINGS")
global gResetSettingsButton := gGui.AddButton("x114 y204 w100 h26", "RESET")
gSaveSettingsButton.OnEvent("Click", SaveSettings)
gResetSettingsButton.OnEvent("Click", ResetSettings)
gGui.OnEvent("Close", HandleMainClose)
OnMessage(0x201, SpeedSliderMouseDown)
OnMessage(0x200, SpeedSliderMouseMove)
OnMessage(0x202, SpeedSliderMouseUp)
gGui.Show("w472 h244")
OnMessage(0x00FF, RawInputProc)
gRawInputReady := RegisterRawMouseInput()
if !gRawInputReady
    SetStatus("Raw mouse input unavailable.", "FF0000")

; Keep the original low-level keyboard hook as the primary key-event source.
; Mouse-hook failure must not disable WASD recording or skip cleanup registration.
gKeyCallback := CallbackCreate(KeyboardProc, "Fast", 3)
gMouseCallback := CallbackCreate(MouseProc, "Fast", 3)
hModule := DllCall("GetModuleHandle", "Ptr", 0, "Ptr")
gKeyHook := DllCall("SetWindowsHookEx", "Int", 13, "Ptr", gKeyCallback, "Ptr", hModule, "UInt", 0, "Ptr")
gMouseHook := DllCall("SetWindowsHookEx", "Int", 14, "Ptr", gMouseCallback, "Ptr", hModule, "UInt", 0, "Ptr")
OnExit(Cleanup)
if !gKeyHook {
    SetStatus("Keyboard hook failed — WASD cannot be recorded.", "FF0000")
} else if !gMouseHook {
    SetStatus("Keyboard ready; mouse buttons unavailable.", "B07000")
}


LoadSettings() {
    global gSettingsPath, gSpeed, gRepeatCount, gRepeatInfinite
    global gRecordHotkey, gPlayHotkey, gPauseHotkey, gEmergencyStopHotkey
    global gClickerCps, gClickerHotkey
    if !FileExist(gSettingsPath)
        return
    try {
        speed := Integer(IniRead(gSettingsPath, "Playback", "Speed", "1"))
        if (speed >= 1 && speed <= 100)
            gSpeed := speed
    }
    try {
        count := Integer(IniRead(gSettingsPath, "Playback", "RepeatCount", "1"))
        if (count >= 1)
            gRepeatCount := count
    }
    try gRepeatInfinite := Integer(IniRead(gSettingsPath, "Playback", "RepeatInfinite", "0")) != 0
    gRecordHotkey := ReadHotkeySetting("Record", gRecordHotkey)
    gPlayHotkey := ReadHotkeySetting("Play", gPlayHotkey)
    gPauseHotkey := ReadHotkeySetting("Pause", gPauseHotkey)
    gEmergencyStopHotkey := ReadHotkeySetting("Stop", gEmergencyStopHotkey)
    try {
        cps := Integer(IniRead(gSettingsPath, "AutoClicker", "CPS", "30"))
        if (cps >= 1 && cps <= 1000)
            gClickerCps := cps
    }
    gClickerHotkey := ReadHotkeySetting("Clicker", gClickerHotkey)
}

ReadHotkeySetting(prefix, fallback) {
    global gSettingsPath
    try {
        kind := IniRead(gSettingsPath, "Hotkeys", prefix "Kind", fallback.kind)
        vk := Integer(IniRead(gSettingsPath, "Hotkeys", prefix "VK", fallback.HasOwnProp("vk") ? fallback.vk : 0))
        sc := Integer(IniRead(gSettingsPath, "Hotkeys", prefix "SC", fallback.HasOwnProp("sc") ? fallback.sc : 0))
        name := IniRead(gSettingsPath, "Hotkeys", prefix "Name", fallback.name)
        if (kind = "mouse")
            return {kind:"mouse", name:name}
        if (kind = "key")
            return {kind:"key", vk:vk, sc:sc, name:name}
    }
    return fallback
}

SaveSettings(*) {
    global gSettingsPath, gSpeed, gRepeatCount, gRepeatInfinite
    global gRecordHotkey, gPlayHotkey, gPauseHotkey, gEmergencyStopHotkey
    global gClickerCps, gClickerHotkey
    SavePlayOptions()
    SplitPath(gSettingsPath, , &settingsDir)
    DirCreate(settingsDir)
    IniWrite(gSpeed, gSettingsPath, "Playback", "Speed")
    IniWrite(gRepeatCount, gSettingsPath, "Playback", "RepeatCount")
    IniWrite(gRepeatInfinite ? 1 : 0, gSettingsPath, "Playback", "RepeatInfinite")
    if !SyncAutoClickerSettingsFromUI() {
        SetStatus("INVALID CLICKER CPS — settings not saved", "FF0000")
        return
    }
    IniWrite(gClickerCps, gSettingsPath, "AutoClicker", "CPS")
    WriteHotkeySetting("Record", gRecordHotkey)
    WriteHotkeySetting("Play", gPlayHotkey)
    WriteHotkeySetting("Pause", gPauseHotkey)
    WriteHotkeySetting("Stop", gEmergencyStopHotkey)
    WriteHotkeySetting("Clicker", gClickerHotkey)
    SetStatus("SETTINGS SAVED", "008040")
}


SyncAutoClickerSettingsFromUI() {
    global gClickerMainValueEdit, gClickerCps
    if !IsObject(gClickerMainValueEdit)
        return false
    try {
        cps := Integer(gClickerMainValueEdit.Value)
    } catch {
        return false
    }
    if (cps < 1 || cps > 1000)
        return false
    gClickerCps := cps
    return true
}

WriteHotkeySetting(prefix, key) {
    global gSettingsPath
    IniWrite(key.kind, gSettingsPath, "Hotkeys", prefix "Kind")
    IniWrite(key.kind = "key" ? key.vk : 0, gSettingsPath, "Hotkeys", prefix "VK")
    IniWrite(key.kind = "key" ? key.sc : 0, gSettingsPath, "Hotkeys", prefix "SC")
    IniWrite(key.name, gSettingsPath, "Hotkeys", prefix "Name")
}

ResetSettings(*) {
    global gSpeed, gRepeatCount, gRepeatInfinite
    global gRecordHotkey, gPlayHotkey, gPauseHotkey, gEmergencyStopHotkey, gClickerHotkey, gOptionsGui, gOptionsTarget
    global gClickerCps
    global gSettingsPath
    if (MsgBox("Reset all settings to their defaults?", "Reset settings", "YesNo Icon?") != "Yes")
        return
    gSpeed := 1
    gRepeatCount := 1
    gRepeatInfinite := false
    gRecordHotkey := {kind:"key", vk:0x7B, sc:0x058, name:"F12"}
    gPlayHotkey := {kind:"key", vk:0x7A, sc:0x057, name:"F11"}
    gPauseHotkey := {kind:"key", vk:0x79, sc:0x044, name:"F10"}
    gEmergencyStopHotkey := {kind:"key", vk:0x77, sc:0x042, name:"F8"}
    gClickerHotkey := {kind:"key", vk:0x78, sc:0x043, name:"F9"}
    gClickerCps := 30
    try FileDelete(gSettingsPath)
    if IsObject(gOptionsGui) {
        target := gOptionsTarget
        try gOptionsGui.Destroy()
        gOptionsGui := 0
        if (target != "")
            ShowOptions(target)
    }
    UpdateHotkeyLabels()
    SetStatus("SETTINGS RESET", "008040")
}


ShowAutoClicker() {
    global gClickerGui, gGui, gClickerCps
    global gClickerCpsEdit
    global gClickerStartButton, gClickerStopButton
    if IsObject(gClickerGui) {
        try gClickerGui.Destroy()
    }
    gClickerGui := Gui("+Owner" gGui.Hwnd " +AlwaysOnTop -MaximizeBox -Theme", "Auto Clicker")
    gClickerGui.BackColor := "FFFFFF"
    gClickerGui.SetFont("s9 c111111", "Segoe UI")
    gClickerGui.AddText("x12 y12 w82 h20", "Clicks/sec")
    gClickerCpsEdit := gClickerGui.AddEdit("x12 y34 w82 h24 Number", gClickerCps)
    gClickerStartButton := gClickerGui.AddButton("x12 y98 w88 h30", "START")
    gClickerStopButton := gClickerGui.AddButton("x102 y98 w88 h30", "STOP")
    gClickerStartButton.OnEvent("Click", AutoClickStart)
    gClickerStopButton.OnEvent("Click", AutoClickStop)
    gClickerGui.OnEvent("Close", ClickerGuiClose)
    gClickerGui.Show("w202 h112")
}

ClickerGuiClose(*) {
    global gClickerGui
    gClickerGui := 0
}

BeginHotkeyCapture(which) {
    global gCaptureTarget
    gCaptureTarget := which
    ToolTip("Press a key or mouse button for the auto-clicker hotkey...")
}

ToggleAutoClickerButton(*) {
    global gClickerActive
    if gClickerActive
        AutoClickStop()
    else
        AutoClickStart()
}

ToggleAutoClickerHotkey() {
    ; Keep the low-level hook callback short; run worker startup/shutdown outside it.
    SetTimer(PerformAutoClickerHotkeyToggle, -1)
}

PerformAutoClickerHotkeyToggle() {
    global gClickerActive
    if gClickerActive
        AutoClickStop()
    else
        AutoClickStart()
}

AutoClickStart(*) {
    global gClickerCps, gClickerActive
    global gClickerMainValueEdit, gClickerRemainder, gGui
    global gOptionsGui, gLibraryGui, gCreatorGui
    if gClickerActive {
        AutoClickStop()
        return
    }
    try cps := Integer(gClickerMainValueEdit.Value)
    catch {
        MsgBox("Enter a valid CPS value.", "Auto Clicker", "Icon!")
        return
    }
    if (cps < 1 || cps > 1000) {
        MsgBox("CPS must be between 1 and 1000.", "Auto Clicker", "Icon!")
        return
    }
    gClickerCps := cps
    AutoClickActivate(false)
}

StartClickerMacro(mode, value) {
    global gClickerCps
    if (mode != "cps" || value < 1 || value > 1000)
        return
    gClickerCps := value
    AutoClickActivate(true)
}

AutoClickActivate(fromMacro := false) {
    global gClickerActive, gClickerRemainder, gGui, gOptionsGui, gLibraryGui, gCreatorGui, gClickerToggleButton
    global gClickerLastClickQpc, gClickerIntervalCount, gClickerIntervalSum
    global gClickerIntervalMin, gClickerIntervalMax, gClickerLateCount, gClickerMissedCount
    global gClickerMacroPlayback, gPlaying, gPlayButton, gPauseButton, gPaused
    if gClickerActive
        AutoClickStop()
    gClickerRemainder := 0
    gClickerLastClickQpc := 0
    gClickerIntervalCount := 0
    gClickerIntervalSum := 0
    gClickerIntervalMin := 0
    gClickerIntervalMax := 0
    gClickerLateCount := 0
    gClickerMissedCount := 0
    UpdateClickerDiagnostics()
    gClickerActive := true
    if IsObject(gClickerToggleButton)
        gClickerToggleButton.Text := "■ STOP"
    gClickerMacroPlayback := fromMacro
    if fromMacro {
        gPlaying := true
        gPaused := false
        gPlayButton.Text := "■ STOP"
        gPauseButton.Text := "Ⅱ PAUSE"
    }
    if IsObject(gOptionsGui)
        gOptionsGui.Hide()
    if IsObject(gLibraryGui)
        gLibraryGui.Hide()
    if IsObject(gCreatorGui)
        gCreatorGui.Hide()
    SetStatus("AUTO CLICKING — hotkey / STOP", "CC2222")
    if !StartClickerWorker() {
        AutoClickStop()
        SetStatus("CLICKER WORKER FAILED", "FF0000")
    }
}

UpdateClickerDiagnostics() {
    global gClickerQpcFrequency, gClickerIntervalCount, gClickerIntervalSum
    global gClickerIntervalMin, gClickerIntervalMax, gClickerLateCount, gClickerMissedCount
    global gClickerDiagLabel, gClickerDiagStatusLabel
    if !IsObject(gClickerDiagLabel)
        return
    if (!gClickerQpcFrequency || !gClickerIntervalCount) {
        gClickerDiagLabel.Value := "avg --  min --  max -- ms"
        if IsObject(gClickerDiagStatusLabel)
            gClickerDiagStatusLabel.Value := "late --  |  skip --"
        return
    }
    avgMs := gClickerIntervalSum * 1000 / gClickerQpcFrequency / gClickerIntervalCount
    minMs := gClickerIntervalMin * 1000 / gClickerQpcFrequency
    maxMs := gClickerIntervalMax * 1000 / gClickerQpcFrequency
    gClickerDiagLabel.Value := Format("avg {:.1f}  min {:.1f}  max {:.1f} ms",
        avgMs, minMs, maxMs)
    if IsObject(gClickerDiagStatusLabel)
        gClickerDiagStatusLabel.Value := Format("late {}  |  skip {}",
            gClickerLateCount, gClickerMissedCount)
}

StartClickerWorker() {
    global gClickerCps, gClickerQpcFrequency
    global gClickerWorkerPid, gClickerWorkerProcess, gClickerWorkerStopEvent
    global gClickerWorkerReadyEvent, gClickerWorkerMapping, gClickerWorkerView, gClickerWorkerPath
    if gClickerWorkerPid
        return false

    intervalMs := 1000 / Max(1, gClickerCps)
    if !gClickerQpcFrequency
        DllCall("QueryPerformanceFrequency", "Int64*", &gClickerQpcFrequency)

    suffix := DllCall("GetCurrentProcessId", "UInt") "_" A_TickCount "_" Random(1000, 9999)
    stopName := "Local\PMClickerStop_" suffix
    readyName := "Local\PMClickerReady_" suffix
    mapName := "Local\PMClickerStats_" suffix
    stopEvent := 0, readyEvent := 0, mapping := 0, view := 0, process := 0, pid := 0
    workerPath := A_Temp "\PMClickerWorker_" suffix ".ahk"

    workerCode := "
(
#Requires AutoHotkey v2.0
#SingleInstance Off
#NoTrayIcon
stopName := A_Args[1]
readyName := A_Args[2]
mapName := A_Args[3]
intervalMs := Max(1, Number(A_Args[4]))
parentPid := Integer(A_Args[5])
stopEvent := DllCall("OpenEventW", "UInt", 0x00100000, "Int", false, "Str", stopName, "Ptr")
readyEvent := DllCall("OpenEventW", "UInt", 0x0002, "Int", false, "Str", readyName, "Ptr")
mapping := DllCall("OpenFileMappingW", "UInt", 0xF001F, "Int", false, "Str", mapName, "Ptr")
parentProcess := DllCall("OpenProcess", "UInt", 0x00100000, "Int", false, "UInt", parentPid, "Ptr")
if (!stopEvent || !readyEvent || !mapping || !parentProcess)
    ExitApp()
view := DllCall("MapViewOfFile", "Ptr", mapping, "UInt", 0xF001F, "UInt", 0, "UInt", 0, "UPtr", 64, "Ptr")
if !view
    ExitApp()
DllCall("RtlZeroMemory", "Ptr", view, "UPtr", 64)
DllCall("winmm\timeBeginPeriod", "UInt", 1)
; Keep the worker below the GUI and normal input-processing priority.
DllCall("SetThreadPriority", "Ptr", DllCall("GetCurrentThread", "Ptr"), "Int", -1)
freq := 0
now := 0
try {
    DllCall("QueryPerformanceFrequency", "Int64*", &freq)
    periodTicks := Max(1, Round(intervalMs * freq / 1000))
    DllCall("QueryPerformanceCounter", "Int64*", &now)
    nextQpc := now
    chunkEnd := now + freq * 5
    NumPut("Int", 1, view, 56)
    DllCall("SetEvent", "Ptr", readyEvent)
    loop {
        if (DllCall("WaitForSingleObject", "Ptr", parentProcess, "UInt", 0, "UInt") = 0)
            break
        DllCall("QueryPerformanceCounter", "Int64*", &now)
        if (now < nextQpc) {
            waitMs := Max(1, Floor((nextQpc - now) * 1000 / freq))
            if (DllCall("WaitForSingleObject", "Ptr", stopEvent, "UInt", Min(waitMs, 50), "UInt") = 0)
                break
            continue
        }
        lateness := now - nextQpc
        count := NumGet(view, 0, "Int64")
        last := NumGet(view, 48, "Int64")
        if last {
            actual := now - last
            NumPut("Int64", NumGet(view, 8, "Int64") + actual, view, 8)
            NumPut("Int64", count + 1, view, 0)
            minTicks := NumGet(view, 16, "Int64")
            maxTicks := NumGet(view, 24, "Int64")
            if (!minTicks || actual < minTicks)
                NumPut("Int64", actual, view, 16)
            if (actual > maxTicks)
                NumPut("Int64", actual, view, 24)
        }
        if (lateness > freq * 0.002)
            NumPut("Int64", NumGet(view, 32, "Int64") + 1, view, 32)
        NumPut("Int64", now, view, 48)
        ; A stop request must win over a due click; never emit a click after STOP.
        if (DllCall("WaitForSingleObject", "Ptr", stopEvent, "UInt", 0, "UInt") = 0)
            break
        DllCall("mouse_event", "UInt", 0x0002, "UInt", 0, "UInt", 0, "UInt", 0, "UPtr", 0)
        DllCall("mouse_event", "UInt", 0x0004, "UInt", 0, "UInt", 0, "UInt", 0, "UPtr", 0)
        nextQpc += periodTicks
        if (nextQpc <= now) {
            skipped := Floor((now - nextQpc) / periodTicks) + 1
            NumPut("Int64", NumGet(view, 40, "Int64") + skipped, view, 40)
            nextQpc += skipped * periodTicks
        }
        if (now >= chunkEnd) {
            periodTicks := Max(1, Round(intervalMs * freq / 1000))
            chunkEnd += freq * 5
        }
    }
} finally {
    NumPut("Int", 0, view, 56)
    DllCall("winmm\timeEndPeriod", "UInt", 1)
    DllCall("UnmapViewOfFile", "Ptr", view)
    DllCall("CloseHandle", "Ptr", stopEvent)
    DllCall("CloseHandle", "Ptr", readyEvent)
    DllCall("CloseHandle", "Ptr", mapping)
    DllCall("CloseHandle", "Ptr", parentProcess)
}
ExitApp()
)"
    try {
        stopEvent := DllCall("CreateEventW", "Ptr", 0, "Int", true, "Int", false, "Str", stopName, "Ptr")
        readyEvent := DllCall("CreateEventW", "Ptr", 0, "Int", true, "Int", false, "Str", readyName, "Ptr")
        mapping := DllCall("CreateFileMappingW", "Ptr", -1, "Ptr", 0, "UInt", 4, "UInt", 0, "UInt", 64, "Str", mapName, "Ptr")
        if (!stopEvent || !readyEvent || !mapping)
            throw Error("Could not create worker IPC objects.")
        view := DllCall("MapViewOfFile", "Ptr", mapping, "UInt", 0xF001F, "UInt", 0, "UInt", 0, "UPtr", 64, "Ptr")
        if !view
            throw Error("Could not map worker statistics.")
        DllCall("RtlZeroMemory", "Ptr", view, "UPtr", 64)
        FileAppend(workerCode, workerPath, "UTF-8")
        command := '"' A_AhkPath '" "' workerPath '" "' stopName '" "' readyName '" "' mapName '" ' intervalMs ' ' DllCall("GetCurrentProcessId", "UInt")
        Run(command, , "Hide", &pid)
        process := DllCall("OpenProcess", "UInt", 0x00100000, "Int", false, "UInt", pid, "Ptr")
        if !process
            throw Error("Could not open worker process handle.")
        if (DllCall("WaitForSingleObject", "Ptr", readyEvent, "UInt", 3000, "UInt") != 0)
            throw Error("Worker did not become ready.")
        gClickerWorkerPid := pid
        gClickerWorkerProcess := process
        gClickerWorkerStopEvent := stopEvent
        gClickerWorkerReadyEvent := readyEvent
        gClickerWorkerMapping := mapping
        gClickerWorkerView := view
        gClickerWorkerPath := workerPath
        SetTimer(PollClickerWorkerDiagnostics, 250)
        return true
    } catch as err {
        if stopEvent
            try DllCall("SetEvent", "Ptr", stopEvent)
        if process {
            try DllCall("WaitForSingleObject", "Ptr", process, "UInt", 1000)
            try DllCall("TerminateProcess", "Ptr", process, "UInt", 1)
            try DllCall("CloseHandle", "Ptr", process)
        }
        if view
            try DllCall("UnmapViewOfFile", "Ptr", view)
        for h in [stopEvent, readyEvent, mapping] {
            if h
                try DllCall("CloseHandle", "Ptr", h)
        }
        if FileExist(workerPath)
            try FileDelete(workerPath)
        return false
    }
}

PollClickerWorkerDiagnostics(checkExit := true) {
    global gClickerWorkerView, gClickerWorkerProcess
    global gClickerQpcFrequency, gClickerIntervalCount, gClickerIntervalSum
    global gClickerIntervalMin, gClickerIntervalMax, gClickerLateCount, gClickerMissedCount
    if !gClickerWorkerView
        return
    view := gClickerWorkerView
    gClickerIntervalCount := NumGet(view, 0, "Int64")
    gClickerIntervalSum := NumGet(view, 8, "Int64")
    gClickerIntervalMin := NumGet(view, 16, "Int64")
    gClickerIntervalMax := NumGet(view, 24, "Int64")
    gClickerLateCount := NumGet(view, 32, "Int64")
    gClickerMissedCount := NumGet(view, 40, "Int64")
    UpdateClickerDiagnostics()
    if (checkExit && gClickerWorkerProcess && DllCall("WaitForSingleObject", "Ptr", gClickerWorkerProcess, "UInt", 0, "UInt") = 0)
        AutoClickStop()
}

StopClickerWorker() {
    global gClickerWorkerPid, gClickerWorkerProcess, gClickerWorkerStopEvent
    global gClickerWorkerReadyEvent, gClickerWorkerMapping, gClickerWorkerView, gClickerWorkerPath
    SetTimer(PollClickerWorkerDiagnostics, 0)
    if gClickerWorkerView
        PollClickerWorkerDiagnostics(false)
    if gClickerWorkerStopEvent
        try DllCall("SetEvent", "Ptr", gClickerWorkerStopEvent)
    if gClickerWorkerProcess {
        ; The stop event wakes the worker immediately. Never freeze the GUI for seconds.
        waitResult := DllCall("WaitForSingleObject", "Ptr", gClickerWorkerProcess, "UInt", 80, "UInt")
        if (waitResult = 0x102) {
            try DllCall("TerminateProcess", "Ptr", gClickerWorkerProcess, "UInt", 1)
            try DllCall("WaitForSingleObject", "Ptr", gClickerWorkerProcess, "UInt", 100, "UInt")
        }
        try DllCall("CloseHandle", "Ptr", gClickerWorkerProcess)
    }
    if gClickerWorkerView
        try DllCall("UnmapViewOfFile", "Ptr", gClickerWorkerView)
    for h in [gClickerWorkerStopEvent, gClickerWorkerReadyEvent, gClickerWorkerMapping] {
        if h
            try DllCall("CloseHandle", "Ptr", h)
    }
    if (gClickerWorkerPath != "" && FileExist(gClickerWorkerPath))
        try FileDelete(gClickerWorkerPath)
    gClickerWorkerPid := 0
    gClickerWorkerProcess := 0
    gClickerWorkerStopEvent := 0
    gClickerWorkerReadyEvent := 0
    gClickerWorkerMapping := 0
    gClickerWorkerView := 0
    gClickerWorkerPath := ""
}

AutoClickStop(*) {
    global gClickerActive, gGui, gOptionsGui, gLibraryGui, gCreatorGui, gClickerToggleButton
    global gClickerMacroPlayback, gPlaying, gPlayButton, gPauseButton, gPaused
    if !gClickerActive
        return
    gClickerActive := false
    StopClickerWorker()
    UpdateClickerDiagnostics()
    if IsObject(gClickerToggleButton)
        gClickerToggleButton.Text := "▶ START"
    if gClickerMacroPlayback {
        gClickerMacroPlayback := false
        gPlaying := false
        gPaused := false
        gPlayButton.Text := "▶ PLAY"
        gPauseButton.Text := "Ⅱ PAUSE"
    }
    SetStatus("AUTO CLICKER STOPPED", "008040")
    if IsObject(gGui)
        gGui.Show()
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
    saveBtn := gLibraryGui.AddButton("x10 y236 w136 h28", "SAVE RECORDING")
    buildBtn := gLibraryGui.AddButton("x154 y236 w136 h28", "CREATE MANUALLY")
    loadBtn := gLibraryGui.AddButton("x10 y270 w136 h28", "LOAD")
    playBtn := gLibraryGui.AddButton("x154 y270 w136 h28", "PLAY")
    renameBtn := gLibraryGui.AddButton("x10 y304 w88 h28", "RENAME")
    deleteBtn := gLibraryGui.AddButton("x106 y304 w88 h28", "DELETE")
    refreshBtn := gLibraryGui.AddButton("x202 y304 w88 h28", "REFRESH")
    saveBtn.OnEvent("Click", SaveCurrentMacro)
    buildBtn.OnEvent("Click", (*) => ShowMacroCreator())
    loadBtn.OnEvent("Click", LoadSelectedMacro)
    playBtn.OnEvent("Click", PlaySelectedMacro)
    renameBtn.OnEvent("Click", RenameSelectedMacro)
    deleteBtn.OnEvent("Click", DeleteSelectedMacro)
    refreshBtn.OnEvent("Click", (*) => ShowMacroLibrary())
    gLibraryGui.Show("w300 h342")
}

MacroSelectionChanged(ctrl, *) {
    global gMacroNameEdit
    if (ctrl.Value && IsObject(gMacroNameEdit))
        gMacroNameEdit.Value := ctrl.Text
}


global gCreatorGui := 0
global gCreatorNameEdit := 0
global gCreatorActions := []
global gCreatorList := 0
global gCreatorStartX := 0
global gCreatorStartY := 0
global gCreatorTargetX := 500
global gCreatorTargetY := 400
global gCreatorDuration := 500
global gCreatorWait := 500
global gCreatorCaptureStage := 0
global gCreatorCaptureWasDown := false
global gCreatorCaptureDuration := 500
global gCreatorCaptureStartX := 0
global gCreatorCaptureStartY := 0
global gCreatorKeyHook := 0
global gCreatorKeyDuration := 100
global gCreatorSelectedKey := 0
global gCreatorKeyLabel := 0

ShowMacroCreator() {
    global gCreatorGui, gCreatorActions, gCreatorList, gGui, gCreatorSelectedKey
    global gCreatorStartX, gCreatorStartY, gCreatorTargetX, gCreatorTargetY
    global gCreatorDuration, gCreatorWait, gRecordStartX, gRecordStartY
    try gCreatorGui.Destroy()
    gCreatorActions := []
    gCreatorSelectedKey := 0
    gCreatorStartX := gRecordStartX
    gCreatorStartY := gRecordStartY
    gCreatorGui := Gui("+Owner" gGui.Hwnd " +AlwaysOnTop -MaximizeBox -Theme", "Create macros")
    gCreatorGui.BackColor := "FFFFFF"
    gCreatorGui.SetFont("s9 c111111", "Segoe UI")
    gCreatorGui.AddText("x10 y8 w420 h20", "Build a macro from timed actions")
    gCreatorGui.AddText("x10 y34 w298 h20", "Add an action, then arrange its order:")
    gCreatorGui.AddText("x10 y62 w100 h20", "Move duration")
    durationEdit := gCreatorGui.AddEdit("x112 y60 w70 h23 Number", gCreatorDuration)
    addMoveBtn := gCreatorGui.AddButton("x196 y58 w112 h28", "ADD MOVE")
    addMoveBtn.OnEvent("Click", (*) => CreatorStartMoveCapture(durationEdit))
    gCreatorGui.AddText("x10 y96 w100 h20", "Wait (ms)")
    waitEdit := gCreatorGui.AddEdit("x112 y94 w70 h23 Number", gCreatorWait)
    addWaitBtn := gCreatorGui.AddButton("x196 y92 w112 h28", "ADD TIMER")
    addWaitBtn.OnEvent("Click", (*) => CreatorAddWait(waitEdit))
    gCreatorGui.AddText("x10 y128 w100 h20", "Key hold (ms)")
    keyDurationEdit := gCreatorGui.AddEdit("x112 y126 w70 h23 Number", gCreatorKeyDuration)
    global gCreatorKeyLabel
    gCreatorKeyLabel := gCreatorGui.AddText("x10 y158 w112 h24", "Button: NONE")
    selectKeyBtn := gCreatorGui.AddButton("x126 y154 w86 h28", "SELECT")
    addKeyBtn := gCreatorGui.AddButton("x220 y154 w88 h28", "ADD KEY")
    selectKeyBtn.OnEvent("Click", (*) => CreatorSelectKey())
    addKeyBtn.OnEvent("Click", (*) => CreatorAddKey(keyDurationEdit))
    gCreatorList := gCreatorGui.AddListBox("x10 y188 w298 h132")
    removeBtn := gCreatorGui.AddButton("x10 y326 w94 h28", "REMOVE")
    upBtn := gCreatorGui.AddButton("x112 y326 w94 h28", "MOVE UP")
    downBtn := gCreatorGui.AddButton("x214 y326 w94 h28", "MOVE DOWN")
    removeBtn.OnEvent("Click", CreatorRemoveAction)
    upBtn.OnEvent("Click", (*) => CreatorMoveAction(-1))
    downBtn.OnEvent("Click", (*) => CreatorMoveAction(1))
    gCreatorGui.AddText("x10 y360 w72 h24", "Macro name")
    gCreatorNameEdit := gCreatorGui.AddEdit("x84 y358 w224 h24", "")
    gCreatorGui.AddText("x10 y390 w298 h18", "Or create a standalone auto-clicker macro:")
    global gCreatorClickerMode, gCreatorClickerValue
    gCreatorClickerMode := gCreatorGui.AddDropDownList("x10 y412 w104 Choose1", ["CPS"])
    gCreatorClickerValue := gCreatorGui.AddEdit("x122 y412 w72 h24 Number", "30")
    clickerSaveBtn := gCreatorGui.AddButton("x202 y410 w106 h28", "SAVE CLICKER")
    clickerSaveBtn.OnEvent("Click", CreatorSaveClickerMacro)
    saveBtn := gCreatorGui.AddButton("x10 y446 w144 h30", "SAVE MACRO")
    clearBtn := gCreatorGui.AddButton("x164 y446 w144 h30", "CLEAR")
    saveBtn.OnEvent("Click", CreatorSaveMacro)
    clearBtn.OnEvent("Click", (*) => CreatorClearActions())
    gCreatorGui.OnEvent("Close", CreatorClose)
    gCreatorGui.Show("w320 h486")
}

CreatorClose(*) {
    global gCreatorGui
    gCreatorGui := 0
}

CreatorRefreshList() {
    global gCreatorActions, gCreatorList
    if !IsObject(gCreatorList)
        return
    gCreatorList.Delete()
    for index, action in gCreatorActions {
        if (action.type = "start")
            label := "Start point (" action.x ", " action.y ")"
        else if (action.type = "move")
            label := index ". Mouse (" action.startX ", " action.startY ") → (" action.x ", " action.y ") — " action.duration " ms"
        else if (action.type = "key")
            label := index ". Key " action.name " — hold " action.duration " ms"
        else
            label := index ". Wait — " action.duration " ms"
        gCreatorList.Add([label])
    }
}

CreatorStartMoveCapture(durationEdit) {
    global gCreatorGui, gCreatorCaptureStage, gCreatorCaptureWasDown, gCreatorCaptureDuration
    try duration := Integer(durationEdit.Value)
    catch {
        MsgBox("Enter a valid movement duration.", "Create macros", "Icon!")
        return
    }
    if (duration < 1 || duration > 600000) {
        MsgBox("Move duration must be between 1 and 600000 ms.", "Create macros", "Icon!")
        return
    }
    gCreatorCaptureDuration := duration
    gCreatorCaptureStage := 1
    gCreatorCaptureWasDown := GetKeyState("LButton", "P")
    gCreatorGui.Hide()
    ToolTip("MOUSE MOVE: click the START point on the screen.  (Esc = cancel)")
    SetTimer(PollCreatorCapture, 10)
}

PollCreatorCapture() {
    global gCreatorCaptureStage, gCreatorCaptureWasDown
    global gCreatorCaptureStartX, gCreatorCaptureStartY, gCreatorCaptureDuration
    global gCreatorActions, gCreatorGui
    if !gCreatorCaptureStage {
        SetTimer(PollCreatorCapture, 0)
        ToolTip()
        return
    }
    if GetKeyState("Esc", "P") {
        CreatorCancelCapture()
        return
    }
    keyState := DllCall("GetAsyncKeyState", "Int", 0x01, "Short")
    isDown := (keyState & 0x8000) != 0
    wasPressed := (keyState & 0x0001) != 0
    if ((isDown && !gCreatorCaptureWasDown) || wasPressed) {
        MouseGetPos(&x, &y)
        if (gCreatorCaptureStage = 1) {
            gCreatorCaptureStartX := x
            gCreatorCaptureStartY := y
            gCreatorCaptureStage := 2
            ToolTip("MOUSE MOVE: start (" x ", " y "). Now click the END point.  (Esc = cancel)")
        } else {
            sx := gCreatorCaptureStartX
            sy := gCreatorCaptureStartY
            hasMove := false
            for existing in gCreatorActions {
                if (existing.type = "move") {
                    hasMove := true
                    break
                }
            }
            if !hasMove
                gCreatorActions.InsertAt(1, {type:"start", x:sx, y:sy})
            gCreatorActions.Push({type:"move", startX:sx, startY:sy, x:x, y:y, duration:gCreatorCaptureDuration})
            CreatorFinishCapture()
            CreatorRefreshList()
        }
    }
    gCreatorCaptureWasDown := isDown
}

CreatorFinishCapture() {
    global gCreatorCaptureStage, gCreatorGui
    SetTimer(PollCreatorCapture, 0)
    gCreatorCaptureStage := 0
    ToolTip()
    if IsObject(gCreatorGui)
        gCreatorGui.Show()
}

CreatorCancelCapture() {
    global gCreatorCaptureStage, gCreatorGui
    SetTimer(PollCreatorCapture, 0)
    gCreatorCaptureStage := 0
    ToolTip()
    if IsObject(gCreatorGui)
        gCreatorGui.Show()
}



CreatorSelectKey() {
    global gCreatorGui
    if IsObject(gCreatorGui)
        gCreatorGui.Hide()
    ToolTip("SELECT BUTTON: press a keyboard key or mouse button.  (Esc cancels)")
    BeginCapture("creatorKey")
}

CreatorAddKey(durationEdit) {
    global gCreatorSelectedKey, gCreatorActions, gCreatorKeyDuration
    if !IsObject(gCreatorSelectedKey) {
        MsgBox("Select a key or mouse button first.", "Create macros", "Icon!")
        return
    }
    try duration := Integer(durationEdit.Value)
    catch {
        MsgBox("Enter a valid key hold duration.", "Create macros", "Icon!")
        return
    }
    if (duration < 1 || duration > 600000) {
        MsgBox("Key hold duration must be between 1 and 600000 ms.", "Create macros", "Icon!")
        return
    }
    gCreatorKeyDuration := duration
    key := gCreatorSelectedKey
    gCreatorActions.Push({type:"key", key:key, name:KeyLabel(key), duration:duration})
    CreatorRefreshList()
}

CreatorAddWait(waitEdit) {
    global gCreatorActions
    try duration := Integer(waitEdit.Value)
    catch {
        MsgBox("Enter a valid timer duration.", "Create macros", "Icon!")
        return
    }
    if (duration < 1 || duration > 600000) {
        MsgBox("Timer must be between 1 and 600000 ms.", "Create macros", "Icon!")
        return
    }
    gCreatorActions.Push({type:"wait", duration:duration})
    CreatorRefreshList()
}

CreatorRemoveAction(*) {
    global gCreatorActions, gCreatorList
    index := gCreatorList.Value
    if !index
        return
    gCreatorActions.RemoveAt(index)
    CreatorRefreshList()
}

CreatorMoveAction(direction) {
    global gCreatorActions, gCreatorList
    index := gCreatorList.Value
    target := index + direction
    minIndex := (gCreatorActions.Length && gCreatorActions[1].type = "start") ? 2 : 1
    if (!index || target < minIndex || target > gCreatorActions.Length)
        return
    item := gCreatorActions.RemoveAt(index)
    gCreatorActions.InsertAt(target, item)
    CreatorRefreshList()
    gCreatorList.Choose(target)
}

CreatorClearActions() {
    global gCreatorActions
    gCreatorActions := []
    CreatorRefreshList()
}

CreatorSaveClickerMacro(*) {
    global gCreatorNameEdit, gCreatorClickerMode, gCreatorClickerValue, gMacroDir, gCreatorGui
    if !IsObject(gCreatorNameEdit) || !IsObject(gCreatorClickerMode) || !IsObject(gCreatorClickerValue)
        return
    name := RegExReplace(Trim(gCreatorNameEdit.Value), '[<>:"/\\|?*]', "_")
    name := Trim(name, " .")
    if (name = "") {
        MsgBox("Enter a macro name first.", "Create auto-clicker macro", "Icon!")
        return
    }
    try value := Integer(gCreatorClickerValue.Value)
    catch {
        MsgBox("Enter a valid CPS value.", "Create auto-clicker macro", "Icon!")
        return
    }
    mode := "cps"
    if (value < 1 || value > 1000) {
        MsgBox("CPS must be between 1 and 1000.", "Create auto-clicker macro", "Icon!")
        return
    }
    DirCreate(gMacroDir)
    path := gMacroDir "\" name ".pmacro"
    if FileExist(path) {
        if (MsgBox("A macro with this name already exists. Replace it?", "Create auto-clicker macro", "YesNo Icon!") != "Yes")
            return
    }
    data := "PERSONALMACROCLICKER1" Chr(10) mode "|" value Chr(10)
    try {
        if FileExist(path)
            FileDelete(path)
        FileAppend(data, path, "UTF-8")
        SetStatus("CREATED CLICKER: " name, "008040")
        MsgBox("Auto-clicker macro saved. Select it in MACROS and press PLAY.", "Create auto-clicker macro", "Iconi")
        try gCreatorGui.Destroy()
        gCreatorGui := 0
        ShowMacroLibrary()
    } catch as err {
        MsgBox("Could not save auto-clicker macro." Chr(10) err.Message, "Create auto-clicker macro", "Iconx")
    }
}

CreatorSaveMacro(*) {
    global gCreatorActions, gCreatorStartX, gCreatorStartY, gEvents, gCreatorGui
    global gRecordStartX, gRecordStartY, gMacroDir, gPlaybackHasStart, gCreatorNameEdit
    if !gCreatorActions.Length {
        MsgBox("Add at least one action first.", "Create macros", "Icon!")
        return
    }
    start := 0
    for action in gCreatorActions {
        if (action.type = "start") {
            start := action
            break
        }
    }
    ; Keyboard-only macros are valid too; use the current cursor position as
    ; their harmless playback baseline instead of forcing a mouse movement.
    hasMouseStart := IsObject(start)
    if !hasMouseStart {
        MouseGetPos(&sx, &sy)
        start := {type:"start", x:sx, y:sy}
    }
    if !IsObject(gCreatorNameEdit) {
        MsgBox("Enter a macro name in the creator window.", "Create macros", "Icon!")
        return
    }
    name := RegExReplace(Trim(gCreatorNameEdit.Value), '[<>:"/\\|?*]', "_")
    name := Trim(name, " .")
    if (name = "") {
        MsgBox("Enter a valid name.", "Create macros", "Icon!")
        return
    }
    events := []
    timeline := 0
    currentX := start.x
    currentY := start.y
    for index, action in gCreatorActions {
        if (action.type = "start")
            continue
        if (action.type = "wait") {
            timeline += action.duration
            continue
        }
        if (action.type = "key") {
            events.Push({t:timeline, type:action.key.kind, key:action.key, down:true})
            timeline += action.duration
            events.Push({t:timeline, type:action.key.kind, key:action.key, down:false})
            continue
        }
        duration := action.duration
        ; Generate timed relative steps so playback follows a smooth path rather
        ; than jumping directly to the destination in a single frame.
        steps := Max(2, Min(120, Ceil(duration / 12)))
        previousX := action.startX
        previousY := action.startY
        Loop steps {
            fraction := A_Index / steps
            nextX := Round(action.startX + (action.x - action.startX) * fraction)
            nextY := Round(action.startY + (action.y - action.startY) * fraction)
            dx := nextX - previousX
            dy := nextY - previousY
            if (dx || dy)
                events.Push({t:timeline + Round(duration * A_Index / steps), type:"rawmove", x:dx, y:dy})
            previousX := nextX
            previousY := nextY
        }
        timeline += duration
        currentX := action.x
        currentY := action.y
    }
    if !events.Length {
        MsgBox("This macro has no playable actions.", "Create macros", "Icon!")
        return
    }
    gEvents := events
    gRecordStartX := start.x
    gRecordStartY := start.y
    gPlaybackHasStart := hasMouseStart
    DirCreate(gMacroDir)
    path := gMacroDir "\" name ".pmacro"
    data := "PERSONALMACRO1" Chr(10)
    if hasMouseStart
        data .= "START|" start.x "|" start.y Chr(10)
    for ev in events {
        if (ev.type = "rawmove") {
            data .= ev.t "|rawmove|" ev.x "|" ev.y "|||||" Chr(10)
        } else if (ev.type = "key" || ev.type = "mouse") {
            if (ev.key.kind = "mouse")
                data .= ev.t "|mouse|||" (ev.down ? 1 : 0) "|mouse|||" ev.key.name Chr(10)
            else
                data .= ev.t "|key|||" (ev.down ? 1 : 0) "|key|" ev.key.vk "|" ev.key.sc "|" Chr(10)
        }
    }
    try {
        if FileExist(path)
            FileDelete(path)
        FileAppend(data, path, "UTF-8")
        SetStatus("CREATED: " name, "008040")
        MsgBox("Macro created and saved. Open MACROS to load or play it.", "Create macros", "Iconi")
        try gCreatorGui.Destroy()
        gCreatorGui := 0
        ShowMacroLibrary()
    } catch as err {
        MsgBox("Could not save macro." Chr(10) err.Message, "Create macros", "Iconx")
    }
}

SelectedMacroPath() {
    global gMacroList, gMacroDir
    if !IsObject(gMacroList) || !gMacroList.Value
        return ""
    return gMacroDir "\" gMacroList.Text ".pmacro"
}

SaveCurrentMacro(*) {
    global gEvents, gRecording, gMacroDir, gMacroNameEdit
    global gRecordStartX, gRecordStartY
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
    name := RegExReplace(Trim(gMacroNameEdit.Value), '[<>:"/\\|?*]', "_")
    name := Trim(name, " .")
    if (name = "") {
        MsgBox("Enter a valid macro name.", "Personal Macro", "Icon!")
        return
    }
    DirCreate(gMacroDir)
    path := gMacroDir "\" name ".pmacro"
    data := "PERSONALMACRO1" Chr(10)
    data .= "START|" gRecordStartX "|" gRecordStartY Chr(10)
    for ev in gEvents {
        if (ev.type = "move" || ev.type = "rawmove" || ev.type = "absmove") {
            data .= ev.t "|" ev.type "|" ev.x "|" ev.y "|||||" Chr(10)
        } else if (ev.type = "key" || ev.type = "mouse") {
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
    newName := RegExReplace(Trim(gMacroNameEdit.Value), '[<>:"/\\|?*]', "_")
    newName := Trim(newName, " .")
    if (newName = "") {
        MsgBox("Enter a valid name.", "Personal Macro", "Icon!")
        return
    }
    newPath := gMacroDir "\" newName ".pmacro"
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
    global gEvents, gLoadedClickerMacro
    gLoadedClickerMacro := 0
    if !FileExist(path)
        return false
    try raw := FileRead(path, "UTF-8")
    catch
        return false
    lines := StrSplit(raw, Chr(10), Chr(13))
    if (lines.Length >= 2 && lines[1] = "PERSONALMACROCLICKER1") {
        p := StrSplit(Trim(lines[2]), "|")
        if (p.Length != 2)
            return false
        mode := p[1]
        try value := Integer(p[2])
        catch
            return false
        if (mode = "cps") {
            if (value < 1 || value > 1000)
                return false
        } else
            return false
        gEvents := []
        gLoadedClickerMacro := {mode:mode, value:value}
        global gPlaybackHasStart
        gPlaybackHasStart := false
        UpdateInfo()
        return true
    }
    if (lines.Length < 2 || lines[1] != "PERSONALMACRO1")
        return false
    events := []
    global gRecordStartX, gRecordStartY, gPlaybackHasStart
    gPlaybackHasStart := false
    Loop lines.Length - 1 {
        line := lines[A_Index + 1]
        if (line = "")
            continue
        p := StrSplit(line, "|")
        if (p[1] = "START" && p.Length >= 3) {
            gPlaybackHasStart := true
            gRecordStartX := Integer(p[2])
            gRecordStartY := Integer(p[3])
            continue
        }
        if (p.Length < 9)
            return false
        t := Integer(p[1])
        type := p[2]
        if (type = "move" || type = "rawmove" || type = "absmove") {
            events.Push({t:t, type:type, x:Integer(p[3]), y:Integer(p[4])})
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
    gLoadedClickerMacro := 0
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
    global gLoadedClickerMacro
    if !LoadSelectedMacro()
        return
    if IsObject(gLoadedClickerMacro)
        StartClickerMacro(gLoadedClickerMacro.mode, gLoadedClickerMacro.value)
    else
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
    global gRecordHotkey, gPlayHotkey, gPauseHotkey, gEmergencyStopHotkey, gSpeed, gOptionsGui, gGui, gOptionsTarget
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
        gOptionsGui.AddGroupBox("x8 y294 w204 h60")
        gOptionsGui.AddText("x12 y300 w110 h20", "Emergency stop")
        global gStopKeyLabel
        gStopKeyLabel := gOptionsGui.AddText("x12 y324 w104 h20", KeyLabel(gEmergencyStopHotkey))
        stopChange := gOptionsGui.AddButton("x120 y318 w86 h28", "CHANGE")
        stopChange.OnEvent("Click", (*) => BeginCapture("stop"))
        gOptionsGui.OnEvent("Close", ClosePlayOptions)
    }
    gOptionsGui.Show(which = "play" ? "w220 h364" : "w220 h76")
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
    if (x >= 0x8000)
        x -= 0x10000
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
    global gCaptureTarget, gRecordHotkey, gPlayHotkey, gPauseHotkey, gEmergencyStopHotkey, gClickerHotkey, gActivationHeld
    global gRecording, gRecordHeld, gEvents, gRecordStart, gKeyHook, gPlaying, gClickerActive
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
            if IsHotkey(key, gEmergencyStopHotkey) && (gPlaying || gClickerActive) {
                if !gActivationHeld.Has("stop") {
                    gActivationHeld["stop"] := true
                    SetTimer(EmergencyStopAction, -1)
                }
                return CallNext(gKeyHook, nCode, wParam, lParam)
            }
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
            if IsHotkey(key, gClickerHotkey) {
                if !gActivationHeld.Has("clicker") {
                    gActivationHeld["clicker"] := true
                    ToggleAutoClickerHotkey()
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
            if IsHotkey(key, gEmergencyStopHotkey) && gActivationHeld.Has("stop")
                gActivationHeld.Delete("stop")
            if IsHotkey(key, gClickerHotkey) && gActivationHeld.Has("clicker")
                gActivationHeld.Delete("clicker")
        }
        if gRecording && !(IsHotkey(key, gRecordHotkey) || IsHotkey(key, gPlayHotkey) || IsHotkey(key, gPauseHotkey) || IsHotkey(key, gEmergencyStopHotkey) || IsHotkey(key, gClickerHotkey)) {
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


RegisterRawMouseInput() {
    global gGui
    ; RAWINPUTDEVICE: usage page 1, usage 2 (mouse), RIDEV_INPUTSINK.
    rid := Buffer(A_PtrSize = 8 ? 16 : 8, 0)
    NumPut("UShort", 0x01, rid, 0)
    NumPut("UShort", 0x02, rid, 2)
    NumPut("UInt", 0x00000100, rid, 4)
    NumPut("Ptr", gGui.Hwnd, rid, A_PtrSize = 8 ? 8 : 4)
    return DllCall("RegisterRawInputDevices", "Ptr", rid, "UInt", 1, "UInt", rid.Size, "Int") != 0
}

RawInputProc(wParam, lParam, msg, hwnd) {
    global gRecording, gRawMessageCount
    ; WM_INPUT still arrives because the device registration stays active,
    ; but do not read or process its RAW data unless REC is active.
    if gRecording {
        gRawMessageCount += 1
        try {
            RecordRawMouseInput(lParam)
        } catch as err {
            SetStatus("RAW INPUT ERROR: " err.Message, "FF0000")
        }
        if Mod(gRawMessageCount, 25) = 0
            UpdateInfo()
    }
    ; Required cleanup for foreground WM_INPUT messages, even outside REC.
    return DllCall("DefWindowProcW", "Ptr", hwnd, "UInt", msg, "UPtr", wParam, "Ptr", lParam, "Ptr")
}

RecordRawMouseInput(rawHandle) {
    global gRecording, gEvents, gRecordStart, gRawReadCount
    global gRawLastStage, gRawLastResult, gRawLastSize, gRawLastError
    headerSize := A_PtrSize = 8 ? 24 : 16
    dataSize := 0
    result := DllCall("GetRawInputData", "Ptr", rawHandle, "UInt", 0x10000003,
        "Ptr", 0, "UInt*", &dataSize, "UInt", headerSize, "UInt")
    gRawLastStage := "SIZE"
    gRawLastResult := result
    gRawLastSize := dataSize
    gRawLastError := A_LastError
    if (result = 0xFFFFFFFF || dataSize < headerSize + 24)
        return
    raw := Buffer(dataSize, 0)
    copied := DllCall("GetRawInputData", "Ptr", rawHandle, "UInt", 0x10000003,
        "Ptr", raw, "UInt*", &dataSize, "UInt", headerSize, "UInt")
    gRawLastStage := "COPY"
    gRawLastResult := copied
    gRawLastSize := dataSize
    gRawLastError := A_LastError
    if (copied = 0xFFFFFFFF || copied < headerSize + 24)
        return
    gRawReadCount += 1
    if !gRecording
        return
    mouseFlags := NumGet(raw, headerSize, "UShort")
    ; Raw Input absolute coordinates (tablets/remote desktops) are not mouse deltas.
    if (mouseFlags & 0x0001)
        return
    dx := NumGet(raw, headerSize + 12, "Int")
    dy := NumGet(raw, headerSize + 16, "Int")
    if (!dx && !dy)
        return
    ; Raw Input is already scoped to physical mouse devices. Do not filter by
    ; cursor position: in locked-cursor games the pointer position is synthetic.
    gEvents.Push({t:A_TickCount-gRecordStart, type:"rawmove", x:dx, y:dy})
    UpdateInfo()
}

MouseProc(nCode, wParam, lParam) {
    global gCaptureTarget, gRecordHotkey, gPlayHotkey, gPauseHotkey, gEmergencyStopHotkey, gClickerHotkey, gActivationHeld, gPlaying, gClickerActive
    global gRecording, gRecordHeld, gEvents, gRecordStart, gMouseHook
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
                if IsHotkey(key, gEmergencyStopHotkey) && (gPlaying || gClickerActive) {
                    if !gActivationHeld.Has("stop") {
                        gActivationHeld["stop"] := true
                        SetTimer(EmergencyStopAction, -1)
                    }
                    return CallNext(gMouseHook, nCode, wParam, lParam)
                }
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
                if IsHotkey(key, gClickerHotkey) {
                    if !gActivationHeld.Has("clicker") {
                        gActivationHeld["clicker"] := true
                        ToggleAutoClickerHotkey()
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
                if IsHotkey(key, gEmergencyStopHotkey) && gActivationHeld.Has("stop")
                    gActivationHeld.Delete("stop")
                if IsHotkey(key, gClickerHotkey) && gActivationHeld.Has("clicker")
                    gActivationHeld.Delete("clicker")
            }
            ; Ignore clicks on this app's own windows. Still record an UP if its DOWN
            ; was recorded outside the app, so held buttons always remain balanced.
            if gRecording && (!IsOwnWindowAt(x, y) || gRecordHeld.Has(id))
                && !(IsHotkey(key, gRecordHotkey) || IsHotkey(key, gPlayHotkey) || IsHotkey(key, gPauseHotkey) || IsHotkey(key, gEmergencyStopHotkey)) {
                if isDown && !gRecordHeld.Has(id) {
                    gRecordHeld[id] := key
                    gEvents.Push({t:A_TickCount-gRecordStart, type:"mouse", key:key, down:true})
                } else if isUp && gRecordHeld.Has(id) {
                    gEvents.Push({t:A_TickCount-gRecordStart, type:"mouse", key:key, down:false})
                    gRecordHeld.Delete(id)
                }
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
    global gRecordHotkey, gPlayHotkey, gPauseHotkey, gEmergencyStopHotkey, gClickerHotkey, gCaptureTarget
    global gCreatorSelectedKey, gCreatorKeyLabel, gCreatorGui, gClickerHotkeyLabel
    gCaptureTarget := ""
    ToolTip()
    if (which = "clicker") {
        if (IsHotkey(candidate, gRecordHotkey) || IsHotkey(candidate, gPlayHotkey) || IsHotkey(candidate, gPauseHotkey) || IsHotkey(candidate, gEmergencyStopHotkey)) {
            SetStatus("Hotkey conflicts with another action.", "FF0000")
            return
        }
        gClickerHotkey := candidate
        if IsObject(gClickerHotkeyLabel)
            gClickerHotkeyLabel.Text := KeyLabel(candidate) "  •  CHANGE KEY"
        SetStatus("Clicker hotkey: " KeyLabel(candidate), "008040")
        return
    }
    if (which = "creatorKey") {
        gCreatorSelectedKey := candidate
        if IsObject(gCreatorKeyLabel)
            gCreatorKeyLabel.Value := "Button: " KeyLabel(candidate)
        if IsObject(gCreatorGui)
            gCreatorGui.Show()
        SetStatus("Selected: " KeyLabel(candidate), "008040")
        return
    }
    if (which = "stop")
        conflicts := IsHotkey(candidate, gRecordHotkey) || IsHotkey(candidate, gPlayHotkey)
            || IsHotkey(candidate, gPauseHotkey) || IsHotkey(candidate, gClickerHotkey)
    else if (which = "record")
        conflicts := IsHotkey(candidate, gPlayHotkey) || IsHotkey(candidate, gPauseHotkey)
            || IsHotkey(candidate, gEmergencyStopHotkey) || IsHotkey(candidate, gClickerHotkey)
    else if (which = "play")
        conflicts := IsHotkey(candidate, gRecordHotkey) || IsHotkey(candidate, gPauseHotkey)
            || IsHotkey(candidate, gEmergencyStopHotkey) || IsHotkey(candidate, gClickerHotkey)
    else
        conflicts := IsHotkey(candidate, gRecordHotkey) || IsHotkey(candidate, gPlayHotkey)
            || IsHotkey(candidate, gEmergencyStopHotkey) || IsHotkey(candidate, gClickerHotkey)
    if conflicts {
        SetStatus("Choose a different key.", "FF0000")
        return
    }
    if (which = "record")
        gRecordHotkey := candidate
    else if (which = "play")
        gPlayHotkey := candidate
    else if (which = "pause")
        gPauseHotkey := candidate
    else if (which = "stop")
        gEmergencyStopHotkey := candidate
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
    global gRecordHotkey, gPlayHotkey, gPauseHotkey, gEmergencyStopHotkey, gClickerHotkey, gClickerHotkeyLabel, gOptionsTarget, gOptionsKeyLabel, gPauseKeyLabel, gStopKeyLabel
    if IsSet(gOptionsKeyLabel) {
        key := gOptionsTarget = "record" ? gRecordHotkey : gPlayHotkey
        try gOptionsKeyLabel.Value := KeyLabel(key)
    }
    if IsSet(gPauseKeyLabel)
        try gPauseKeyLabel.Value := KeyLabel(gPauseHotkey)
    if IsSet(gStopKeyLabel)
        try gStopKeyLabel.Value := KeyLabel(gEmergencyStopHotkey)
    if IsObject(gClickerHotkeyLabel)
        try gClickerHotkeyLabel.Text := KeyLabel(gClickerHotkey) "  •  CHANGE KEY"
}

ToggleRecord(*) {
    global gRecording, gPlaying, gEvents, gRecordHeld, gRecordStart
    global gRecordButton, gRawMouseX, gRawMouseY
    global gRecordStartX, gRecordStartY
    global gRawMessageCount, gRawReadCount, gRawLastStage, gRawLastResult, gRawLastSize, gRawLastError
    if gRecording {
        StopRecording()
        return
    }
    if gPlaying
        StopPlayback()
    gEvents := []
    gRecordHeld := Map()
    gRecordStart := A_TickCount
    ; Start a fresh RAW capture session for every REC.
    gRawMessageCount := 0
    gRawReadCount := 0
    gRawLastStage := "REC"
    gRawLastResult := 0
    gRawLastSize := 0
    gRawLastError := 0
    gRawMouseX := 0
    gRawMouseY := 0
    MouseGetPos(&startX, &startY)
    gPlaybackHasStart := true
    gRecordStartX := startX
    gRecordStartY := startY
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
    global gPlaybackLastMouseX, gPlaybackLastMouseY, gPlaybackUseAbsolute
    global gRecordStartX, gRecordStartY, gPlaybackHasStart, gLoadedClickerMacro
    if IsObject(gLoadedClickerMacro) {
        StartClickerMacro(gLoadedClickerMacro.mode, gLoadedClickerMacro.value)
        return
    }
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
    gPlaybackLastMouseX := ""
    gPlaybackLastMouseY := ""
    gPlaybackUseAbsolute := false
    for ev in gEvents {
        if (ev.type = "absmove") {
            gPlaybackUseAbsolute := true
            break
        }
    }
    ; Restore the recorded cursor baseline only when this macro has one.
    if gPlaybackHasStart
        DllCall("SetCursorPos", "Int", gRecordStartX, "Int", gRecordStartY)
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
    global gEvents, gPlaybackIndex, gPlaybackStart, gSpeed, gPlaybackHeld, gPlaybackUseAbsolute
    elapsed := A_TickCount - gPlaybackStart
    dueTime := elapsed * gSpeed
    pendingMove := 0

    while (gPlaybackIndex <= gEvents.Length) {
        ev := gEvents[gPlaybackIndex]
        ; Compare in recorded-time units to avoid division and keep x1..x100 consistent.
        if (ev.t > dueTime)
            break

        if (ev.type = "move") {
            ; Legacy macros contain absolute screen positions.
            if IsObject(pendingMove)
                ApplyPlaybackMouseMove(pendingMove)
            pendingMove := ev
        } else if (ev.type = "absmove") {
            if gPlaybackUseAbsolute {
                if IsObject(pendingMove)
                    ApplyPlaybackMouseMove(pendingMove)
                pendingMove := ev
            }
        } else if (ev.type = "rawmove") {
            if !gPlaybackUseAbsolute {
                ; Do not combine many Raw Input reports into one large pointer jump.
                ; Windows applies pointer acceleration to synthetic relative moves;
                ; batching them can turn a modest recorded movement into a screen-edge jump.
                if IsObject(pendingMove) {
                    ApplyPlaybackMouseMove(pendingMove)
                    pendingMove := 0
                }
                ApplyPlaybackMouseMove(ev)
            }
        } else {
            if IsObject(pendingMove) {
                ApplyPlaybackMouseMove(pendingMove)
                pendingMove := 0
            }
            token := ev.type = "mouse" ? ev.key.name : Format("vk{:02X}sc{:03X}", ev.key.vk, ev.key.sc)
            id := ev.type = "mouse" ? "M" ev.key.name : "K" ev.key.vk ":" ev.key.sc
            ; Games often ignore SendInput keyboard events. SendEvent uses the
            ; legacy keyboard event path, which is accepted by more games.
            if (ev.type = "key") {
                try {
                    SendEvent("{" token (ev.down ? " down}" : " up}"))
                }
            } else {
                try {
                    SendInput("{" token (ev.down ? " down}" : " up}"))
                }
            }
            if ev.down
                gPlaybackHeld[id] := token
            else if gPlaybackHeld.Has(id)
                gPlaybackHeld.Delete(id)
        }
        gPlaybackIndex += 1
    }

    if IsObject(pendingMove)
        ApplyPlaybackMouseMove(pendingMove)
    if (gPlaybackIndex > gEvents.Length)
        CompletePlaybackCycle()
}


ApplyPlaybackMouseMove(ev) {
    global gPlaybackLastMouseX, gPlaybackLastMouseY
    ; Legacy "move" events stored absolute screen coordinates. Use the first
    ; point only as a baseline, then replay relative differences without jumping.
    if (ev.type = "move" || ev.type = "absmove") {
        ; First absolute point is only a baseline; subsequent points become deltas.
        if (gPlaybackLastMouseX = "" || gPlaybackLastMouseY = "") {
            gPlaybackLastMouseX := ev.x
            gPlaybackLastMouseY := ev.y
            return
        }
        dx := ev.x - gPlaybackLastMouseX
        dy := ev.y - gPlaybackLastMouseY
        gPlaybackLastMouseX := ev.x
        gPlaybackLastMouseY := ev.y
    } else if (ev.type = "pollmove") {
        dx := ev.x
        dy := ev.y
    } else if (ev.type = "rawmove") {
        ; Replay the recorded Raw Input delta without scaling its distance.
        dx := ev.x
        dy := ev.y
    } else {
        if (gPlaybackLastMouseX = "" || gPlaybackLastMouseY = "") {
            gPlaybackLastMouseX := ev.x
            gPlaybackLastMouseY := ev.y
            return
        }
        dx := ev.x - gPlaybackLastMouseX
        dy := ev.y - gPlaybackLastMouseY
        gPlaybackLastMouseX := ev.x
        gPlaybackLastMouseY := ev.y
    }
    if (dx || dy)
        DllCall("mouse_event", "UInt", 0x0001, "Int", dx, "Int", dy, "UInt", 0, "UPtr", 0)
}

CompletePlaybackCycle() {
    global gPlaybackIndex, gPlaybackStart, gRepeatRemaining, gRepeatInfinite, gPlaybackHeld, gSpeed
    global gPlaybackLastMouseX, gPlaybackLastMouseY
    if gRepeatInfinite || gRepeatRemaining > 1 {
        if !gRepeatInfinite
            gRepeatRemaining -= 1
        for id, token in gPlaybackHeld {
            if (SubStr(id, 1, 1) = "K") {
                try {
                    SendEvent("{" token " up}")
                }
            } else {
                try {
                    SendInput("{" token " up}")
                }
            }
        }
        gPlaybackHeld := Map()
        gPlaybackLastMouseX := ""
        gPlaybackLastMouseY := ""
        gPlaybackIndex := 1
        gPlaybackStart := A_TickCount
        SetStatus("REPEAT " (gRepeatInfinite ? "∞" : gRepeatRemaining) "  x" gSpeed, "008040")
        return
    }
    StopPlayback()
}

EmergencyStopAction() {
    global gClickerActive, gPlaying
    if gClickerActive
        AutoClickStop()
    else if gPlaying
        StopPlayback()
}

TogglePause(*) {
    global gPlaying, gPaused, gPauseStart, gPlaybackStart, gPlaybackHeld, gPauseButton, gClickerMacroPlayback
    if !gPlaying
        return
    if !gPaused {
        if gClickerMacroPlayback
            StopClickerWorker()
        else {
            SetTimer(PlaybackTick, 0)
            ; Release held inputs while paused so movement/actions do not continue.
            for id, token in gPlaybackHeld {
                if (SubStr(id, 1, 1) = "K") {
                    try SendEvent("{" token " up}")
                } else {
                    try SendInput("{" token " up}")
                }
            }
        }
        gPaused := true
        gPauseStart := A_TickCount
        gPauseButton.Text := "▶ RESUME"
        SetStatus("PAUSED", "B07000")
    } else {
        if !gClickerMacroPlayback
            gPlaybackStart += A_TickCount - gPauseStart
        gPaused := false
        gPauseButton.Text := "Ⅱ PAUSE"
        SetStatus("PLAYING", "008040")
        if gClickerMacroPlayback {
            if !StartClickerWorker()
                AutoClickStop()
        } else {
            ; Resume keys/buttons that were held at the pause point.
            for id, token in gPlaybackHeld {
                if (SubStr(id, 1, 1) = "K") {
                    try SendEvent("{" token " down}")
                } else {
                    try SendInput("{" token " down}")
                }
            }
            SetTimer(PlaybackTick, 1)
        }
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
    global gPlaying, gPlaybackHeld, gPlayButton, gPaused, gPauseButton, gClickerMacroPlayback
    if gClickerMacroPlayback {
        AutoClickStop()
        return
    }
    SetTimer(PlaybackTick, 0)
    for id, token in gPlaybackHeld {
        if (SubStr(id, 1, 1) = "K") {
            try SendEvent("{" token " up}")
        } else {
            try SendInput("{" token " up}")
        }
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
    global gEvents, gInfo, gRawDiag, gRecording, gRawMessageCount, gRawReadCount
    global gRawLastStage, gRawLastResult, gRawLastSize, gRawLastError
    gInfo.Value := gEvents.Length " ev | raw " gRawMessageCount "/" gRawReadCount
        . (gRecording ? " • REC" : "")
    gRawDiag.Value := gRawLastStage " r" gRawLastResult " n" gRawLastSize " e" gRawLastError
}

HandleMainClose(*) {
    ; Closing the main window must terminate the whole macro, not leave hooks running.
    ExitApp()
}

Cleanup(*) {
    global gKeyHook, gMouseHook, gKeyCallback, gMouseCallback, gPlaybackHeld, gClickerActive
    gClickerActive := false
    try StopClickerWorker()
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

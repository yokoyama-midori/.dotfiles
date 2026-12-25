#Requires AutoHotkey v2.0
#SingleInstance Force
#UseHook

; 無変換: どの状態からでも CorvusSKK のかなモードにする。
; CorvusSKK が選ばれていなければ選び、IME を開いてひらがなモードを直接設定する(IME OFF を経由しない)。
; 設定が反映されなかったアプリでだけ、IME OFF → IME ON のキーを続けて送る。

A_IconTip := "IME switch (CorvusSKK kana)"
if A_Args.Length && A_Args[1] = "--check"
    ExitApp

sc07B::SwitchToCorvusKana()
sc070::Send "#{Space}"

SwitchToCorvusKana() {
    hwnd := DllCall("GetForegroundWindow", "Ptr")
    if !hwnd
        return
    try {
        if !IsJapaneseLayout(hwnd)
            SelectCorvusSkk(hwnd)
        if DllCall("GetForegroundWindow", "Ptr") != hwnd
            return
        if SetKanaDirectly(hwnd)
            return
        ; 直接設定できなかったアプリでは、IME OFF → IME ON のキーで代替する。
        Send "{vk1A}"
        Sleep 30
        if DllCall("GetForegroundWindow", "Ptr") = hwnd {
            Send "{vk16}"
            Sleep 40
        }
    } catch as err {
        ToolTip("IME 切替に失敗: " err.Message)
        SetTimer(() => ToolTip(), -4000)
    }
}

; WM_IME_CONTROL で「IME を開く」と「変換モード = ひらがな(NATIVE|FULLSHAPE|ROMAN)」を直接設定する。
; IME OFF を経由しない。設定後に読み戻し、かなモードになっていれば true。
SetKanaDirectly(hwnd) {
    tid := DllCall("GetWindowThreadProcessId", "Ptr", hwnd, "Ptr", 0, "UInt")
    target := FocusedControl(hwnd, tid)
    ime := DllCall("imm32\ImmGetDefaultIMEWnd", "Ptr", target, "Ptr")
    if !ime
        return false
    try {
        SendMessage(0x0283, 6, 1, , "ahk_id " ime, , , , 200)    ; IMC_SETOPENSTATUS: 開く
        SendMessage(0x0283, 2, 25, , "ahk_id " ime, , , , 200)   ; IMC_SETCONVERSIONMODE: ひらがな
        isOpen := SendMessage(0x0283, 5, 0, , "ahk_id " ime, , , , 200)
        mode := SendMessage(0x0283, 1, 0, , "ahk_id " ime, , , , 200)
    } catch
        return false
    return isOpen != 0 && (mode & 1) && (mode & 8)
}

; 入力フォーカスのあるコントロールのスレッドで、日本語の入力言語(0411)が選ばれているか。
; 日本語の入力方式は CorvusSKK だけなので、これで CorvusSKK が選ばれていると判断する。
IsJapaneseLayout(hwnd) {
    tid := DllCall("GetWindowThreadProcessId", "Ptr", hwnd, "Ptr", 0, "UInt")
    focused := FocusedControl(hwnd, tid)
    focusedTid := DllCall("GetWindowThreadProcessId", "Ptr", focused, "Ptr", 0, "UInt")
    layout := DllCall("GetKeyboardLayout", "UInt", focusedTid, "Ptr")
    return (layout & 0xFFFF) = 0x0411
}

FocusedControl(hwnd, tid) {
    info := Buffer(8 + 6 * A_PtrSize + 16, 0)
    NumPut("UInt", info.Size, info)
    if DllCall("GetGUIThreadInfo", "UInt", tid, "Ptr", info) {
        focused := NumGet(info, 8 + A_PtrSize, "Ptr")
        return focused ? focused : hwnd
    }
    return hwnd
}

SelectCorvusSkk(hwnd) {
    manager := ProfileManager()
    jp := DllCall("LoadKeyboardLayoutW", "Str", "00000411", "UInt", 0, "Ptr")
    if !jp
        throw Error("日本語の入力言語を読み込めません")
    rootTid := DllCall("GetWindowThreadProcessId", "Ptr", hwnd, "Ptr", 0, "UInt")
    focused := FocusedControl(hwnd, rootTid)
    PostMessage(0x0050, 0, jp, , "ahk_id " focused)
    Sleep 40
    if DllCall("GetForegroundWindow", "Ptr") != hwnd
        throw Error("切替中に前面アプリが変わりました")
    result := ComCall(3, manager, "UInt", 1, "UShort", 0x0411,
        "Ptr", GuidBuffer("{EAEA0E29-AA1E-48EF-B2DF-46F4E24C6265}"),
        "Ptr", GuidBuffer("{956F14B3-5310-4CEF-9651-26710EB72F3A}"),
        "Ptr", 0, "UInt", 0x20000004, "Int")
    if result != 0
        throw Error(Format("CorvusSKK の選択に失敗: 0x{:08X}", result & 0xFFFFFFFF))
    Sleep 60
}

ProfileManager() {
    return ComObject("{33C53A50-F456-4884-B049-85FD643ECFED}",
        "{71C6E74C-0F28-11D8-A82A-00065B84435C}")
}

GuidBuffer(text) {
    value := Buffer(16, 0)
    if DllCall("ole32\CLSIDFromString", "WStr", text, "Ptr", value, "Int") != 0
        throw Error("Invalid GUID")
    return value
}

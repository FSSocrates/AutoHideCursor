#Requires AutoHotkey v2.0
#SingleInstance Force
#ErrorStdOut

; --- Configuration ---
global IsHidden := false
global BlankCursor := 0

; --- Create blank cursor once ---
CreateBlankCursor()

; --- Hotkeys: Hide cursor when typing ---
keys := "``1234567890-=qwertyuiop[]\asdfghjkl;'zxcvbnm,./"
for k in StrSplit(keys)
    Hotkey "~*" k, HideCursor

; Watch for mouse movement
SetTimer CheckMouseMovement, 50   ; 50ms is usually enough

OnExit (*) => RestoreCursor()

; --- Functions ---
CreateBlankCursor() {
    global BlankCursor
    ; AND mask all 0xFF + XOR mask all 0x00 = fully invisible cursor
    andMask := Buffer(128, 0xFF)
    xorMask := Buffer(128, 0)

    BlankCursor := DllCall("CreateCursor", "Ptr", 0, "Int", 0, "Int", 0, "Int", 32, "Int", 32, "Ptr", andMask, "Ptr", xorMask, "Ptr")
}

HideCursor(*) {
    global IsHidden, BlankCursor

    if IsHidden || !BlankCursor
        return

    ; List of standard system cursor IDs
    cursors := [32512, 32513, 32514, 32515, 32516, 32642, 32643, 32644, 32645, 32646, 32648, 32649, 32650]

    for id in cursors {
        ; We must copy the cursor each time because SetSystemCursor takes ownership
        hCopy := DllCall("CopyImage", "Ptr", BlankCursor, "UInt", 2, "Int", 0, "Int", 0, "UInt", 0, "Ptr")
        DllCall("SetSystemCursor", "Ptr", hCopy, "UInt", id)
    }

    IsHidden := true
}

RestoreCursor() {
    global IsHidden
    if !IsHidden
        return

    DllCall("SystemParametersInfo", "UInt", 0x57, "UInt", 0, "Ptr", 0, "UInt", 0)  ; SPI_SETCURSORS
    IsHidden := false
}

CheckMouseMovement() {
    static LastX := 0, LastY := 0
    MouseGetPos(&x, &y)

    if (Abs(x - LastX) > 2 || Abs(y - LastY) > 2) {
        RestoreCursor()
    }
    LastX := x
    LastY := y
}

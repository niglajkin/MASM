.386
.model flat, stdcall
option casemap:none

include \masm32\include\masm32rt.inc

.const
    IHLAIKIN_ID_EDIT_PASSWORD equ 1200

.data
    IhlaikinMykolaPasswordLine                  db "SomePwd", 0
    IhlaikinMykolaDataDisplayingWinTitle        db "Student Personal Info Window", 0
    IhlaikinMykolaErrorDisplayingWinTitle       db "Error Occured Window", 0

    WhenWrongPswdEnteredErrorMessage            db "Incorrect password has been entered!", 0
    WhenCorrectPswdEnteredInfoMessage           db "Full Name: Ihlakin Mykola Artemovich", 10, \
                                                    "Date of Birth: 19.12.2005", 10, \
                                                    "Last 4 digits of student card: 9085", 0

    IhlaikinEmptyString db 0

.data?
    IhlaikinInputTextField db 64 dup(?)

.code

Ihlaikin_ON_OK_BUTTON_PRESSED_Event         PROTO :DWORD
Ihlaikin_ON_CANCEL_BUTTON_PRESSED_Event     PROTO :DWORD
Ihlaikin_ON_PASSWORD_CORRECT_Event          PROTO :DWORD
Ihlaikin_ON_PASSWORD_INCORRECT_Event        PROTO :DWORD

IhlaikinAskingPasswordWin_Handler proc hIhlaikinWnd:DWORD, uIhlaikinMsg:DWORD, wIhlaikinButtonOptions:DWORD, lIhlaikinParam:DWORD
    .if uIhlaikinMsg == WM_COMMAND
        .if wIhlaikinButtonOptions == IDOK
            invoke Ihlaikin_ON_OK_BUTTON_PRESSED_Event, hIhlaikinWnd
        .elseif wIhlaikinButtonOptions == IDCANCEL
            invoke Ihlaikin_ON_CANCEL_BUTTON_PRESSED_Event, hIhlaikinWnd
        .endif
    .endif
    xor eax, eax
    ret
IhlaikinAskingPasswordWin_Handler endp

Ihlaikin_ON_OK_BUTTON_PRESSED_Event proc hIhlaikinWnd:DWORD
    invoke GetDlgItemText, hIhlaikinWnd, IHLAIKIN_ID_EDIT_PASSWORD, addr IhlaikinInputTextField, 64
    invoke lstrcmp, addr IhlaikinInputTextField, addr IhlaikinMykolaPasswordLine
    .if eax == 0
        invoke Ihlaikin_ON_PASSWORD_CORRECT_Event, hIhlaikinWnd
    .else
        invoke Ihlaikin_ON_PASSWORD_INCORRECT_Event, hIhlaikinWnd
    .endif
    ret
Ihlaikin_ON_OK_BUTTON_PRESSED_Event endp

Ihlaikin_ON_CANCEL_BUTTON_PRESSED_Event proc hIhlaikinWnd:DWORD
    push 0
    push hIhlaikinWnd
    call EndDialog
    ret
Ihlaikin_ON_CANCEL_BUTTON_PRESSED_Event endp

Ihlaikin_ON_PASSWORD_CORRECT_Event proc hIhlaikinWnd:DWORD
    push MB_OK
    push offset IhlaikinMykolaDataDisplayingWinTitle
    push offset WhenCorrectPswdEnteredInfoMessage
    push hIhlaikinWnd
    call MessageBox

    push 0
    push hIhlaikinWnd
    call EndDialog
    ret
Ihlaikin_ON_PASSWORD_CORRECT_Event endp

Ihlaikin_ON_PASSWORD_INCORRECT_Event proc hIhlaikinWnd:DWORD
    push MB_ICONERROR
    push offset IhlaikinMykolaErrorDisplayingWinTitle
    push offset WhenWrongPswdEnteredErrorMessage
    push hIhlaikinWnd
    call MessageBox

    push offset IhlaikinEmptyString
    push IHLAIKIN_ID_EDIT_PASSWORD
    push hIhlaikinWnd
    call SetDlgItemText

    ret
Ihlaikin_ON_PASSWORD_INCORRECT_Event endp

IhlaikinMykolaProgramMain_Label:

    Dialog "Lab 3 | Password Request Window | Without XOR", "Times New Roman", 12, \
        WS_SYSMENU or WS_OVERLAPPED or DS_CENTER, \
        4, 20, 20, 315, 100, 4466

    DlgStatic "Please, enter your password here", SS_CENTER, 7, 14, 300, 14, 445
    DlgEdit WS_BORDER, 52, 35, 210, 12, IHLAIKIN_ID_EDIT_PASSWORD
    DlgButton "Cancel", WS_TABSTOP, 80, 60, 49, 14, IDCANCEL
    DlgButton "OK",     WS_TABSTOP, 186, 60, 49, 14, IDOK

    CallModalDialog 0, 0, IhlaikinAskingPasswordWin_Handler, NULL

    invoke ExitProcess, 0

end IhlaikinMykolaProgramMain_Label
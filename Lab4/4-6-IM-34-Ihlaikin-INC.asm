.386
.model flat, stdcall
option casemap:none

include \masm32\include\masm32rt.inc
include 4-6-IM-34-Ihlaikin.inc

.const
    IHLAIKIN_ID_EDIT_PASSWORD equ 1200

.data
    ; Encrypted password and key (7 chars)
    IhlaikinMykolaPasswordEncoded     db "gADF{FB", 0
    IhlaikinKeyString                 db "4.)#+1&", 0

    ; Message box titles
    IhlaikinMykolaDataWinTitle       db "Student Info", 0
    IhlaikinMykolaErrorWinTitle      db "Access Denied", 0

    ; Messages
    IhlaikinMykolaWrongPasswordMsg   db "Incorrect password entered!", 0
    IhlaikinMykolaNameMsg            db "Full Name: Ihlakin Mykola Artemovich", 0
    IhlaikinMykolaBirthDateMsg       db "Date of Birth: 19.12.2005", 0
    IhlaikinMykolaStudentCardMsg     db "Last 4 digits of student card: 9085", 0

    ; Used to clear input field
    IhlaikinEmptyString db 0

.data?
    IhlaikinInputTextField db 64 dup(?)
    IhlaikinXorBuffer      db 64 dup(?)

.code

IhlaikinAskingPasswordWin_Handler proc hIhlaikinWnd:DWORD, uIhlaikinMsg:DWORD, wIhlaikinButtonOptions:DWORD, lIhlaikinParam:DWORD
    .if uIhlaikinMsg == WM_COMMAND
        .if wIhlaikinButtonOptions == IDOK
            invoke GetDlgItemText, hIhlaikinWnd, IHLAIKIN_ID_EDIT_PASSWORD, offset IhlaikinInputTextField, 64

            IhlaikinEncryptInput_Macro IhlaikinInputTextField, IhlaikinKeyString, IhlaikinXorBuffer

            IhlaikinComparePassword_Macro IhlaikinXorBuffer, IhlaikinMykolaPasswordEncoded

        .elseif wIhlaikinButtonOptions == IDCANCEL
            IhlaikinEndDialog_Macro
        .endif
    .endif
    xor eax, eax
    ret
IhlaikinAskingPasswordWin_Handler endp

IhlaikinShowModalDialog_Procedure proc 
    Dialog "Lab 4 | Password Check with Macros", "Consolas", 12, \
        WS_SYSMENU or WS_OVERLAPPED or DS_CENTER, \
        4, 20, 20, 315, 100, 4466

    DlgStatic "Please, enter your password:", SS_CENTER, 7, 14, 300, 14, 445
    DlgEdit WS_BORDER, 52, 35, 210, 12, IHLAIKIN_ID_EDIT_PASSWORD
    DlgButton "Cancel", WS_TABSTOP, 80, 60, 49, 14, IDCANCEL
    DlgButton "OK",     WS_TABSTOP, 186, 60, 49, 14, IDOK

    CallModalDialog 0, 0, IhlaikinAskingPasswordWin_Handler, NULL
    ret
IhlaikinShowModalDialog_Procedure endp

IhlaikinMykolaProgramMain_Label:
    call IhlaikinShowModalDialog_Procedure
    invoke ExitProcess, 0
end IhlaikinMykolaProgramMain_Label
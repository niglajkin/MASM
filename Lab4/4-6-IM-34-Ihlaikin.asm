.386
.model flat, stdcall
option casemap:none

include \masm32\include\masm32rt.inc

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

; -----------------------------------
; Additional Macros (Support)
; -----------------------------------

IhlaikinEndDialog_Macro MACRO
    ;; Ends the modal dialog
    push 0
    push hIhlaikinWnd
    call EndDialog
ENDM

IhlaikinClearEditField_Macro MACRO
    ;; Clears the password input field
    push offset IhlaikinEmptyString
    push IHLAIKIN_ID_EDIT_PASSWORD
    push hIhlaikinWnd
    call SetDlgItemText
ENDM

; -----------------------------------
; Required Macros (Lab 4)
; -----------------------------------

IhlaikinShowMessage_Macro MACRO ihlaikinMessageLbl, ihlaikinTitleLbl, ihlaikinBoxType
    ;; Calls MessageBox tied to current dialog window
    push ihlaikinBoxType
    push offset ihlaikinTitleLbl
    push offset ihlaikinMessageLbl 
    push hIhlaikinWnd
    call MessageBox ; Macro 1: Show single line of info
ENDM

IhlaikinEncryptInput_Macro MACRO ihlaikinInputLbl, ihlaikinKeyLbl, ihlaikinResultLbl
    ;; Encrypt input with XOR
    push esi
    push edi
    push edx

    mov esi, offset ihlaikinInputLbl
    mov edi, offset ihlaikinKeyLbl
    mov edx, offset ihlaikinResultLbl
    xor ecx, ecx

IhlaikinXorLoop:
    mov al, [esi + ecx]
    cmp al, 0
    je IhlaikinXorDone
    xor al, [edi + ecx] ; Macro 2: XOR each character with matching key character
    mov [edx + ecx], al
    inc ecx
    jmp IhlaikinXorLoop

IhlaikinXorDone:
    mov byte ptr [edx + ecx], 0

    pop edx
    pop edi
    pop esi
ENDM

IhlaikinComparePassword_Macro MACRO ihlaikinEncryptedInputLbl, ihlaikinStoredPwdLbl
    ;; Compare encrypted input with stored encrypted password and display data or error
LOCAL __ihlWhenPwdCorrect, __ihlWhenPwdIncorrect, __ihlWhenDone
    invoke lstrcmp, offset ihlaikinEncryptedInputLbl, offset ihlaikinStoredPwdLbl
    .if eax == 0
        jmp __ihlWhenPwdCorrect
    .else
        jmp __ihlWhenPwdIncorrect
    .endif

__ihlWhenPwdCorrect:  ; Macro 3: Show personal data
    IhlaikinShowMessage_Macro  IhlaikinMykolaNameMsg, IhlaikinMykolaDataWinTitle, MB_OK
    IhlaikinShowMessage_Macro  IhlaikinMykolaBirthDateMsg, IhlaikinMykolaDataWinTitle, MB_OK
    IhlaikinShowMessage_Macro  IhlaikinMykolaStudentCardMsg, IhlaikinMykolaDataWinTitle, MB_OK

    IhlaikinEndDialog_Macro
    jmp __ihlWhenDone

__ihlWhenPwdIncorrect: ; Macro 3: Show error and clear input
    IhlaikinShowMessage_Macro IhlaikinMykolaWrongPasswordMsg, IhlaikinMykolaErrorWinTitle, MB_ICONERROR
    IhlaikinClearEditField_Macro

__ihlWhenDone:
ENDM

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
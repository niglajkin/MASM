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

__ihlWhenPwdCorrect: ; Macro 3: Show personal data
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
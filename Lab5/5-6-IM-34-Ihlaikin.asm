.386
.model flat, stdcall
option casemap:none

include \masm32\include\masm32rt.inc

.data

IhlaikinNumbersA_Array        dd  8, 16, -4, -12, 4
IhlaikinNumbersC_Array        dd  2, 126,  4, -100, 4
IhlaikinNumbersD_Array        dd  2,  3,  2,  -98, 5

    IhlaikinCaseCounter_Integer   dd  LENGTHOF IhlaikinNumbersA_Array

    IhlaikinNumerator_Integer     dd ?
    IhlaikinDenominator_Integer   dd ?
    IhlaikinIntermediate_Integer  dd ?
    IhlaikinFinalResult_Integer   dd ?

    IhlaikinMessageBuffer_Buffer  db 512 dup(0)

    IhlaikinFormatEven_String     db "Formula: (-2 * c + d * 82) / (a / 4 - 1)",13,10,13,10,\
                                   "a = %d, c = %d, d = %d",13,10,13,10,\
                                   "Expression: (-2 * %d + %d * 82) / (%d / 4 - 1)",13,10,13,10,\
                                   "Intermediate Result: %d",13,10,\
                                   "As %d is even number let's divide it by 2",13,10,\
                                   "Final Result: %d",0

    IhlaikinFormatOdd_String      db "Formula: (-2 * c + d * 82) / (a / 4 - 1)",13,10,13,10,\
                                   "a = %d, c = %d, d = %d",13,10,13,10,\
                                   "Expression: (-2 * %d + %d * 82) / (%d / 4 - 1)",13,10,13,10,\
                                   "Intermediate Result: %d",13,10,\
                                   "As %d is odd number let's multiply it by 5",13,10,\
                                   "Final Result: %d",0

    IhlaikinFormatZeroDivision_String db "Formula: (-2 * c + d * 82) / (a / 4 - 1)",13,10,13,10,\
                                       "a = %d, c = %d, d = %d",13,10,13,10,\
                                       "Expression: (-2 * %d + %d * 82)/(%d / 4 - 1)",13,10,13,10,\
                                       "Cannot divide by zero",0

.code

IhlaikinComputeIntermediate_Procedure PROTO
IhlaikinAdjustResult_Procedure       PROTO
IhlaikinShowMessageBox_Procedure     PROTO

IhlaikinComputeIntermediate_Procedure PROC
    push    ebx
    mov     eax, IhlaikinNumbersC_Array[esi*4]
    imul    eax, -2
    mov     IhlaikinNumerator_Integer, eax

    mov     eax, IhlaikinNumbersD_Array[esi*4]
    imul    eax, 82
    add     IhlaikinNumerator_Integer, eax

    mov     eax, IhlaikinNumbersA_Array[esi*4]
    cdq
    mov     ebx, 4
    idiv    ebx
    sub     eax, 1
    mov     IhlaikinDenominator_Integer, eax

    cmp     eax, 0
    je      NoDivision

    mov     eax, IhlaikinNumerator_Integer
    cdq
    mov     ebx, IhlaikinDenominator_Integer
    idiv    ebx
    mov     IhlaikinIntermediate_Integer, eax

NoDivision:
    pop     ebx
    ret
IhlaikinComputeIntermediate_Procedure ENDP

IhlaikinAdjustResult_Procedure PROC
    push    ebx
    cmp     IhlaikinDenominator_Integer, 0
    je      SkipAdjustment

    mov     eax, IhlaikinIntermediate_Integer
    test    eax, 1
    jnz     MultiplyOdd

    mov     ebx, 2
    cdq
    idiv    ebx
    mov     IhlaikinFinalResult_Integer, eax
    pop     ebx
    ret

MultiplyOdd:
    imul    eax, eax, 5
    mov     IhlaikinFinalResult_Integer, eax
    pop     ebx
    ret

SkipAdjustment:
    mov     IhlaikinFinalResult_Integer, 0
    pop     ebx
    ret
IhlaikinAdjustResult_Procedure ENDP

IhlaikinShowMessageBox_Procedure PROC
    push    ebx
    cmp     IhlaikinDenominator_Integer, 0
    je      ShowZero

    test    IhlaikinIntermediate_Integer, 1
    jnz     ShowOdd

    invoke wsprintf, addr IhlaikinMessageBuffer_Buffer, addr IhlaikinFormatEven_String, \
        IhlaikinNumbersA_Array[esi*4], IhlaikinNumbersC_Array[esi*4], IhlaikinNumbersD_Array[esi*4], \
        IhlaikinNumbersC_Array[esi*4], IhlaikinNumbersD_Array[esi*4], IhlaikinNumbersA_Array[esi*4], \
        IhlaikinIntermediate_Integer, IhlaikinIntermediate_Integer, IhlaikinFinalResult_Integer
    jmp ShowIt

ShowOdd:
    invoke wsprintf, addr IhlaikinMessageBuffer_Buffer, addr IhlaikinFormatOdd_String, \
        IhlaikinNumbersA_Array[esi*4], IhlaikinNumbersC_Array[esi*4], IhlaikinNumbersD_Array[esi*4], \
        IhlaikinNumbersC_Array[esi*4], IhlaikinNumbersD_Array[esi*4], IhlaikinNumbersA_Array[esi*4], \
        IhlaikinIntermediate_Integer, IhlaikinIntermediate_Integer, IhlaikinFinalResult_Integer
    jmp ShowIt

ShowZero:
    invoke wsprintf, addr IhlaikinMessageBuffer_Buffer, addr IhlaikinFormatZeroDivision_String, \
        IhlaikinNumbersA_Array[esi*4], IhlaikinNumbersC_Array[esi*4], IhlaikinNumbersD_Array[esi*4], \
        IhlaikinNumbersC_Array[esi*4], IhlaikinNumbersD_Array[esi*4], IhlaikinNumbersA_Array[esi*4]

ShowIt:
    invoke MessageBox, NULL, addr IhlaikinMessageBuffer_Buffer, chr$("Result"), MB_OK
    pop ebx
    ret
IhlaikinShowMessageBox_Procedure ENDP

IhlaikinEntryPoint:
    xor     esi, esi
IhlaikinLoopStart_Label:
    call    IhlaikinComputeIntermediate_Procedure
    call    IhlaikinAdjustResult_Procedure
    call    IhlaikinShowMessageBox_Procedure
    inc     esi
    dec     DWORD PTR [IhlaikinCaseCounter_Integer]
    jnz     IhlaikinLoopStart_Label
    invoke  ExitProcess, 0
end IhlaikinEntryPoint
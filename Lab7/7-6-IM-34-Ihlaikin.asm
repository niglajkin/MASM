.386
.model flat, stdcall
option casemap:none

include \masm32\include\masm32rt.inc
includelib \masm32\lib\msvcrt.lib

EXTERN  sprintf : PROC
EXTERN  IhlaikinCalculateDeterminator_PublicAndExtern : PROTO
EXTERN  IhlaikinDenominatorPart3Result_Buffer : REAL10

PUBLIC  IhlaikinValuesOfAArray
PUBLIC  IhlaikinValuesOfBArray
PUBLIC  IhlaikinFormulaConstFour
PUBLIC  IhlaikinCurrentA_Value
PUBLIC  IhlaikinCurrentB_Value
PUBLIC  IhlaikinDivisionByZero_Flag

.data
IhlaikinDecimalFormatStr         db "%.10f",0

IhlaikinValuesOfAArray           dq 4.25 , 9.68 , 10.11, 7.65 , 7.24
IhlaikinValuesOfBArray           dq 0.50 , 2.13 , 2.85, 2.34 , 1.81
IhlaikinValuesOfCArray           dq 1.23 , 26.55, 21.15, 26.47, 1.22
IhlaikinValuesOfDArray           dq 2.30 , 3.11 , 2.76, 2.55 , 2.37

IhlaikinFormulaConstTwo          dq -2.0
IhlaikinFormulaConstFiftyThree   dq 53.0
IhlaikinFormulaConstFour         dq 4.0

IhlaikinFormatValid_String db \
 "Formula: (-2 * c - sin(a / d) + 53) / (a / 4 - b)",13,10,\
 "a = %s",13,10,"b = %s",13,10,"c = %s",13,10,"d = %s",13,10,13,10,\
 "Expression: (-2 * %s - sin(%s / %s) + 53) / (%s / 4 - %s)",13,10,\
 "%s",0

IhlaikinFormatZeroDiv_String db \
 "Formula: (-2 * c - sin(a / d) + 53) / (a / 4 - b)",13,10,\
 "You cannot divide by zero!",0

.data?
IhlaikinCurrentIndex_Var         dd ?
IhlaikinCurrentA_Value           dq ?
IhlaikinCurrentB_Value           dq ?

IhlaikinNumeratorPart1Result_Buffer dt ?
IhlaikinNumeratorPart2Result_Buffer dt ?

IhlaikinFinalResult_Buffer       dq ?
IhlaikinDivisionByZero_Flag      dd ?

IhlaikinTemporaryBuffer dt ?

IhlaikinTempResultStr            db 64  dup(?)
IhlaikinDisplayBuffer            db 256 dup(?)
IhlaikinTempAStr_Buffer          db 64  dup(?)
IhlaikinTempBStr_Buffer          db 64  dup(?)
IhlaikinTempCStr_Buffer          db 64  dup(?)
IhlaikinTempDStr_Buffer          db 64  dup(?)

.code



; Part 1: -2 * c (register params/result)
IhlaikinCalculateNumeratorFirstPart_Registers PROC
    finit
    fld  qword ptr [ebx]
    fmul IhlaikinFormulaConstTwo
    fstp IhlaikinTemporaryBuffer
    lea  eax, IhlaikinTemporaryBuffer
    ret
IhlaikinCalculateNumeratorFirstPart_Registers ENDP

; Part 2: -sin(a/d) + 53 (stack params/result)
IhlaikinCalculateNumeratorSecondPart_Stack PROC
    push ebp
    mov  ebp, esp

    mov  eax, [ebp+8]
    mov  edx, [ebp+12]

    fld  qword ptr [eax]
    fld  qword ptr [edx]
    fdiv
    fsin
    fchs
    fld  IhlaikinFormulaConstFiftyThree
    fadd

    pop  ebp
    ret 8
IhlaikinCalculateNumeratorSecondPart_Stack ENDP

IhlaikinCalculateFinalResult PROC
    finit

    mov  IhlaikinDivisionByZero_Flag, 0

    fld  IhlaikinDenominatorPart3Result_Buffer
    ftst
    fstsw ax
    sahf
    je   DivZero

    fld IhlaikinNumeratorPart1Result_Buffer
    fld IhlaikinNumeratorPart2Result_Buffer
    fadd

    fld IhlaikinDenominatorPart3Result_Buffer
    fdiv                         

    fstp IhlaikinFinalResult_Buffer
    ret
    
DivZero:
    mov  IhlaikinDivisionByZero_Flag, 1
    ret
IhlaikinCalculateFinalResult ENDP

IhlaikinDisplayCurrentResultsWithMB PROC
    invoke FloatToStr, IhlaikinValuesOfAArray[esi*8], addr IhlaikinTempAStr_Buffer
    invoke FloatToStr, IhlaikinValuesOfBArray[esi*8], addr IhlaikinTempBStr_Buffer
    invoke FloatToStr, IhlaikinValuesOfCArray[esi*8], addr IhlaikinTempCStr_Buffer
    invoke FloatToStr, IhlaikinValuesOfDArray[esi*8], addr IhlaikinTempDStr_Buffer

    .if IhlaikinDivisionByZero_Flag
        invoke wsprintf, addr IhlaikinDisplayBuffer, addr IhlaikinFormatZeroDiv_String
    .else
        push dword ptr [IhlaikinFinalResult_Buffer+4]
        push dword ptr [IhlaikinFinalResult_Buffer]
        push offset IhlaikinDecimalFormatStr
        push offset IhlaikinTempResultStr
        call sprintf
        add esp, 16

        invoke wsprintf, addr IhlaikinDisplayBuffer, addr IhlaikinFormatValid_String, \
               addr IhlaikinTempAStr_Buffer, addr IhlaikinTempBStr_Buffer, \
               addr IhlaikinTempCStr_Buffer, addr IhlaikinTempDStr_Buffer, \
               addr IhlaikinTempCStr_Buffer, addr IhlaikinTempAStr_Buffer, \
               addr IhlaikinTempDStr_Buffer, addr IhlaikinTempAStr_Buffer, \
               addr IhlaikinTempBStr_Buffer, addr IhlaikinTempResultStr
    .endif

    invoke MessageBox, NULL, addr IhlaikinDisplayBuffer, chr$("Lab 7 | Calculations"), MB_OK
    ret
IhlaikinDisplayCurrentResultsWithMB ENDP

; Main loop
IhlaikinCalculationsMainLoop PROC
    xor esi, esi
NextCalc:
    ; Part-1 proc call
    lea   ebx, IhlaikinValuesOfCArray[esi*8]
    call  IhlaikinCalculateNumeratorFirstPart_Registers
    fld   tbyte ptr [eax]
    fstp  tbyte ptr IhlaikinNumeratorPart1Result_Buffer

    ; Part-2 proc call
    lea   eax, IhlaikinValuesOfAArray[esi*8]
    lea   edx, IhlaikinValuesOfDArray[esi*8]
    push  edx
    push  eax
    call  IhlaikinCalculateNumeratorSecondPart_Stack
    fstp  tbyte ptr IhlaikinNumeratorPart2Result_Buffer

    ; Part-3 proc call
    fld   qword ptr IhlaikinValuesOfAArray[esi*8]
    fstp  IhlaikinCurrentA_Value
    fld   qword ptr IhlaikinValuesOfBArray[esi*8]
    fstp  IhlaikinCurrentB_Value
    call  IhlaikinCalculateDeterminator_PublicAndExtern

    ; Full-expresion and display proc's call
    call IhlaikinCalculateFinalResult
    call  IhlaikinDisplayCurrentResultsWithMB

    inc esi
    cmp esi, 5
    jl NextCalc
    ret
IhlaikinCalculationsMainLoop ENDP


IhlaikinSevenLabEntryPointLabel PROC
    call IhlaikinCalculationsMainLoop
    invoke ExitProcess, 0
IhlaikinSevenLabEntryPointLabel ENDP

END IhlaikinSevenLabEntryPointLabel
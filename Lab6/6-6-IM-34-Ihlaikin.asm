.386
.model flat, stdcall
option casemap:none

include \masm32\include\masm32rt.inc
includelib \masm32\lib\msvcrt.lib

extrn sprintf :PROC                     

.data
IhlaikinDecimalFormatStr          db "%.10f",0

IhlaikinValuesOfAArray            dq 4.25 , 9.68 , 10.11, 7.65 , 7.24
IhlaikinValuesOfBArray            dq 0.50 , 2.13 , 2.85, 2.34 , 1.81
IhlaikinValuesOfCArray            dq 1.23 , 26.55, 21.15, 26.47, 1.22
IhlaikinValuesOfDArray            dq 2.30 , 3.11 , 2.76, 2.55 , 2.37


IhlaikinFormulaConstTwo           dq 2.00
IhlaikinFormulaConstFour          dq 4.00
IhlaikinFormulaConstFiftyThree    dq 53.00

IhlaikinFormatValid_String db \
 "Formula: (-2 * c - sin(a / d) + 53) / (a / 4 - b)",13,10,13,10,\
 "a = %s",13,10,"b = %s",13,10,"c = %s",13,10,"d = %s",13,10,13,10,\
 "Expression: (-2 * %s - sin(%s / %s) + 53) / (%s / 4 - %s) =",13,10,\
 "%s",0

IhlaikinFormatZeroDiv_String db \
 "Formula: (-2 * c - sin(a / d) + 53) / (a / 4 - b)",13,10,13,10,\
 "a = %s",13,10,"b = %s",13,10,"c = %s",13,10,"d = %s",13,10,13,10,\
 "Expression: (-2 * %s - sin(%s / %s ) + 53) / (%s / 4 - %s)",13,10,\
 "You cannot divide by zero!",0

.data?

IhlaikinTempAStr_Buffer           db 64 dup(?)
IhlaikinTempBStr_Buffer           db 64 dup(?)
IhlaikinTempCStr_Buffer           db 64 dup(?)
IhlaikinTempDStr_Buffer           db 64 dup(?)
IhlaikinTempResultStr_Buffer      db 64 dup(?)
IhlaikinDisplayBuffer             db 512 dup(?)

IhlaikinIntermediateNum_Buffer        dt ?
IhlaikinIntermediateDet_Buffer        dt ?
IhlaikinIntermediateTempADivD_Buffer  dt ?

IhlaikinFinalResult_Buffer        dq ?
IhlaikinDivisionByZero_Flag       dd ?

.code

IhlaikinComputeNumerator_Procedure PROC
    finit
    fld  IhlaikinValuesOfAArray[esi*8]
    fdiv IhlaikinValuesOfDArray[esi*8]
    fstp IhlaikinIntermediateTempADivD_Buffer

    fld  IhlaikinValuesOfCArray[esi*8]
    fmul IhlaikinFormulaConstTwo
    fchs

    fld  IhlaikinIntermediateTempADivD_Buffer
    fsin
    fsub

    fld  IhlaikinFormulaConstFiftyThree
    fadd
    fstp IhlaikinIntermediateNum_Buffer
    ret
IhlaikinComputeNumerator_Procedure ENDP

IhlaikinComputeDenominator_Procedure PROC
    fld  IhlaikinValuesOfAArray[esi*8]
    fdiv IhlaikinFormulaConstFour
    fld  IhlaikinValuesOfBArray[esi*8]
    fsub
    fstp IhlaikinIntermediateDet_Buffer
    ret
IhlaikinComputeDenominator_Procedure ENDP

IhlaikinEvaluateExpression_Procedure PROC
    finit
    mov  IhlaikinDivisionByZero_Flag, 0

    fld  IhlaikinIntermediateDet_Buffer
    ftst
    fstsw ax
    sahf
    je   DenZero

    fld  IhlaikinIntermediateNum_Buffer
    fld  IhlaikinIntermediateDet_Buffer
    fdiv
    fstp IhlaikinFinalResult_Buffer
    ret
DenZero:
    mov  IhlaikinDivisionByZero_Flag, 1
    ret
IhlaikinEvaluateExpression_Procedure ENDP

IhlaikinDisplayCalculationMsgBox_Procedure PROC
    invoke FloatToStr, IhlaikinValuesOfAArray[esi*8], addr IhlaikinTempAStr_Buffer
    invoke FloatToStr, IhlaikinValuesOfBArray[esi*8], addr IhlaikinTempBStr_Buffer
    invoke FloatToStr, IhlaikinValuesOfCArray[esi*8], addr IhlaikinTempCStr_Buffer
    invoke FloatToStr, IhlaikinValuesOfDArray[esi*8], addr IhlaikinTempDStr_Buffer

    cmp   IhlaikinDivisionByZero_Flag, 1
    je    ZeroDiv

    push  dword ptr [IhlaikinFinalResult_Buffer+4]
    push  dword ptr [IhlaikinFinalResult_Buffer]
    push  offset IhlaikinDecimalFormatStr
    push  offset IhlaikinTempResultStr_Buffer
    call  sprintf
    add   esp, 16

    invoke wsprintf, addr IhlaikinDisplayBuffer, addr IhlaikinFormatValid_String,\
           addr IhlaikinTempAStr_Buffer, addr IhlaikinTempBStr_Buffer,\
           addr IhlaikinTempCStr_Buffer, addr IhlaikinTempDStr_Buffer,\
           addr IhlaikinTempCStr_Buffer, addr IhlaikinTempAStr_Buffer,\
           addr IhlaikinTempDStr_Buffer, addr IhlaikinTempAStr_Buffer,\
           addr IhlaikinTempBStr_Buffer, addr IhlaikinTempResultStr_Buffer
    jmp   ShowMsg

ZeroDiv:
    invoke wsprintf, addr IhlaikinDisplayBuffer, addr IhlaikinFormatZeroDiv_String,\
           addr IhlaikinTempAStr_Buffer, addr IhlaikinTempBStr_Buffer,\
           addr IhlaikinTempCStr_Buffer, addr IhlaikinTempDStr_Buffer,\
           addr IhlaikinTempCStr_Buffer, addr IhlaikinTempAStr_Buffer,\
           addr IhlaikinTempDStr_Buffer, addr IhlaikinTempAStr_Buffer,\
           addr IhlaikinTempBStr_Buffer
ShowMsg:
    invoke MessageBox, NULL, addr IhlaikinDisplayBuffer, chr$("Lab 6 | Calculations"), MB_OK
    ret
IhlaikinDisplayCalculationMsgBox_Procedure ENDP

IhlaikinProgramLogicManager PROC
    xor  esi, esi
NextSet:
    call IhlaikinComputeNumerator_Procedure
    call IhlaikinComputeDenominator_Procedure
    call IhlaikinEvaluateExpression_Procedure
    call IhlaikinDisplayCalculationMsgBox_Procedure
    inc  esi
    cmp  esi, 5
    jl   NextSet
    invoke ExitProcess, 0
IhlaikinProgramLogicManager ENDP

IhlaikinProgramEntryPoint:
    call IhlaikinProgramLogicManager
end IhlaikinProgramEntryPoint
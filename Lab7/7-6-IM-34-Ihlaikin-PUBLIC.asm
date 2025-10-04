.386
.model flat, stdcall
option casemap:none

include \masm32\include\masm32rt.inc

EXTERN IhlaikinCurrentA_Value      :QWORD
EXTERN IhlaikinCurrentB_Value      :QWORD
EXTERN IhlaikinFormulaConstFour    :QWORD

PUBLIC IhlaikinDenominatorPart3Result_Buffer
PUBLIC IhlaikinCalculateDeterminator_PublicAndExtern

.data?
IhlaikinDenominatorPart3Result_Buffer dt ?

.code
; Part 3:  a/4 –  b (public/extern params/result)
IhlaikinCalculateDeterminator_PublicAndExtern PROC
    finit
    fld  IhlaikinCurrentA_Value
    fdiv IhlaikinFormulaConstFour     
    fld  IhlaikinCurrentB_Value       
    fsub                                        
    fstp IhlaikinDenominatorPart3Result_Buffer
    ret
IhlaikinCalculateDeterminator_PublicAndExtern ENDP
END
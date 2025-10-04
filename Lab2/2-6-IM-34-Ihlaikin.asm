.386
.model flat, stdcall

include \masm32\include\masm32rt.inc

option casemap:none

.data

    ; Date     - 19.12.2005
    ; N        - 9085
               
    ; A        - 19
    ; B        - 1912
    ; C        - 19122005
    ; D        - 0,002
    ; E        - 0,210
    ; F        - 2104,788

    IhlaikinMykolaWindowTitle db "Lab 2. Ihlakin Mykola Artemovich IM-34", 0

    IhlaikinMykolaWindowContent db \
    "Student: Ihlaikin Mykola Artemovich (IM-34)", 10, \
    "Date of Birth (ddmmyyyy): %s", 10, \
    "Student Card (Last 4 digits): 9085", 10, 10, \
    "======= Constants ========", 10, \
    "A  = %d", 9, "-A = %d", 10, \
    "B  = %d", 9, "-B = %d", 10, \
    "C  = %d", 9, "-C = %d", 10, \
    "D  = %s", 9, "-D = %s", 10, \
    "E  = %s", 9, "-E = %s", 10, \
    "F  = %s", 9, "-F = %s", 10, \
    "======================", 0

    ; Birth date
    Ihlaikin_DDMMYYYY_Number_AsString db "19122005", 0

    ; Byte A | -A
    Ihlakin_POS_A_AsByte db 19
    Ihlakin_NEG_A_AsByte db -19

    ; Word A, B | -A, -B
    Ihlaikin_POS_A_AsWord dw 19
    Ihlaikin_NEG_A_AsWord dw -19

    Ihlaikin_POS_B_AsWord dw 1912
    Ihlaikin_NEG_B_AsWord dw -1912

    ; ShortInt A, B, C | -A, -B, -C
    Ihlaikin_POS_A_AsShortInt dd 19
    Ihlaikin_NEG_A_AsShortInt dd -19

    Ihlaikin_POS_B_AsShortInt dd 1912
    Ihlaikin_NEG_B_AsShortInt dd -1912

    Ihlaikin_POS_C_AsShortInt dd 19122005
    Ihlaikin_NEG_C_AsShortInt dd -19122005

    ; LongInt A, B, C | -A, -B, -C
    Ihlaikin_POS_A_AsLongInt dq 19
    Ihlaikin_NEG_A_AsLongInt dq -19

    Ihlaikin_POS_B_AsLongInt dq 1912
    Ihlaikin_NEG_B_AsLongInt dq -1912

    Ihlaikin_POS_C_AsLongInt dq 19122005
    Ihlaikin_NEG_C_AsLongInt dq -19122005

    ; Single D | -D 
    Ihlaikin_POS_D_AsSingle dd 0.002
    Ihlaikin_NEG_D_AsSingle dd -0.002

    ; Double E | -E
    Ihlaikin_POS_E_AsDouble dq 0.210
    Ihlaikin_NEG_E_AsDouble dq -0.210

    ; Extended F | -F
    Ihlaikin_POS_F_AsExtended dt 2104.788
    Ihlaikin_NEG_F_AsExtended dt -2104.788

    ; Double D, F | -D, -F (FloatToStr2)
    Ihlaikin_POS_D_AsDouble dq 0.002
    Ihlaikin_NEG_D_AsDouble dq -0.002
    Ihlaikin_POS_F_AsDouble dq 2104.788
    Ihlaikin_NEG_F_AsDouble dq -2104.788


.data?
    ; Buffer for full message text
    IhlaikinMykolaWindowBuffer db 512 dup(?)

    ; Buffers for floating-point numbers (after converting to strings)
    Ihlaikin_POS_D_StringBuffer db 32 dup(?)
    Ihlaikin_NEG_D_StringBuffer db 32 dup(?)

    Ihlaikin_POS_E_StringBuffer db 32 dup(?)
    Ihlaikin_NEG_E_StringBuffer db 32 dup(?)

    Ihlaikin_POS_F_StringBuffer db 64 dup(?)
    Ihlaikin_NEG_F_StringBuffer db 64 dup(?)


.code

IhlaikinMykolaSecondLabEntryPoint:

invoke FloatToStr2, Ihlaikin_POS_D_AsDouble, addr Ihlaikin_POS_D_StringBuffer
invoke FloatToStr2, Ihlaikin_NEG_D_AsDouble, addr Ihlaikin_NEG_D_StringBuffer

invoke FloatToStr2, Ihlaikin_POS_E_AsDouble, addr Ihlaikin_POS_E_StringBuffer
invoke FloatToStr2, Ihlaikin_NEG_E_AsDouble, addr Ihlaikin_NEG_E_StringBuffer

invoke FloatToStr2, Ihlaikin_POS_F_AsDouble, addr Ihlaikin_POS_F_StringBuffer
invoke FloatToStr2, Ihlaikin_NEG_F_AsDouble, addr Ihlaikin_NEG_F_StringBuffer


invoke wsprintf, addr IhlaikinMykolaWindowBuffer,
addr IhlaikinMykolaWindowContent,
addr Ihlaikin_DDMMYYYY_Number_AsString,
Ihlaikin_POS_A_AsShortInt, Ihlaikin_NEG_A_AsShortInt,
Ihlaikin_POS_B_AsShortInt, Ihlaikin_NEG_B_AsShortInt,
Ihlaikin_POS_C_AsShortInt, Ihlaikin_NEG_C_AsShortInt,
addr Ihlaikin_POS_D_StringBuffer, addr Ihlaikin_NEG_D_StringBuffer,
addr Ihlaikin_POS_E_StringBuffer, addr Ihlaikin_NEG_E_StringBuffer,
addr Ihlaikin_POS_F_StringBuffer, addr Ihlaikin_NEG_F_StringBuffer


invoke MessageBox, NULL, addr IhlaikinMykolaWindowBuffer, addr IhlaikinMykolaWindowTitle, MB_OK

invoke ExitProcess, 0

end IhlaikinMykolaSecondLabEntryPoint
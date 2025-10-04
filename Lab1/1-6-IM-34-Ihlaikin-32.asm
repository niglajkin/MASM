.386
.model flat, stdcall
option casemap:none

include \masm32\include\windows.inc
include \masm32\include\kernel32.inc
includelib \masm32\lib\kernel32.lib
include \masm32\include\user32.inc
includelib \masm32\lib\user32.lib

.data
IhlaikinMykolaPersonalInfo db "Full Name: Ihlaikin Mykola Artemovich", 13, 10, \
    "Date of Birth: 19.12.2005", 13, 10, \
    "Last 4 digits of card: 9085", 0

IhlaikinMykolaMessageWindowTitle db "Student Data Window (32-bit)", 0

.code

MykolaArtemovichEntryPoint:
    call IhlaikinMykolaShowMessageBoxProcedure
    call IhlakinMykolaCloseProcessProcedure

IhlaikinMykolaShowMessageBoxProcedure:
    invoke MessageBox, NULL, addr IhlaikinMykolaPersonalInfo, addr IhlaikinMykolaMessageWindowTitle, MB_OK
    ret

IhlakinMykolaCloseProcessProcedure:
    invoke ExitProcess, 0

end MykolaArtemovichEntryPoint


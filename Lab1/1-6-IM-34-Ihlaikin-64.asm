OPTION DOTNAME
option casemap:none  

includelib \masm64\lib\kernel32.lib
includelib \masm64\lib\user32.lib
include \masm64\include\win64.inc
include \masm64\include\kernel32.inc
include \masm64\include\user32.inc
include \masm64\include\temphls.inc

.data
IhlaikinMykolasConfedentialInfo  db "Full Name: Ihlaikin Mykola", 13,10, \
                                  "Date Of Birth: 19.12.2005", 13,10, \
                                  "Last 4 numbers of student card: 9085", 0
MykolaIhlaikinsWindowTitle       db "Student's Info Window (64-bit)", 0

.code

IhlaikinMykolaProgramEntryPoint proc
    sub rsp, 28h   
                              
    xor     rcx, rcx                                
    lea     rdx, IhlaikinMykolasConfedentialInfo    
    lea     r8, MykolaIhlaikinsWindowTitle         
    mov     r9d, 0                                 
    call    MessageBox
        
    xor     ecx, ecx        
    call    ExitProcess
IhlaikinMykolaProgramEntryPoint endp

end

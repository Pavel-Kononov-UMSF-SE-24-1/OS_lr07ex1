.386
.model flat, stdcall
option casemap:none

; --- Manual declaration of Windows API functions (No MASM32 SDK needed) ---
ExitProcess PROTO, dwExitCode:DWORD
MessageBoxA PROTO, hWnd:DWORD, lpText:PTR BYTE, lpCaption:PTR BYTE, uType:DWORD

; --- Include standard Visual Studio libraries ---
includelib kernel32.lib
includelib user32.lib

.data
    ; Array of integers, terminated by zero (0 is the end marker)
    ; Example logic: 10 matches 10 (later), 20 matches 20.
    MyArray     dd 10, 20, 10, 30, 20, 5, 10, 0 
    
    MsgTitle    db "Result Task 13", 0
    
    ; Message prefix text
    Part1       db "Number of identical pairs found: ", 0
    
    ; Buffer for the final output string (Text + Number)
    FinalBuffer db 128 dup(0)

.data?
    matchCount  dd ?

.code
start:
    ; === Logic: Count identical pairs in the array ===
    mov matchCount, 0       ; Initialize counter to 0
    mov esi, offset MyArray ; ESI points to the start of the array (Outer Loop)

OuterLoop:
    mov eax, [esi]          ; Load current element from outer loop
    cmp eax, 0              ; Check if it is the terminating zero
    je EndLoops             ; If zero, we reached the end of the array

    mov edi, esi            ; Save current position
    add edi, 4              ; EDI points to the NEXT element (Inner Loop start)

InnerLoop:
    mov ebx, [edi]          ; Load element for comparison
    cmp ebx, 0              ; Check if inner loop reached the end
    je NextOuterItem        ; If end of array, move to next outer item

    cmp eax, ebx            ; Compare outer element (EAX) with inner element (EBX)
    jne NoMatch             ; If not equal, skip increment
    
    inc matchCount          ; Match found! Increment the counter

NoMatch:
    add edi, 4              ; Move inner pointer to next element
    jmp InnerLoop           ; Repeat inner loop

NextOuterItem:
    add esi, 4              ; Move outer pointer to next element
    jmp OuterLoop           ; Repeat outer loop

EndLoops:

    ; === String Construction ===
    ; 1. Manually copy the prefix text to FinalBuffer
    mov esi, offset Part1
    mov edi, offset FinalBuffer
CopyTextLoop:
    mov al, [esi]           ; Load byte from source string
    test al, al             ; Check for null terminator
    jz CopyNumber           ; If end of string, proceed to append number
    mov [edi], al           ; Copy char to buffer
    inc esi
    inc edi
    jmp CopyTextLoop

CopyNumber:
    ; 2. Convert the integer result (matchCount) to string and append it
    mov eax, matchCount
    call IntToStringAppender

    ; === Display Result ===
    push 0                  ; uType (MB_OK)
    push offset MsgTitle    ; Caption title
    push offset FinalBuffer ; The constructed text
    push 0                  ; hWnd (NULL)
    call MessageBoxA

    ; === Exit Program ===
    push 0                  ; Exit code 0
    call ExitProcess

; -------------------------------------------------------------
; Procedure: IntToStringAppender
; Description: Converts integer in EAX to ASCII and appends to [EDI]
; -------------------------------------------------------------
IntToStringAppender proc
    push ecx
    push edx
    push ebx
    
    mov ebx, 10             ; Divisor for decimal conversion
    xor ecx, ecx            ; Digit counter

    ; Handle the case where the number is explicitly 0
    test eax, eax
    jnz DivideLoop
    mov byte ptr [edi], '0'
    inc edi
    jmp FinishStr

DivideLoop:
    xor edx, edx            ; Clear remainder register
    div ebx                 ; EAX / 10 -> Result in EAX, Remainder in EDX
    push edx                ; Push remainder (digit) onto stack
    inc ecx                 ; Increment digit count
    test eax, eax           ; Check if quotient is 0
    jnz DivideLoop          ; If not 0, continue dividing

StoreLoop:
    pop eax                 ; Pop digit from stack (reverse order)
    add al, '0'             ; Convert integer digit to ASCII char
    mov [edi], al           ; Store in buffer
    inc edi                 ; Move buffer pointer
    loop StoreLoop          ; Loop 'ecx' times

FinishStr:
    mov byte ptr [edi], 0   ; Add null terminator at the end
    
    pop ebx
    pop edx
    pop ecx
    ret
IntToStringAppender endp

end start
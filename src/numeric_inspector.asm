; =====================================================================
; numeric_inspector.asm - Assignment 1: Numeric Data Inspector
; Student: Omarova Zhanel, group IT-2605
; Tools:   SASM, NASM (Intel syntax), x86-64
;
; There is no input or output. Check the results in the debugger.
; Only RAX, RCX, RDX and R8-R11 are used, because main may change
; them freely on both Windows and Linux.
; =====================================================================

default rel                         ; address variables relative to RIP

; ---------------- constant (takes no memory) -------------------------
MULTIPLIER  equ 3

; ---------------- initialized variables ------------------------------
section .data
    byte_value      db 0x2A                 ; 1 byte
    word_value      dw 0x1234               ; 2 bytes
    dword_value     dd 0x12345678           ; 4 bytes
    qword_value     dq 0x1122334455667788   ; 8 bytes
    first_number    dq 125                  ; 8 bytes
    second_number   dq 8                    ; 8 bytes
    signed_number   dq -37                  ; 8 bytes, two's complement

; ---------------- uninitialized variables ----------------------------
section .bss
    ; copies of the loaded values
    stored_byte         resb 1
    stored_word         resw 1
    stored_dword        resd 1
    stored_qword        resq 1
    stored_first        resq 1
    stored_second       resq 1

    ; arithmetic results
    sum_result          resq 1
    difference_result   resq 1
    product_result      resq 1
    quotient_result     resq 1
    remainder_result    resq 1
    signed_result       resq 1

; ---------------- code -----------------------------------------------
section .text
    global main

main:
    mov rbp, rsp                    ; for correct debugging in SASM

    ; ---- Part B, Task 1: memory -> registers ------------------------
    movzx r8, byte [byte_value]     ; R8 = 0x2A, upper 56 bits are 0
    movzx r9, word [word_value]     ; R9 = 0x1234, upper 48 bits are 0
    mov r10d, dword [dword_value]   ; writing R10D also clears bits 63..32
    mov r11, qword [qword_value]    ; all 64 bits
    mov rax, qword [first_number]   ; RAX = 125
    mov rcx, qword [second_number]  ; RCX = 8

    ; ---- Part B, Task 2: registers -> memory ------------------------
    ; [name] is a memory operand, a register name is a register operand.
    ; MOV cannot copy memory to memory, so a register carries the value.
    mov byte  [stored_byte], r8b
    mov word  [stored_word], r9w
    mov dword [stored_dword], r10d
    mov qword [stored_qword], r11
    mov qword [stored_first], rax
    mov qword [stored_second], rcx

    ; ---- Part C: arithmetic (RCX still holds 8) ---------------------
    ; Addition (RAX still holds first_number)
    add rax, rcx                    ; 125 + 8 = 133
    mov qword [sum_result], rax

    ; Subtraction
    mov rax, qword [first_number]
    sub rax, rcx                    ; 125 - 8 = 117
    mov qword [difference_result], rax

    ; Multiplication
    mov rax, qword [first_number]
    imul rax, rcx                   ; 125 * 8 = 1000
    mov qword [product_result], rax

    ; Unsigned division: DIV divides the 128-bit value RDX:RAX
    mov rax, qword [first_number]   ; low half of the dividend
    xor edx, edx                    ; high half of the dividend = 0
    div rcx                         ; RAX = quotient 15, RDX = remainder 5
    mov qword [quotient_result], rax
    mov qword [remainder_result], rdx

    ; Signed addition
    mov rax, qword [signed_number]  ; RAX = -37
    add rax, rcx                    ; -37 + 8 = -29
    mov qword [signed_result], rax

    xor eax, eax                    ; return 0
    ret

; Assignment 1: Numeric Data Inspector
; Student: Omarova Zhanel, Group IT-2605
; SASM, NASM, x86-64

default rel                     ; use RIP-relative addressing

MULTIPLIER equ 3                ; constant, takes no memory

section .data
    byte_value      db 0x2A                 ; 1 byte
    word_value      dw 0x1234               ; 2 bytes
    dword_value     dd 0x12345678           ; 4 bytes
    qword_value     dq 0x1122334455667788   ; 8 bytes
    first_number    dq 125                  ; 8 bytes
    second_number   dq 8                    ; 8 bytes
    signed_number   dq -37                  ; 8 bytes, negative number

section .bss
    ; memory locations for copied values
    stored_byte         resb 1
    stored_word         resw 1
    stored_dword        resd 1
    stored_qword        resq 1
    stored_first        resq 1
    stored_second       resq 1

    ; memory locations for calculation results
    sum_result          resq 1
    difference_result   resq 1
    product_result      resq 1
    quotient_result     resq 1
    remainder_result    resq 1
    signed_result       resq 1

section .text
    global main

main:
    mov rbp, rsp                    ; needed for correct debugging in SASM

    ; Load values from memory into registers
    movzx r8, byte [byte_value]     ; MOVZX fills the upper bits with zeros
    movzx r9, word [word_value]     ; MOVZX fills the upper bits with zeros
    mov r10d, dword [dword_value]   ; writing to R10D clears the upper 32 bits
    mov r11, qword [qword_value]
    mov rax, qword [first_number]
    mov rcx, qword [second_number]

    ; Store register values in memory
    ; [name] is a memory operand, r8b and rax are register operands.
    ; MOV cannot copy directly from memory to memory,
    ; so a register is used between them.
    mov byte  [stored_byte], r8b
    mov word  [stored_word], r9w
    mov dword [stored_dword], r10d
    mov qword [stored_qword], r11
    mov qword [stored_first], rax
    mov qword [stored_second], rcx

    ; Addition (RAX still holds first_number, RCX holds second_number)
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

    ; Unsigned division
    mov rax, qword [first_number]   ; RAX contains the dividend
    xor edx, edx                    ; clear RDX before division
    ; DIV uses the 128-bit value RDX:RAX,
    ; so RDX must be zero for this calculation.
    div rcx                         ; RAX = quotient 15, RDX = remainder 5
    mov qword [quotient_result], rax
    mov qword [remainder_result], rdx

    ; Signed addition
    mov rax, qword [signed_number]
    add rax, rcx                    ; -37 + 8 = -29
    mov qword [signed_result], rax

    xor eax, eax                    ; return 0
    ret

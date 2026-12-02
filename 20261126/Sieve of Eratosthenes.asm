
%include "io64.inc"

MAXN equ 10000                  ; 배열 최대 크기 (입력 상한)

section .data
    msgIn   db "Enter upper limit (2 ~ 10000): ", 0
    msgErr  db "Invalid input.", 0
    msgOut  db "Primes: ", 0
    msgCnt  db "Count : ", 0
    msgEnd  db "Press Enter to exit...", 0

section .bss
    sieve   resb MAXN + 1       ; 1 = 소수 후보, 0 = 합성수

section .text
global main

main:
    mov rbp, rsp                ; SASM 디버깅용 (지우지 말 것)

    ; ---- 1. 입력 및 범위 검사 ----
    PRINT_STRING msgIn
    GET_DEC 4, eax              ; EAX = 입력값

    cmp eax, 2
    jb invalid
    cmp eax, MAXN
    ja invalid

    mov r12d, eax               ; R12 = limit

    ; ---- 2. 배열을 1로 초기화 ----
    lea rdi, [sieve]
    mov al, 1
    mov ecx, MAXN + 1
    rep stosb

    lea r14, [sieve]
    mov byte [r14], 0
    mov byte [r14 + 1], 0

    ; ---- 3. 체 수행 ----
    mov rsi, 2

outer:
    mov rax, rsi
    mul rsi
    cmp rax, r12
    ja show

    cmp byte [r14 + rsi], 0
    je next

    mov rbx, rax

inner:
    mov byte [r14 + rbx], 0
    add rbx, rsi
    cmp rbx, r12
    jbe inner

next:
    inc rsi
    jmp outer

    ; ---- 4. 소수 출력 + 개수 세기 ----
show:
    NEWLINE
    PRINT_STRING msgOut

    xor r13d, r13d
    mov rsi, 2

print:
    cmp rsi, r12
    ja result

    cmp byte [r14 + rsi], 0
    je skip

    PRINT_UDEC 8, rsi
    PRINT_CHAR ' '
    inc r13

skip:
    inc rsi
    jmp print

    ; ---- 5. 개수 출력 ----
result:
    NEWLINE
    PRINT_STRING msgCnt
    PRINT_UDEC 8, r13
    NEWLINE
    jmp quit

invalid:
    PRINT_STRING msgErr
    NEWLINE

    ; ---- 6. Enter 입력 대기 ----
quit:
    PRINT_STRING msgEnd

wait_enter:
    GET_CHAR al
    cmp al, 13
    jne wait_enter

    xor eax, eax
    ret

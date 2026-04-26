.MODEL SMALL
.STACK 100h

.DATA
    msg1      db 'Enter first number: $'
    msg2      db 13,10,'Enter second number: $'
    msg3      db 13,10,'CHoose Operation (1=ADD,2=SUB,3=MUL,4=DIV): $'
    resultMsg db 13,10,'Result: $'
    errorMsg  db 13,10,'Error!$'
    newline   db 13,10,'$'

.CODE
main PROC
    mov AX, @data
    mov DS, AX

    ; ---------- Input first number ----------
    lea DX, msg1
    mov AH, 09h
    int 21h

    cALl read_num
    push AX

    ; ---------- Input second number ----------
    lea DX, msg2
    mov AH, 09h
    int 21h

    cALl read_num
    mov BX, AX
    pop AX

    ; ---------- Input operation ----------
    push AX
    push BX

    lea DX, msg3
    mov AH, 09h
    int 21h

    mov AH, 01h
    int 21h
    sub AL, '0'
    xor AH, AH
    mov CL, AL

    pop BX
    pop AX

    ; ---------- Select operation ----------
    cmp CL, 1
    je do_add
    cmp CL, 2
    je do_sub
    cmp CL, 3
    je do_mul
    cmp CL, 4
    je do_div
    jmp show_error

do_add:
    add AX, BX
    jmp print_res

do_sub:
    sub AX, BX
    jmp print_res

do_mul:
    mul BX
    jmp print_res

do_div:
    cmp BX, 0
    je show_error
    xor DX, DX
    div BX
    jmp print_res

show_error:
    lea DX, errorMsg
    mov AH, 09h
    int 21h
    jmp exit_prog

print_res:
    push AX
    lea DX, resultMsg
    mov AH, 09h
    int 21h
    pop AX
    cALl print_num
    lea DX, newline
    mov AH, 09h
    int 21h
    jmp exit_prog

exit_prog:
    mov AX, 4C00h
    int 21h

main ENDP

; ===================== READ NUMBER =====================
read_num PROC
    push BX
    push CX
    xor BX, BX

read_loop:
    mov AH, 01h
    int 21h
    cmp AL, 13
    je read_done
    sub AL, '0'
    mov CL, AL
    xor CH, CH
    mov AX, BX
    mov SI, 10
    mul SI
    add AX, CX
    mov BX, AX
    jmp read_loop

read_done:
    mov AX, BX
    pop CX
    pop BX
    ret
read_num ENDP

; ===================== PRINT NUMBER =====================
print_num PROC
    push AX
    push BX
    push CX
    push DX

    mov CX, 0
    mov BX, 10

    cmp AX, 0
    jne convert_start

    mov DL, '0'
    mov AH, 02h
    int 21h
    jmp print_done

convert_start:
    xor DX, DX
    div BX
    push DX
    inc CX
    test AX, AX
    jnz convert_start

print_loop:
    pop DX
    add DL, '0'
    mov AH, 02h
    int 21h
    loop print_loop

print_done:
    pop DX
    pop CX
    pop BX
    pop AX
    ret
print_num ENDP

END main
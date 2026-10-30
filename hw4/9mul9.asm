;使用 CALL 和 RET 输出倒序九九乘法表

DATA SEGMENT
    ROW_NUM DB 9       ; 外层循环
    COL_NUM DB 1       ; 内层循环
    TENS    DB 0       ; 保存乘积的十位
    ONES    DB 0       ; 保存乘积的个位
DATA ENDS


CODE SEGMENT
ASSUME CS:CODE, DS:DATA

MAIN PROC
    ; 初始化数据段
    MOV AX, DATA
    MOV DS, AX

;外层循环

OUTER_LOOP:

    MOV COL_NUM, 1     ; 每一行都从第1列开始

;内层循环
INNER_LOOP:

    CALL PRINT_ITEM    ; 调用输出过程，输出一个乘法表达式

    INC COL_NUM        ; 列数加1

    MOV AL, COL_NUM
    CMP AL, ROW_NUM
    JBE INNER_LOOP     ; 如果列数<=行数，继续内层循环

    ; 当前行输出完毕，换行
    MOV DL, 0DH        ; 回车
    CALL PUT_CHAR

    MOV DL, 0AH        ; 换行
    CALL PUT_CHAR

    DEC ROW_NUM        ; 行数减1

    CMP ROW_NUM, 0
    JNE OUTER_LOOP    ; 行数不为0，继续外层循环

    ; 程序结束
    MOV AH, 4CH
    INT 21H

MAIN ENDP


;计算并输出一个乘法表达式

PRINT_ITEM PROC

    ; 保存主程序可能使用的寄存器
    PUSH AX
    PUSH BX
    PUSH DX

    ; 计算 ROW_NUM * COL_NUM
    MOV AL, ROW_NUM
    MOV BL, COL_NUM
    MUL BL             ; AX = AL * BL

    ; 将乘积转换为十进制的十位和个位
    AAM                ; AH=十位，AL=个位

    MOV TENS, AH
    MOV ONES, AL

    ; 输出乘数（行数）
    MOV DL, ROW_NUM
    ADD DL, 30H
    CALL PUT_CHAR

    ; 输出乘号 *
    MOV DL, '*'
    CALL PUT_CHAR

    ; 输出被乘数（列数）
    MOV DL, COL_NUM
    ADD DL, 30H
    CALL PUT_CHAR

    ; 输出等号 =
    MOV DL, '='
    CALL PUT_CHAR

    ; 如果乘积有十位，则输出十位
    CMP TENS, 0
    JE PRINT_ONES

    MOV DL, TENS
    ADD DL, 30H
    CALL PUT_CHAR

PRINT_ONES:

    ; 输出个位
    MOV DL, ONES
    ADD DL, 30H
    CALL PUT_CHAR

    ; 输出三个空格，分隔乘法表达式
    MOV DL, ' '
    CALL PUT_CHAR
    CALL PUT_CHAR
    CALL PUT_CHAR

    ; 恢复主程序的寄存器
    POP DX
    POP BX
    POP AX

    RET                ; 返回调用 PRINT_ITEM 的位置

PRINT_ITEM ENDP


; 功能：输出 DL 中的一个字符
; 使用 DOS 21H 的 02H 号功能

PUT_CHAR PROC

    PUSH AX            ; 保存 AX

    MOV AH, 02H
    INT 21H            ; 输出 DL 中的字符

    POP AX             ; 恢复 AX

    RET                ; 返回调用位置

PUT_CHAR ENDP


CODE ENDS
END MAIN

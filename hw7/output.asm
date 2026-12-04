; 日历输出模块

INCLUDE COMMON.INC

DSEG SEGMENT PARA PUBLIC 'DATA'
    space3 DB '   $'
DSEG ENDS


CSEG2 SEGMENT PARA PUBLIC 'CODE'
ASSUME CS:CSEG2, DS:DSEG

PUBLIC PrintGrid

; 计算过程位于其他文件，但属于同一个代码段
EXTRN GetWeekday:NEAR
EXTRN GetDays:NEAR


; 输出一个日期，占3个字符位置
; 例如：'  1'、' 10'
PrintCell PROC NEAR
    PUSH AX
    PUSH BX
    PUSH DX

    MOV BX, 10
    XOR DX, DX
    DIV BX

    PUSH DX
    PUSH AX

    PUTC ' '

    POP AX
    OR AX, AX
    JZ PC_Single

    ADD AL, '0'
    PUTC AL
    JMP PC_Last

PC_Single:
    PUTC ' '

PC_Last:
    POP DX
    ADD DL, '0'
    PUTC DL

    POP DX
    POP BX
    POP AX
    RET

PrintCell ENDP


; 跨文件、跨代码段调用的远过程
; AX传入年份，BX传入月份
PrintGrid PROC FAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    MOV SI, AX
    MOV DI, BX

    ; 使用栈传递年月参数
    PUSH SI
    PUSH DI

    ; 跨文件、同代码段近调用
    CALL GetWeekday
    ADD SP, 4

    ; CX保存本月1日的星期
    MOV CX, AX

    MOV AX, SI
    MOV BX, DI

    PUSH CX

    ; 跨文件近调用，使用寄存器传参
    CALL GetDays

    POP CX

    ; SI保存总天数，BX保存当前列
    MOV SI, AX
    MOV BX, CX
    MOV DI, 1

    ; 输出第一周前面的空格
    CMP CX, 0
    JE PG_Loop

PG_Blank:
    PUSH CX
    PUTS space3
    POP CX

    LOOP PG_Blank

PG_Loop:
    CMP DI, SI
    JA PG_End

    MOV AX, DI

    ; 同文件、同代码段近调用
    CALL PrintCell

    ; 每输出7列后换行
    INC BX
    CMP BX, 7
    JNE PG_Next

    NEWLINE
    XOR BX, BX

PG_Next:
    INC DI
    JMP PG_Loop

PG_End:
    ; 最后一周未满7天时补换行
    CMP BX, 0
    JE PG_Exit

    NEWLINE

PG_Exit:
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX

    ; 远返回，恢复IP和CS
    RETF

PrintGrid ENDP

CSEG2 ENDS
END
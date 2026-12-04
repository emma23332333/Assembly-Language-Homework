; 日历计算模块

DSEG SEGMENT PARA PUBLIC 'DATA'
    monthDays DB 31,28,31,30,31,30
              DB 31,31,30,31,30,31
DSEG ENDS


CSEG2 SEGMENT PARA PUBLIC 'CODE'
ASSUME CS:CSEG2, DS:DSEG

; 供其他源文件调用
PUBLIC GetDays
PUBLIC GetWeekday


; 判断闰年
; AX传入年份，AX返回1或0
IsLeap PROC NEAR
    PUSH BX
    PUSH CX
    PUSH DX

    MOV BX, AX

    MOV CX, 4
    XOR DX, DX
    DIV CX
    CMP DX, 0
    JNE IL_No

    MOV AX, BX
    MOV CX, 100
    XOR DX, DX
    DIV CX
    CMP DX, 0
    JNE IL_Yes

    ; 整百年份必须能被400整除
    MOV AX, BX
    MOV CX, 400
    XOR DX, DX
    DIV CX
    CMP DX, 0
    JNE IL_No

IL_Yes:
    MOV AX, 1
    JMP IL_Done

IL_No:
    XOR AX, AX

IL_Done:
    POP DX
    POP CX
    POP BX
    RET

IsLeap ENDP


; 获取月份天数
; AX=年份，BX=月份，AX返回天数
GetDays PROC NEAR
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV CX, AX
    MOV SI, BX
    DEC SI

    XOR AX, AX
    MOV AL, monthDays[SI]

    ; 2月份需要额外判断闰年
    CMP SI, 1
    JNE GD_Done

    PUSH AX
    MOV AX, CX
    CALL IsLeap
    MOV DX, AX
    POP AX

    ADD AX, DX

GD_Done:
    POP SI
    POP DX
    POP CX
    POP BX
    RET

GetDays ENDP


; 计算指定月份1日的星期
; 使用栈传参：[BP+4]=月份，[BP+6]=年份
; AX返回0~6，分别表示星期日到星期六
GetWeekday PROC NEAR
    PUSH BP
    MOV BP, SP

    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    ; 1900年1月1日为星期一
    MOV BX, 1
    MOV SI, 1900

GW_Year:
    CMP SI, WORD PTR [BP+6]
    JAE GW_MonthStart

    ; 普通年星期偏移1天，闰年偏移2天
    MOV AX, SI
    CALL IsLeap

    ADD BX, AX
    INC BX
    INC SI

    JMP GW_Year

GW_MonthStart:
    MOV SI, 1

GW_Month:
    CMP SI, WORD PTR [BP+4]
    JAE GW_Result

    ; 累加目标月份之前的天数
    PUSH BX

    MOV AX, WORD PTR [BP+6]
    MOV BX, SI
    CALL GetDays

    POP BX

    ADD BX, AX
    INC SI

    JMP GW_Month

GW_Result:
    ; 对7取余得到星期
    MOV AX, BX
    XOR DX, DX
    MOV CX, 7
    DIV CX

    MOV AX, DX

    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP BP
    RET

GetWeekday ENDP

CSEG2 ENDS
END
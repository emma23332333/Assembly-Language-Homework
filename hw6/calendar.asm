
; 作业6：输出指定年月的日历
; 8086 / MASM / DOSBox

DSEG SEGMENT PARA PUBLIC 'DATA'
    promptYear  DB 13,10,'Please input year (1900-2099): $'
    promptMonth DB 13,10,'Please input month (1-12): $'
    errorMsg    DB 13,10,'Invalid input, please retry.',13,10,'$'

    titleNL     DB 13,10,13,10,'$'
    space2      DB '  $'
    space3      DB '   $'
    weekHeader  DB 13,10,'Su Mo Tu We Th Fr Sa',13,10,'$'
    newLine     DB 13,10,'$'

    yearValue   DW ?
    monthValue  DW ?

    monthDays   DB 31,28,31,30,31,30
                DB 31,31,30,31,30,31

    mJan DB 'January$'
    mFeb DB 'February$'
    mMar DB 'March$'
    mApr DB 'April$'
    mMay DB 'May$'
    mJun DB 'June$'
    mJul DB 'July$'
    mAug DB 'August$'
    mSep DB 'September$'
    mOct DB 'October$'
    mNov DB 'November$'
    mDec DB 'December$'

    monthTable DW OFFSET mJan, OFFSET mFeb
               DW OFFSET mMar, OFFSET mApr
               DW OFFSET mMay, OFFSET mJun
               DW OFFSET mJul, OFFSET mAug
               DW OFFSET mSep, OFFSET mOct
               DW OFFSET mNov, OFFSET mDec

    ; DOS 0AH 键盘输入缓冲区
    inputBuf DB 12,0,12 DUP(0)
DSEG ENDS


; 为过程调用分配栈空间
SSEG SEGMENT PARA STACK 'STACK'
    DW 2048 DUP(?)
SSEG ENDS


; 第二个代码段：日历计算和输出
CSEG2 SEGMENT PARA PUBLIC 'CODE'
ASSUME CS:CSEG2, DS:DSEG, SS:SSEG

; 判断闰年，AX传入年份，返回AX=1或0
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
; AX=年份，BX=月份，返回AX=天数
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
; 返回AX：0=星期日，1=星期一，...，6=星期六
GetWeekday PROC NEAR
    PUSH BP
    MOV BP, SP

    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    ; 1900年1月1日是星期一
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

    ; 累加本年目标月份之前的天数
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

    MOV AH, 02H
    MOV DL, ' '
    INT 21H

    POP AX
    OR AX, AX
    JZ PC_Single

    ADD AL, '0'
    MOV DL, AL
    MOV AH, 02H
    INT 21H
    JMP PC_Last

PC_Single:
    MOV DL, ' '
    MOV AH, 02H
    INT 21H

PC_Last:
    POP DX
    ADD DL, '0'
    MOV AH, 02H
    INT 21H

    POP DX
    POP BX
    POP AX
    RET
PrintCell ENDP


; 跨段调用的远过程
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
    CALL GetWeekday
    ADD SP, 4

    ; CX保存本月1日的星期
    MOV CX, AX

    MOV AX, SI
    MOV BX, DI
    PUSH CX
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
    MOV AH, 09H
    MOV DX, OFFSET space3
    INT 21H
    POP CX
    LOOP PG_Blank

PG_Loop:
    CMP DI, SI
    JA PG_End

    MOV AX, DI
    CALL PrintCell

    ; 每输出7列后换行
    INC BX
    CMP BX, 7
    JNE PG_Next

    MOV AH, 09H
    MOV DX, OFFSET newLine
    INT 21H
    XOR BX, BX

PG_Next:
    INC DI
    JMP PG_Loop

PG_End:
    ; 最后一周未满7天时补换行
    CMP BX, 0
    JE PG_Exit

    MOV AH, 09H
    MOV DX, OFFSET newLine
    INT 21H

PG_Exit:
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX

    ; FAR过程返回时恢复CS和IP
    RET
PrintGrid ENDP

CSEG2 ENDS


; 第一个代码段：输入和主程序
CSEG1 SEGMENT PARA PUBLIC 'CODE'
ASSUME CS:CSEG1, DS:DSEG, SS:SSEG

; 从键盘读取无符号十进制整数
; 成功时AX返回数字、CF=0；失败时CF=1
ReadNumber PROC NEAR
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    MOV BYTE PTR inputBuf+1, 0
    MOV AH, 0AH
    MOV DX, OFFSET inputBuf
    INT 21H

    XOR CX, CX
    MOV CL, inputBuf+1
    JCXZ RN_Bad

    MOV SI, OFFSET inputBuf+2
    XOR BX, BX

RN_Next:
    MOV AL, [SI]
    CMP AL, '0'
    JB RN_Bad
    CMP AL, '9'
    JA RN_Bad

    ; BX = BX * 10 + 当前数字
    SUB AL, '0'
    XOR AH, AH
    MOV DI, AX

    MOV AX, BX
    MOV BX, 10
    MUL BX
    OR DX, DX
    JNZ RN_Bad

    ADD AX, DI
    JC RN_Bad
    MOV BX, AX

    INC SI
    LOOP RN_Next

    MOV AX, BX
    CLC
    JMP RN_End

RN_Bad:
    STC

RN_End:
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    RET
ReadNumber ENDP


; 输出AX中的无符号十进制整数
PrintWord PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV BX, 10
    XOR CX, CX

PW_Divide:
    XOR DX, DX
    DIV BX
    PUSH DX
    INC CX

    CMP AX, 0
    JNE PW_Divide

PW_Output:
    POP DX
    ADD DL, '0'
    MOV AH, 02H
    PUSH CX
    INT 21H
    POP CX
    LOOP PW_Output

    POP DX
    POP CX
    POP BX
    POP AX
    RET
PrintWord ENDP


MAIN PROC FAR
    MOV AX, DSEG
    MOV DS, AX

M_Year:
    MOV AH, 09H
    MOV DX, OFFSET promptYear
    INT 21H

    CALL ReadNumber
    JC M_BadYear

    CMP AX, 1900
    JB M_BadYear
    CMP AX, 2099
    JA M_BadYear

    MOV yearValue, AX
    JMP M_Month

M_BadYear:
    MOV AH, 09H
    MOV DX, OFFSET errorMsg
    INT 21H
    JMP M_Year

M_Month:
    MOV AH, 09H
    MOV DX, OFFSET promptMonth
    INT 21H

    CALL ReadNumber
    JC M_BadMonth

    CMP AX, 1
    JB M_BadMonth
    CMP AX, 12
    JA M_BadMonth

    MOV monthValue, AX
    JMP M_Display

M_BadMonth:
    MOV AH, 09H
    MOV DX, OFFSET errorMsg
    INT 21H
    JMP M_Month

M_Display:
    MOV AH, 09H
    MOV DX, OFFSET titleNL
    INT 21H

    ; 输出年份
    MOV AX, yearValue
    CALL PrintWord

    MOV AH, 09H
    MOV DX, OFFSET space2
    INT 21H

    ; 通过月份索引查找英文名称
    MOV BX, monthValue
    DEC BX
    SHL BX, 1
    MOV DX, monthTable[BX]
    MOV AH, 09H
    INT 21H

    MOV AH, 09H
    MOV DX, OFFSET weekHeader
    INT 21H

    ; 从CSEG1远调用CSEG2中的过程
    MOV AX, yearValue
    MOV BX, monthValue
    CALL FAR PTR PrintGrid

    MOV AX, 4C00H
    INT 21H
MAIN ENDP

CSEG1 ENDS
END MAIN

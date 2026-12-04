; 主程序模块

INCLUDE COMMON.INC

EXTRN PrintGrid:FAR

DSEG SEGMENT PARA PUBLIC 'DATA'
    promptYear  DB 13,10,'Please input year (1900-2099): $'
    promptMonth DB 13,10,'Please input month (1-12): $'
    errorMsg    DB 13,10,'Invalid input, please retry.',13,10,'$'

    titleNL     DB 13,10,13,10,'$'
    space2      DB '  $'
    weekHeader  DB 13,10,'Su Mo Tu We Th Fr Sa',13,10,'$'

    yearValue   DW ?
    monthValue  DW ?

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

    ; DOS键盘输入缓冲区
    inputBuf DB 12,0,12 DUP(0)
DSEG ENDS


SSEG SEGMENT PARA STACK 'STACK'
    DW 2048 DUP(?)
SSEG ENDS


CSEG1 SEGMENT PARA PUBLIC 'CODE'
ASSUME CS:CSEG1, DS:DSEG, SS:SSEG


; 读取无符号十进制整数
; 成功：AX返回数字，CF=0
; 失败：CF=1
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

    ; 检查16位整数是否溢出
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

    ; 将每一位数字的余数压栈
    PUSH DX
    INC CX

    CMP AX, 0
    JNE PW_Divide

PW_Output:
    POP DX
    ADD DL, '0'

    PUSH CX
    PUTC DL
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
    PUTS promptYear

    ; 同文件、同代码段近调用
    CALL ReadNumber
    JC M_BadYear

    CMP AX, 1900
    JB M_BadYear
    CMP AX, 2099
    JA M_BadYear

    MOV yearValue, AX
    JMP M_Month

M_BadYear:
    PUTS errorMsg
    JMP M_Year

M_Month:
    PUTS promptMonth

    CALL ReadNumber
    JC M_BadMonth

    CMP AX, 1
    JB M_BadMonth
    CMP AX, 12
    JA M_BadMonth

    MOV monthValue, AX
    JMP M_Display

M_BadMonth:
    PUTS errorMsg
    JMP M_Month

M_Display:
    PUTS titleNL

    ; 输出年份
    MOV AX, yearValue
    CALL PrintWord

    PUTS space2

    ; 根据月份索引查找英文名称
    MOV BX, monthValue
    DEC BX
    SHL BX, 1

    MOV DX, monthTable[BX]
    MOV AH, 09H
    INT 21H

    PUTS weekHeader

    ; AX传递年份，BX传递月份
    MOV AX, yearValue
    MOV BX, monthValue

    ; 跨文件、跨代码段远调用
    CALL FAR PTR PrintGrid

    MOV AX, 4C00H
    INT 21H

MAIN ENDP

CSEG1 ENDS
END MAIN
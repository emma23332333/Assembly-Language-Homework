; 数据整理与计算模块

DSEG SEGMENT PARA PUBLIC 'DATA'

    EXTRN yearList:BYTE
    EXTRN incomeList:DWORD
    EXTRN employeeList:WORD

DSEG ENDS


TSEG SEGMENT PARA PUBLIC 'DATA'

    EXTRN records:BYTE

TSEG ENDS


CCALC SEGMENT PARA PUBLIC 'CODE'
ASSUME CS:CCALC, DS:DSEG, ES:TSEG

PUBLIC BuildTable


; 将原始数据写入目标表格
; DS指向原始数据段，ES指向表格段
; CF=0表示成功，CF=1表示除法异常
BuildTable PROC FAR

    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    PUSH BP

    XOR SI, SI
    XOR BX, BX

    MOV DI, OFFSET records
    MOV BP, 21

BuildLoop:

    ; 复制4字节年份字符串
    MOV AX, WORD PTR yearList[SI]
    MOV ES:[DI], AX

    MOV AX, WORD PTR yearList[SI+2]
    MOV ES:[DI+2], AX

    ; 复制32位总收入
    ; DX:AX分别保存高16位和低16位
    MOV AX, WORD PTR incomeList[SI]
    MOV DX, WORD PTR incomeList[SI+2]

    MOV ES:[DI+5], AX
    MOV ES:[DI+7], DX

    ; 复制16位雇员人数
    MOV CX, employeeList[BX]
    MOV ES:[DI+0AH], CX

    ; 检查除数是否为0
    CMP CX, 0
    JE BuildError

    ; 检查商是否可能超过16位
    CMP DX, CX
    JAE BuildError

    ; DX:AX / CX
    ; AX为商，DX为余数
    DIV CX

    ; 保存人均收入的整数部分
    MOV ES:[DI+0DH], AX

    ; 年份和总收入每项占4字节
    ADD SI, 4

    ; 雇员人数每项占2字节
    ADD BX, 2

    ; 表格每条记录占16字节
    ADD DI, 16

    DEC BP
    JNZ BuildLoop

    CLC
    JMP BuildDone

BuildError:
    STC

BuildDone:
    POP BP
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX

    RETF

BuildTable ENDP

CCALC ENDS
END
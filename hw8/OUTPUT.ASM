; 表格输出模块

TSEG SEGMENT PARA PUBLIC 'DATA'

    EXTRN records:BYTE

TSEG ENDS


COUT SEGMENT PARA PUBLIC 'CODE'
ASSUME CS:COUT, ES:TSEG

PUBLIC PrintTable


; 输出DL中的单个字符
PutChar PROC NEAR

    PUSH AX
    PUSH CX
    PUSH DX

    MOV AH, 02H
    INT 21H

    POP DX
    POP CX
    POP AX

    RET

PutChar ENDP


; 输出换行
PrintNewline PROC NEAR

    PUSH DX

    MOV DL, 13
    CALL PutChar

    MOV DL, 10
    CALL PutChar

    POP DX

    RET

PrintNewline ENDP


; 输出CX个空格
PrintSpaces PROC NEAR

    PUSH CX
    PUSH DX

    JCXZ PS_Done

PS_Loop:
    MOV DL, ' '
    CALL PutChar
    LOOP PS_Loop

PS_Done:
    POP DX
    POP CX

    RET

PrintSpaces ENDP


; 输出32位无符号十进制整数
; DX:AX为待输出数值
; CX为字段宽度，0表示不补空格
PrintU32 PROC NEAR

    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    PUSH BP

    MOV BP, CX
    MOV BX, 10
    XOR CX, CX

PU_Divide:

    ; 先保存原数的低16位
    MOV SI, AX

    ; 高16位先除以10
    MOV AX, DX
    XOR DX, DX
    DIV BX

    ; DI保存商的高16位
    MOV DI, AX

    ; 高位除法的余数与原低位组成新被除数
    MOV AX, SI
    DIV BX

    ; 保存当前十进制数字
    PUSH DX
    INC CX

    ; 恢复32位商
    MOV DX, DI

    ; 检查32位商是否为0
    MOV SI, AX
    OR SI, DX
    JNZ PU_Divide

    ; 计算输出数字后需要补充的空格
    CMP BP, CX
    JA PU_Padding

    XOR BP, BP
    JMP PU_Output

PU_Padding:
    SUB BP, CX

PU_Output:

    ; 逆序取出余数，输出十进制数字
    POP DX
    ADD DL, '0'
    CALL PutChar

    LOOP PU_Output

    ; 补充空格，实现左对齐
    MOV CX, BP
    CALL PrintSpaces

    POP BP
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX

    RET

PrintU32 ENDP


; 从table段读取并输出全部记录
PrintTable PROC FAR

    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    MOV DI, OFFSET records
    MOV BX, 21

PT_Row:

    ; 第一列：输出4字节年份
    MOV SI, DI
    MOV CX, 4

PT_Year:
    MOV DL, ES:[SI]
    CALL PutChar

    INC SI
    LOOP PT_Year

    ; 第一列宽度为20字符
    MOV CX, 16
    CALL PrintSpaces

    ; 第二列：32位总收入
    MOV AX, ES:[DI+5]
    MOV DX, ES:[DI+7]

    MOV CX, 20
    CALL PrintU32

    ; 第三列：16位雇员人数
    MOV AX, ES:[DI+0AH]
    XOR DX, DX

    MOV CX, 20
    CALL PrintU32

    ; 第四列：16位人均收入
    MOV AX, ES:[DI+0DH]
    XOR DX, DX

    XOR CX, CX
    CALL PrintU32

    CALL PrintNewline

    ; 移动到下一条16字节记录
    ADD DI, 16

    DEC BX
    JZ PT_Done
    JMP PT_Row

PT_Done:

    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX

    RETF

PrintTable ENDP

COUT ENDS
END
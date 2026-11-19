
; 作业5：递归求斐波那契数列
; 8086 / MASM / DOSBox
; 输入范围：1 <= n <= 100

.MODEL SMALL
.STACK 4096

MAX_N       EQU 100
WORDS_PER_F EQU 5
BYTES_PER_F EQU 10

.DATA
prompt      DB 'Enter n (1-100): $'
errorMsg    DB 13,10,'Invalid input, please retry.',13,10,'$'
resultHead  DB 13,10,'F($'
resultMid   DB ') = $'
stackMsg    DB 13,10,'Recursive stack usage: $'
bytesMsg    DB ' bytes',13,10,'$'

inputBuf    DB 16, 0, 16 DUP(0)
requestedN  DW 0
resultPtr   DW 0

; F(100) 超过64位整数范围，每个数用5个字保存
memo        DW 505 DUP(0)
ready       DB 101 DUP(0)

workWords   DW 5 DUP(0)
digits      DB 26 DUP(0)

; 记录递归前和递归过程中的栈顶位置
startSP     DW 0
minSP       DW 0

.CODE

MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    ; 初始化 F(0)=0、F(1)=1
    MOV BYTE PTR ready[0], 1
    MOV BYTE PTR ready[1], 1
    MOV WORD PTR memo[BYTES_PER_F], 1

    CALL ReadNumber
    MOV requestedN, AX

    MOV startSP, SP
    MOV minSP, SP

    MOV AX, requestedN
    CALL Fib
    MOV resultPtr, AX

    MOV AH, 09H
    LEA DX, resultHead
    INT 21H

    MOV AX, requestedN
    CALL PrintU16

    MOV AH, 09H
    LEA DX, resultMid
    INT 21H

    MOV SI, resultPtr
    CALL PrintBig

    ; 通过 SP 的变化计算递归栈占用
    MOV AH, 09H
    LEA DX, stackMsg
    INT 21H

    MOV AX, startSP
    SUB AX, minSP
    CALL PrintU16

    MOV AH, 09H
    LEA DX, bytesMsg
    INT 21H

    MOV AX, 4C00H
    INT 21H
MAIN ENDP


; 从键盘读取整数，检查是否在1~100之间
ReadNumber PROC NEAR
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

ReadAgain:
    MOV AH, 09H
    LEA DX, prompt
    INT 21H

    MOV BYTE PTR inputBuf+1, 0
    MOV AH, 0AH
    LEA DX, inputBuf
    INT 21H

    XOR CX, CX
    MOV CL, inputBuf+1
    JCXZ BadNumber

    LEA SI, inputBuf+2
    XOR AX, AX

ParseDigit:
    MOV DL, [SI]
    CMP DL, '0'
    JB BadNumber
    CMP DL, '9'
    JA BadNumber

    ; 将输入字符逐个转换成十进制整数
    MOV BX, 10
    MUL BX
    OR DX, DX
    JNZ BadNumber

    XOR DX, DX
    MOV DL, [SI]
    SUB DL, '0'
    ADD AX, DX
    JC BadNumber

    CMP AX, MAX_N
    JA BadNumber

    INC SI
    LOOP ParseDigit

    CMP AX, 1
    JB BadNumber
    JMP ReadDone

BadNumber:
    MOV AH, 09H
    LEA DX, errorMsg
    INT 21H
    JMP ReadAgain

ReadDone:
    POP SI
    POP DX
    POP CX
    POP BX
    RET
ReadNumber ENDP


; 递归计算 F(n)
; 输入：AX=n
; 返回：AX=F(n)在memo数组中的地址
Fib PROC NEAR
    ; 建立当前递归层的栈帧
    PUSH BP
    MOV BP, SP
    SUB SP, 2

    ; 保存当前层使用的寄存器
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    MOV WORD PTR [BP-2], AX

    ; 记录递归过程中最小的SP
    CMP SP, minSP
    JAE StackRecorded
    MOV minSP, SP

StackRecorded:
    MOV BX, [BP-2]

    ; 已经算过的结果直接读取，避免重复递归
    CMP BYTE PTR ready[BX], 0
    JNE FibReturn

    ; 递归计算 F(n-1)
    MOV AX, [BP-2]
    DEC AX
    CALL Fib
    MOV SI, AX

    ; 递归计算 F(n-2)
    MOV AX, [BP-2]
    SUB AX, 2
    CALL Fib
    MOV DI, AX

    ; 定位 memo[n]，每个结果占10字节
    MOV BX, [BP-2]
    MOV DX, BX
    SHL BX, 1
    SHL DX, 1
    SHL DX, 1
    SHL DX, 1
    ADD BX, DX
    ADD BX, OFFSET memo

    ; 多字加法，ADC处理低位向高位的进位
    MOV CX, WORDS_PER_F
    CLC

AddWords:
    MOV AX, [SI]
    ADC AX, [DI]
    MOV [BX], AX

    LEA SI, [SI+2]
    LEA DI, [DI+2]
    LEA BX, [BX+2]
    LOOP AddWords

    MOV BX, [BP-2]
    MOV BYTE PTR ready[BX], 1

FibReturn:
    MOV AX, [BP-2]
    MOV BX, BYTES_PER_F
    MUL BX
    ADD AX, OFFSET memo

    ; 恢复寄存器和栈帧，返回上一层
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX

    MOV SP, BP
    POP BP
    RET
Fib ENDP


; 将80位整数转换为十进制输出
PrintBig PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    LEA DI, workWords
    MOV CX, WORDS_PER_F

CopyWords:
    MOV AX, [SI]
    MOV [DI], AX
    LEA SI, [SI+2]
    LEA DI, [DI+2]
    LOOP CopyWords

    LEA DI, digits

NextDecimalDigit:
    MOV BX, 10
    LEA SI, workWords+8
    MOV CX, WORDS_PER_F
    XOR DX, DX

    ; 从高位到低位逐字除以10
DivideWords:
    MOV AX, [SI]
    DIV BX
    MOV [SI], AX
    SUB SI, 2
    LOOP DivideWords

    ADD DL, '0'
    MOV [DI], DL
    INC DI

    LEA SI, workWords
    MOV CX, WORDS_PER_F
    XOR AX, AX

CheckZero:
    OR AX, [SI]
    LEA SI, [SI+2]
    LOOP CheckZero

    OR AX, AX
    JNZ NextDecimalDigit

    ; 余数是倒序保存的，需要反向输出
    DEC DI

PrintDigits:
    MOV DL, [DI]
    MOV AH, 02H
    PUSH DI
    INT 21H
    POP DI

    CMP DI, OFFSET digits
    JE PrintBigDone

    DEC DI
    JMP PrintDigits

PrintBigDone:
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PrintBig ENDP


; 输出AX中的无符号十进制整数
PrintU16 PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV BX, 10
    XOR CX, CX

U16Divide:
    XOR DX, DX
    DIV BX
    PUSH DX
    INC CX
    OR AX, AX
    JNZ U16Divide

U16Print:
    POP DX
    ADD DL, '0'
    MOV AH, 02H
    PUSH CX
    INT 21H
    POP CX
    LOOP U16Print

    POP DX
    POP CX
    POP BX
    POP AX
    RET
PrintU16 ENDP

END MAIN

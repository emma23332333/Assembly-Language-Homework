; 输出以$结尾的字符串
PUTS MACRO msg
    PUSH AX
    PUSH DX

    MOV AH, 09H
    MOV DX, OFFSET msg
    INT 21H

    POP DX
    POP AX
ENDM


; 输出单个字符
PUTC MACRO charValue
    PUSH AX
    PUSH DX

    MOV DL, charValue
    MOV AH, 02H
    INT 21H

    POP DX
    POP AX
ENDM


; 换行宏，演示宏的嵌套使用
NEWLINE MACRO
    PUTC 13
    PUTC 10
ENDM
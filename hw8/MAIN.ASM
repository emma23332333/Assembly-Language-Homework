; 主程序与数据定义模块

EXTRN BuildTable:FAR
EXTRN PrintTable:FAR

DSEG SEGMENT PARA PUBLIC 'DATA'

    PUBLIC yearList
    PUBLIC incomeList
    PUBLIC employeeList

    ; 21年的年份字符串
    yearList DB '1975','1976','1977','1978'
             DB '1979','1980','1981','1982'
             DB '1983','1984','1985','1986'
             DB '1987','1988','1989','1990'
             DB '1991','1992','1993','1994'
             DB '1995'

    ; 公司总收入，DWORD类型
    incomeList DD 16,22,382,1356,2390,8000
               DD 16000,24486,50065,97479
               DD 140417,197514,345980,590827
               DD 803530,1183000,1843000
               DD 2759000,3753000,4649000
               DD 5937000

    ; 公司雇员人数，WORD类型
    employeeList DW 3,7,9,13,28,38
                 DW 130,220,476,778,1001
                 DW 1442,2258,2793,4037
                 DW 5635,8226,11542,14430
                 DW 15257,17800

    errorMsg DB 'Division error!',13,10,'$'

DSEG ENDS


; 每条记录占16字节，共21条
TSEG SEGMENT PARA PUBLIC 'DATA'

    PUBLIC records
    records DB 21 DUP('year summ ne ?? ')

TSEG ENDS


SSEG SEGMENT PARA STACK 'STACK'
    DW 1024 DUP(?)
SSEG ENDS


CMAIN SEGMENT PARA PUBLIC 'CODE'
ASSUME CS:CMAIN, DS:DSEG, ES:TSEG, SS:SSEG

START:
    ; DS指向原始数据段
    MOV AX, DSEG
    MOV DS, AX

    ; ES指向目标表格段
    MOV AX, TSEG
    MOV ES, AX

    ; 计算并填充表格
    CALL FAR PTR BuildTable
    JC MainError

    ; 从表格段读取并输出数据
    CALL FAR PTR PrintTable

    MOV AX, 4C00H
    INT 21H

MainError:
    MOV AH, 09H
    MOV DX, OFFSET errorMsg
    INT 21H

    MOV AX, 4C01H
    INT 21H

CMAIN ENDS
END START
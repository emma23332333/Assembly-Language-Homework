.LC0:
    .string "%d*%d=%d\t"       ; printf 使用的格式字符串

"print_item(int, int)":

    push    rbp                 ; 保存原来的栈帧指针
    mov     rbp, rsp             ; 建立当前函数的栈帧
    sub     rsp, 16              ; 为局部变量分配16字节栈空间

    ; 保存函数的两个参数
    ; x86-64 Linux 常见调用约定：
    ; EDI = 第一个参数 i
    ; ESI = 第二个参数 j

    mov     DWORD PTR [rbp-4], edi  ; 将 i 保存到栈中
    mov     DWORD PTR [rbp-8], esi  ; 将 j 保存到栈中

    ; 计算 i * j
    mov     eax, DWORD PTR [rbp-4]  ; EAX = i
    imul    eax, DWORD PTR [rbp-8]  ; EAX = i * j

    ; 准备 printf 的参数
    ; 第一个参数：EDI
    ; 第二个参数：ESI
    ; 第三个参数：EDX
    ; 第四个参数：ECX

    mov     ecx, eax             ; ECX = i * j（第三个格式参数）
    mov     edx, DWORD PTR [rbp-8] ; EDX = j（这里实际是第三个整数参数）
    mov     eax, DWORD PTR [rbp-4] ; EAX = i
    mov     esi, eax             ; ESI = i
    mov     edi, OFFSET FLAT:.LC0 ; EDI = 格式字符串地址
    mov     eax, 0               ; AL=0，表示没有使用向量寄存器传递浮点参数

    call    "printf"             ; 调用 printf，输出乘法表达式

    nop                          ; 空操作指令，不改变程序状态
    leave                        ; 恢复栈帧：mov rsp,rbp；pop rbp
    ret                          ; 返回调用 print_item 的位置

; int main()主函数

.LC1:
    .string "The 9mul9 table:" ; 标题字符串

"main":

    push    rbp                  ; 保存原来的栈帧指针
    mov     rbp, rsp              ; 建立 main 函数的栈帧
    sub     rsp, 16               ; 分配16字节局部变量空间

    ; 输出标题
    mov     edi, OFFSET FLAT:.LC1 ; EDI = 标题字符串地址
    call    "puts"                ; 调用 puts 输出标题并自动换行

    ; 初始化外层循环变量 i = 9
    mov     DWORD PTR [rbp-4], 9

    jmp     .L3                   ; 跳转到外层循环条件判断

; 外层循环内部

.L6:
    mov     DWORD PTR [rbp-8], 1  ; 初始化内层循环变量 j = 1

    jmp     .L4                   ; 跳转到内层循环条件判断


; 内层循环循环体

.L5:

    ; 准备调用 print_item(i, j)
    mov     edx, DWORD PTR [rbp-8] ; EDX = j
    mov     eax, DWORD PTR [rbp-4] ; EAX = i

    mov     esi, edx              ; ESI = j（第二个参数）
    mov     edi, eax              ; EDI = i（第一个参数）

    call    "print_item(int, int)" ; 调用输出函数，输出 i*j

    add     DWORD PTR [rbp-8], 1  ; j = j + 1，内层循环变量加1


; 内层循环条件判断

.L4:
    mov     eax, DWORD PTR [rbp-8] ; EAX = j
    cmp     eax, DWORD PTR [rbp-4] ; 比较 j 和 i

    jle     .L5                   ; 如果 j <= i，跳回循环体继续执行

    ; 内层循环结束，输出换行符
    mov     edi, 10               ; ASCII 10 = 换行符 '\n'
    call    "putchar"             ; 输出换行符

    sub     DWORD PTR [rbp-4], 1  ; i = i - 1，外层循环变量减1


; 外层循环条件判断

.L3:
    cmp     DWORD PTR [rbp-4], 0  ; 比较 i 和 0
    jg      .L6                   ; 如果 i > 0，跳回外层循环体


; main 函数结束

    mov     eax, 0                ; 设置返回值为0
    leave                         ; 恢复 main 的栈帧
    ret                           ; 返回操作系统


# 作业5：递归求斐波那契数列
# C语言反汇编代码（GCC / x86-64）
# 使用记忆化递归，支持计算F(100)

# ========================================
# fib(unsigned int)：递归计算斐波那契数
# EDI传入n，RAX返回结果数组的地址
# ========================================

"fib(unsigned int)":
        # 建立栈帧，为局部变量分配48字节空间
        push    rbp
        mov     rbp, rsp
        sub     rsp, 48
        mov     DWORD PTR [rbp-36], edi

        # 当前递归深度加1
        mov     eax, DWORD PTR "active_depth"[rip]
        add     eax, 1
        mov     DWORD PTR "active_depth"[rip], eax

        # 更新最大递归深度
        mov     eax, DWORD PTR "active_depth"[rip]
        mov     edx, DWORD PTR "max_depth"[rip]
        cmp     edx, eax
        jnb     .L2
        mov     eax, DWORD PTR "active_depth"[rip]
        mov     DWORD PTR "max_depth"[rip], eax

.L2:
        # 检查F(n)是否已经计算过
        mov     eax, DWORD PTR [rbp-36]
        movzx   eax, BYTE PTR "ready"[rax]
        test    al, al
        jne     .L3

        # 第一次递归调用：计算F(n-1)
        mov     eax, DWORD PTR [rbp-36]
        sub     eax, 1
        mov     edi, eax
        call    "fib(unsigned int)"

        # 保存F(n-1)的结果地址
        mov     QWORD PTR [rbp-16], rax

        # 第二次递归调用：计算F(n-2)
        mov     eax, DWORD PTR [rbp-36]
        sub     eax, 2
        mov     edi, eax
        call    "fib(unsigned int)"

        # 保存F(n-2)的结果地址
        mov     QWORD PTR [rbp-24], rax

        # 初始化进位carry和循环变量i
        mov     DWORD PTR [rbp-8], 0
        mov     DWORD PTR [rbp-4], 0
        jmp     .L4

.L5:
        # 读取F(n-1)的第i个16位字
        mov     eax, DWORD PTR [rbp-4]
        lea     rdx, [rax+rax]
        mov     rax, QWORD PTR [rbp-16]
        add     rax, rdx
        movzx   eax, WORD PTR [rax]
        movzx   edx, ax

        # 读取F(n-2)的第i个16位字
        mov     eax, DWORD PTR [rbp-4]
        lea     rcx, [rax+rax]
        mov     rax, QWORD PTR [rbp-24]
        add     rax, rcx
        movzx   eax, WORD PTR [rax]
        movzx   eax, ax

        # 两个16位字相加，再加上上一位的进位
        add     edx, eax
        mov     eax, DWORD PTR [rbp-8]
        add     eax, edx
        mov     DWORD PTR [rbp-28], eax

        # 计算memo[n][i]的存储地址
        # 每个斐波那契数占5个16位字
        mov     eax, DWORD PTR [rbp-28]
        mov     esi, eax
        mov     ecx, DWORD PTR [rbp-4]
        mov     edx, DWORD PTR [rbp-36]
        mov     rax, rdx
        sal     rax, 2
        add     rax, rdx
        add     rax, rcx

        # 保存当前16位结果
        mov     WORD PTR "memo"[rax+rax], si

        # 右移16位，得到下一轮需要的进位
        mov     eax, DWORD PTR [rbp-28]
        shr     eax, 16
        mov     DWORD PTR [rbp-8], eax

        # 继续处理下一个16位字
        add     DWORD PTR [rbp-4], 1

.L4:
        # 共处理5个16位字，合计80位
        cmp     DWORD PTR [rbp-4], 4
        jbe     .L5

        # 标记F(n)已经计算完成
        mov     eax, DWORD PTR [rbp-36]
        mov     BYTE PTR "ready"[rax], 1

.L3:
        # 当前递归调用结束，递归深度减1
        mov     eax, DWORD PTR "active_depth"[rip]
        sub     eax, 1
        mov     DWORD PTR "active_depth"[rip], eax

        # 计算并返回memo[n]的地址
        mov     edx, DWORD PTR [rbp-36]
        mov     rax, rdx
        sal     rax, 2
        add     rax, rdx
        add     rax, rax
        add     rax, OFFSET FLAT:"memo"

        # 恢复栈帧，返回上一层
        leave
        ret


# ========================================
# print_big(unsigned short const*)
# 将80位整数转换为十进制输出
# RDI传入大整数数组的地址
# ========================================

"print_big(unsigned short const*)":
        push    rbp
        mov     rbp, rsp
        sub     rsp, 80

        # 保存参数指针，初始化数字个数
        mov     QWORD PTR [rbp-72], rdi
        mov     DWORD PTR [rbp-4], 0

        # 将原始数据复制到栈上的临时数组
        # 避免十进制转换时修改原来的计算结果
        mov     rcx, QWORD PTR [rbp-72]
        lea     rax, [rbp-30]
        mov     edx, 10
        mov     rsi, rcx
        mov     rdi, rax
        call    "memcpy"

.L12:
        # 初始化余数、非零标志和数组下标
        mov     DWORD PTR [rbp-12], 0
        mov     DWORD PTR [rbp-16], 0
        mov     DWORD PTR [rbp-8], 4
        jmp     .L8

.L9:
        # 将上一轮余数左移16位
        # 再与当前16位字组合成被除数
        mov     eax, DWORD PTR [rbp-12]
        sal     eax, 16
        mov     edx, eax
        mov     eax, DWORD PTR [rbp-8]
        cdqe
        movzx   eax, WORD PTR [rbp-30+rax*2]
        movzx   eax, ax
        or      eax, edx
        mov     DWORD PTR [rbp-20], eax

        # 计算当前部分除以10的商
        # 编译器使用乘法和移位优化常数除法
        mov     eax, DWORD PTR [rbp-20]
        mov     edx, eax
        mov     eax, 3435973837
        imul    rax, rdx
        shr     rax, 32
        shr     eax, 3
        mov     edx, eax

        # 将商保存回临时数组
        mov     eax, DWORD PTR [rbp-8]
        cdqe
        mov     WORD PTR [rbp-30+rax*2], dx

        # 计算除以10的余数
        # 余数等于被除数减去商乘10
        mov     ecx, DWORD PTR [rbp-20]
        mov     edx, ecx
        mov     eax, 3435973837
        imul    rax, rdx
        shr     rax, 32
        mov     edx, eax
        shr     edx, 3
        mov     eax, edx
        sal     eax, 2
        add     eax, edx
        add     eax, eax
        sub     ecx, eax
        mov     edx, ecx
        mov     DWORD PTR [rbp-12], edx

        # 检查当前商是否为0
        mov     eax, DWORD PTR [rbp-8]
        cdqe
        movzx   eax, WORD PTR [rbp-30+rax*2]
        movzx   eax, ax
        or      DWORD PTR [rbp-16], eax

        # 从高位向低位继续处理
        sub     DWORD PTR [rbp-8], 1

.L8:
        cmp     DWORD PTR [rbp-8], 0
        jns     .L9

        # 余数加48，转换成ASCII数字字符
        mov     eax, DWORD PTR [rbp-12]
        add     eax, 48
        mov     ecx, eax

        # 将当前数字保存到字符数组
        mov     eax, DWORD PTR [rbp-4]
        lea     edx, [rax+1]
        mov     DWORD PTR [rbp-4], edx
        mov     eax, eax
        mov     BYTE PTR [rbp-64+rax], cl

        # 商不为0时继续除以10
        cmp     DWORD PTR [rbp-16], 0
        je      .L16
        jmp     .L12

.L16:
        nop
        jmp     .L13

.L14:
        # 由于余数按低位到高位保存，需要倒序输出
        sub     DWORD PTR [rbp-4], 1
        mov     eax, DWORD PTR [rbp-4]
        movzx   eax, BYTE PTR [rbp-64+rax]
        movsx   eax, al
        mov     edi, eax
        call    "putchar"

.L13:
        # 输出完所有字符后退出循环
        cmp     DWORD PTR [rbp-4], 0
        jne     .L14
        nop
        nop
        leave
        ret


# ========================================
# main：主程序
# 读取n、初始化数组、调用递归函数并输出
# ========================================

.LC0:
        .string "Enter n (1-100): "
.LC1:
        .string "%u"
.LC2:
        .string "Invalid input."
.LC3:
        .string "F(%u) = "
.LC4:
        .string "Maximum recursive depth: %u\n"

"main":
        # 建立主函数的栈帧
        push    rbp
        mov     rbp, rsp
        sub     rsp, 16

        # 输出输入提示
        mov     edi, OFFSET FLAT:.LC0
        mov     eax, 0
        call    "printf"

        # scanf读取无符号整数n
        # lea取得局部变量地址
        lea     rax, [rbp-12]
        mov     rsi, rax
        mov     edi, OFFSET FLAT:.LC1
        mov     eax, 0
        call    __isoc23_scanf

        # 检查输入是否成功
        cmp     eax, 1
        jne     .L18

        # 检查n是否为0
        mov     eax, DWORD PTR [rbp-12]
        test    eax, eax
        je      .L18

        # 检查n是否超过100
        mov     eax, DWORD PTR [rbp-12]
        cmp     eax, 100
        jbe     .L19

.L18:
        mov     eax, 1
        jmp     .L20

.L19:
        mov     eax, 0

.L20:
        # 根据检查结果决定是否输出错误信息
        test    al, al
        je      .L21
        mov     edi, OFFSET FLAT:.LC2
        call    "puts"

        # 输入无效，返回1
        mov     eax, 1
        jmp     .L23

.L21:
        # 初始化递归终止条件F(0)=0、F(1)=1
        # ready表示对应结果已经计算完成
        mov     BYTE PTR "ready"[rip], 1
        mov     BYTE PTR "ready"[rip+1], 1
        mov     WORD PTR "memo"[rip+10], 1

        # 调用fib(n)计算斐波那契数
        mov     eax, DWORD PTR [rbp-12]
        mov     edi, eax
        call    "fib(unsigned int)"

        # 保存返回的结果数组地址
        mov     QWORD PTR [rbp-8], rax

        # 输出F(n)的前半部分
        mov     eax, DWORD PTR [rbp-12]
        mov     esi, eax
        mov     edi, OFFSET FLAT:.LC3
        mov     eax, 0
        call    "printf"

        # 调用print_big输出完整的大整数
        mov     rax, QWORD PTR [rbp-8]
        mov     rdi, rax
        call    "print_big(unsigned short const*)"

        # 输出换行符
        mov     edi, 10
        call    "putchar"

        # 输出记录的最大递归深度
        mov     eax, DWORD PTR "max_depth"[rip]
        mov     esi, eax
        mov     edi, OFFSET FLAT:.LC4
        mov     eax, 0
        call    "printf"

        # 正常执行结束，返回0
        mov     eax, 0

.L23:
        leave
        ret

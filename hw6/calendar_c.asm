
# 作业6：输出日历
# C语言反汇编代码（GCC / x86-64）
# 主要观察函数调用、条件跳转和循环的汇编实现

# ==============================
# 月份名称及每月天数
# ==============================

.LC0:
        .string "January"
.LC1:
        .string "February"
.LC2:
        .string "March"
.LC3:
        .string "April"
.LC4:
        .string "May"
.LC5:
        .string "June"
.LC6:
        .string "July"
.LC7:
        .string "August"
.LC8:
        .string "September"
.LC9:
        .string "October"
.LC10:
        .string "November"
.LC11:
        .string "December"

# 月份名称指针数组，每个指针占8字节
"monthNames":
        .quad   .LC0
        .quad   .LC1
        .quad   .LC2
        .quad   .LC3
        .quad   .LC4
        .quad   .LC5
        .quad   .LC6
        .quad   .LC7
        .quad   .LC8
        .quad   .LC9
        .quad   .LC10
        .quad   .LC11

# 每月天数数组，每个整数占4字节
"monthDays":
        .long   31
        .long   28
        .long   31
        .long   30
        .long   31
        .long   30
        .long   31
        .long   31
        .long   30
        .long   31
        .long   30
        .long   31


# ==============================
# isLeap(int)：判断闰年
# 参数通过EDI传入，EAX返回结果
# ==============================

"isLeap(int)":
        push    rbp
        mov     rbp, rsp
        mov     DWORD PTR [rbp-4], edi

        # 判断年份能否被400整除
        # 编译器用乘法和移位代替直接除法
        mov     edx, DWORD PTR [rbp-4]
        movsxd  rax, edx
        imul    rax, rax, 1374389535
        shr     rax, 32
        sar     eax, 7
        mov     ecx, edx
        sar     ecx, 31
        sub     eax, ecx
        imul    ecx, eax, 400
        mov     eax, edx
        sub     eax, ecx
        test    eax, eax
        je      .L2

        # 不能被400整除时，继续判断能否被4整除
        mov     eax, DWORD PTR [rbp-4]
        and     eax, 3
        test    eax, eax
        jne     .L3

        # 能被4整除，还需要排除能被100整除的年份
        mov     edx, DWORD PTR [rbp-4]
        movsxd  rax, edx
        imul    rax, rax, 1374389535
        shr     rax, 32
        sar     eax, 5
        mov     ecx, edx
        sar     ecx, 31
        sub     eax, ecx
        imul    ecx, eax, 100
        mov     eax, edx
        sub     eax, ecx
        test    eax, eax
        je      .L3

.L2:
        # 满足闰年条件，返回1
        mov     eax, 1
        jmp     .L4

.L3:
        # 普通年返回0
        mov     eax, 0

.L4:
        movzx   eax, al
        pop     rbp
        ret


# ==============================
# getDays(int, int)：获取月份天数
# EDI=年份，ESI=月份
# ==============================

"getDays(int, int)":
        push    rbp
        mov     rbp, rsp
        sub     rsp, 24

        # 保存传入的年份和月份
        mov     DWORD PTR [rbp-20], edi
        mov     DWORD PTR [rbp-24], esi

        # month-1作为数组索引
        mov     eax, DWORD PTR [rbp-24]
        sub     eax, 1
        cdqe
        mov     eax, DWORD PTR "monthDays"[0+rax*4]
        mov     DWORD PTR [rbp-4], eax

        # 如果不是2月，直接返回天数
        cmp     DWORD PTR [rbp-24], 2
        jne     .L7

        # 2月份需要调用isLeap判断闰年
        mov     eax, DWORD PTR [rbp-20]
        mov     edi, eax
        call    "isLeap(int)"
        test    eax, eax
        je      .L7

        mov     eax, 1
        jmp     .L8

.L7:
        mov     eax, 0

.L8:
        test    al, al
        je      .L9

        # 闰年的2月份增加一天
        add     DWORD PTR [rbp-4], 1

.L9:
        mov     eax, DWORD PTR [rbp-4]
        leave
        ret


# ==============================
# getWeekday(int, int)
# 计算指定月份1日是星期几
# 返回0~6，分别表示星期日到星期六
# ==============================

"getWeekday(int, int)":
        push    rbp
        mov     rbp, rsp
        sub     rsp, 24

        # 保存年份和月份
        mov     DWORD PTR [rbp-20], edi
        mov     DWORD PTR [rbp-24], esi

        # 1900年1月1日是星期一
        mov     DWORD PTR [rbp-4], 1
        mov     DWORD PTR [rbp-8], 1900
        jmp     .L12

.L15:
        # 逐年累加星期偏移量
        # 闰年增加2，普通年增加1
        mov     eax, DWORD PTR [rbp-8]
        mov     edi, eax
        call    "isLeap(int)"
        test    eax, eax
        je      .L13

        mov     eax, 2
        jmp     .L14

.L13:
        mov     eax, 1

.L14:
        add     DWORD PTR [rbp-4], eax
        add     DWORD PTR [rbp-8], 1

.L12:
        # 年份小于目标年时继续循环
        mov     eax, DWORD PTR [rbp-8]
        cmp     eax, DWORD PTR [rbp-20]
        jl      .L15

        # 开始累计目标年份前几个月的天数
        mov     DWORD PTR [rbp-12], 1
        jmp     .L16

.L17:
        # 调用getDays获取当前月份天数
        mov     edx, DWORD PTR [rbp-12]
        mov     eax, DWORD PTR [rbp-20]
        mov     esi, edx
        mov     edi, eax
        call    "getDays(int, int)"

        add     DWORD PTR [rbp-4], eax
        add     DWORD PTR [rbp-12], 1

.L16:
        mov     eax, DWORD PTR [rbp-12]
        cmp     eax, DWORD PTR [rbp-24]
        jl      .L17

        # 总偏移天数对7取余，得到星期
        # 编译器将%7优化为乘法、移位和减法
        mov     eax, DWORD PTR [rbp-4]
        movsxd  rdx, eax
        imul    rdx, rdx, -1840700269
        shr     rdx, 32
        add     edx, eax
        mov     ecx, edx
        sar     ecx, 2
        cdq
        sub     ecx, edx
        mov     edx, ecx
        sal     edx, 3
        sub     edx, ecx
        sub     eax, edx
        mov     ecx, eax
        mov     eax, ecx

        leave
        ret


# ==============================
# 日历输出用的字符串
# ==============================

.LC12:
        .string "\n%d  %s\n"
.LC13:
        .string "Su Mo Tu We Th Fr Sa"
.LC14:
        .string "   "
.LC15:
        .string "%3d"


# ==============================
# printCalendar(int, int)
# 输出指定年月的日历
# ==============================

"printCalendar(int, int)":
        push    rbp
        mov     rbp, rsp
        sub     rsp, 48

        # 保存年份和月份
        mov     DWORD PTR [rbp-36], edi
        mov     DWORD PTR [rbp-40], esi

        # 调用getWeekday计算本月第一天的星期
        mov     edx, DWORD PTR [rbp-40]
        mov     eax, DWORD PTR [rbp-36]
        mov     esi, edx
        mov     edi, eax
        call    "getWeekday(int, int)"
        mov     DWORD PTR [rbp-16], eax

        # 调用getDays获取本月总天数
        mov     edx, DWORD PTR [rbp-40]
        mov     eax, DWORD PTR [rbp-36]
        mov     esi, edx
        mov     edi, eax
        call    "getDays(int, int)"
        mov     DWORD PTR [rbp-20], eax

        # 当前输出列初始化为第一天的星期
        mov     eax, DWORD PTR [rbp-16]
        mov     DWORD PTR [rbp-4], eax

        # 根据月份索引查找月份名称
        mov     eax, DWORD PTR [rbp-40]
        sub     eax, 1
        cdqe
        mov     rdx, QWORD PTR "monthNames"[0+rax*8]

        # printf输出年份和月份名称
        mov     eax, DWORD PTR [rbp-36]
        mov     esi, eax
        mov     edi, OFFSET FLAT:.LC12
        mov     eax, 0
        call    "printf"

        # 输出星期标题
        mov     edi, OFFSET FLAT:.LC13
        call    "puts"

        # 根据第一天的星期补充前面的空格
        mov     DWORD PTR [rbp-8], 0
        jmp     .L20

.L21:
        mov     edi, OFFSET FLAT:.LC14
        mov     eax, 0
        call    "printf"
        add     DWORD PTR [rbp-8], 1

.L20:
        mov     eax, DWORD PTR [rbp-8]
        cmp     eax, DWORD PTR [rbp-16]
        jl      .L21

        # 日期从1号开始输出
        mov     DWORD PTR [rbp-12], 1
        jmp     .L22

.L24:
        # 每个日期占3个字符位置
        mov     eax, DWORD PTR [rbp-12]
        mov     esi, eax
        mov     edi, OFFSET FLAT:.LC15
        mov     eax, 0
        call    "printf"

        # 当前列数加1，达到7列后换行
        add     DWORD PTR [rbp-4], 1
        cmp     DWORD PTR [rbp-4], 7
        jne     .L23

        mov     edi, 10
        call    "putchar"
        mov     DWORD PTR [rbp-4], 0

.L23:
        # 日期加1
        add     DWORD PTR [rbp-12], 1

.L22:
        # 日期不超过本月总天数时继续循环
        mov     eax, DWORD PTR [rbp-12]
        cmp     eax, DWORD PTR [rbp-20]
        jle     .L24

        # 最后一周未满7列时补充换行
        cmp     DWORD PTR [rbp-4], 0
        je      .L26

        mov     edi, 10
        call    "putchar"

.L26:
        nop
        leave
        ret


# ==============================
# main：读取用户输入并调用日历输出过程
# ==============================

.LC16:
        .string "Please input year (1900-2099): "
.LC17:
        .string "%d"
.LC18:
        .string "Invalid year!"
.LC19:
        .string "Please input month (1-12): "
.LC20:
        .string "Invalid month!"

"main":
        push    rbp
        mov     rbp, rsp
        sub     rsp, 16

        # 提示输入年份
        mov     edi, OFFSET FLAT:.LC16
        mov     eax, 0
        call    "printf"

        # 使用scanf读取年份
        # lea将局部变量地址传给scanf
        lea     rax, [rbp-4]
        mov     rsi, rax
        mov     edi, OFFSET FLAT:.LC17
        mov     eax, 0
        call    __isoc23_scanf

        # 检查输入是否成功及年份范围
        cmp     eax, 1
        jne     .L28
        mov     eax, DWORD PTR [rbp-4]
        cmp     eax, 1899
        jle     .L28
        mov     eax, DWORD PTR [rbp-4]
        cmp     eax, 2099
        jle     .L29

.L28:
        mov     eax, 1
        jmp     .L30

.L29:
        mov     eax, 0

.L30:
        test    al, al
        je      .L31

        # 年份无效时输出错误信息并退出
        mov     edi, OFFSET FLAT:.LC18
        call    "puts"
        mov     eax, 1
        jmp     .L37

.L31:
        # 提示输入月份
        mov     edi, OFFSET FLAT:.LC19
        mov     eax, 0
        call    "printf"

        # 读取月份到栈上的局部变量
        lea     rax, [rbp-8]
        mov     rsi, rax
        mov     edi, OFFSET FLAT:.LC17
        mov     eax, 0
        call    __isoc23_scanf

        # 检查月份是否在1~12之间
        cmp     eax, 1
        jne     .L33
        mov     eax, DWORD PTR [rbp-8]
        test    eax, eax
        jle     .L33
        mov     eax, DWORD PTR [rbp-8]
        cmp     eax, 12
        jle     .L34

.L33:
        mov     eax, 1
        jmp     .L35

.L34:
        mov     eax, 0

.L35:
        test    al, al
        je      .L36

        # 月份无效，输出提示并退出
        mov     edi, OFFSET FLAT:.LC20
        call    "puts"
        mov     eax, 1
        jmp     .L37

.L36:
        # 输入合法，调用printCalendar
        # EDI传年份，ESI传月份
        mov     edx, DWORD PTR [rbp-8]
        mov     eax, DWORD PTR [rbp-4]
        mov     esi, edx
        mov     edi, eax
        call    "printCalendar(int, int)"

        # 程序正常结束，返回0
        mov     eax, 0

.L37:
        leave
        ret

#include <stdio.h>
#include <dos.h>

//溢出标志：由 4 号中断服务程序设置
volatile unsigned char overflow_seen = 0;

//保存原来的 4 号中断服务程序
void (__interrupt __far *old_int4)(void);

//保存汇编计算结果 
volatile short sum_result = 0;

/*
 * 自定义 4 号中断服务程序
 * INTO 检测到 OF=1 时，CPU 自动进入该程序。
 */
void __interrupt __far overflow_handler(void)
{
    overflow_seen = 1;
}

/*
 * 使用内联汇编完成 16 位有符号加法。
 * a、b 通过 C 函数参数传入。
 */
void test_add(short a, short b)
{
    overflow_seen = 0;

    _asm {
        mov ax, a           ; AX 保存第一个操作数
        add ax, b           ; 执行 16 位加法，更新 OF 和 CF
        into                ; OF=1 时触发 4 号中断
        mov sum_result, ax  ; 保存加法结果
    }

    printf("%d + %d = %d\n", a, b, sum_result);

    if (overflow_seen)
    {
        printf("OVERFLOW DETECTED!\n");
    }
    else
    {
        printf("NO OVERFLOW.\n");
    }

    printf("-----------------------------\n");
}

int main(void)
{
    printf("Overflow Interrupt Test\n");
    printf("=============================\n");

    //保存原中断向量，并安装自定义中断服务程序
    old_int4 = _dos_getvect(4);
    _dos_setvect(4, overflow_handler);

    // 测试一：正数相加，产生有符号溢出 
    test_add(32767, 1);

    // 测试二：负数相加，产生有符号溢出
    test_add(-32768, -1);

    // 测试三：正常加法，不产生有符号溢出
    test_add(1000, 2000);

    // 恢复原来的 4 号中断向量
    _dos_setvect(4, old_int4);

    printf("Test finished.\n");

    return 0;
}
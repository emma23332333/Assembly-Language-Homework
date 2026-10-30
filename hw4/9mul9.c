#include <stdio.h>

void print_item(int i, int j)
{
    printf("%d*%d=%d\t", i, j, i * j);
}

int main()
{
    int i, j;

    printf("The 9mul9 table:\n");

    // 外层循环
    for (i = 9; i >= 1; i--)
    {
        // 内层循环
        for (j = 1; j <= i; j++)
        {
            // 调用函数，输出一个乘法表达式
            print_item(i, j);
        }
        printf("\n");
    }

    return 0;
}

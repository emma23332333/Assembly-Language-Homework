
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#define MAX_N 100
#define WORD_COUNT 5

/* 使用5个16位整数保存一个斐波那契数 */
static uint16_t memo[MAX_N + 1][WORD_COUNT];
static unsigned char ready[MAX_N + 1];

/* 记录递归深度 */
static unsigned active_depth = 0;
static unsigned max_depth = 0;

/* 递归计算 F(n)，返回结果所在的数组 */
static const uint16_t *fib(unsigned n)
{
    const uint16_t *a;
    const uint16_t *b;
    unsigned i;
    uint32_t carry;

    active_depth++;
    if (active_depth > max_depth)
        max_depth = active_depth;

    if (!ready[n]) {
        /* 递归求 F(n-1) 和 F(n-2) */
        a = fib(n - 1);
        b = fib(n - 2);

        /* 逐字相加，处理进位 */
        carry = 0;
        for (i = 0; i < WORD_COUNT; i++) {
            uint32_t sum =
                (uint32_t)a[i] + b[i] + carry;

            memo[n][i] = (uint16_t)(sum & 0xffffu);
            carry = sum >> 16;
        }

        /* 保存结果，避免后续重复计算 */
        ready[n] = 1;
    }

    active_depth--;
    return memo[n];
}

/* 将大整数转换为十进制并输出 */
static void print_big(const uint16_t *value)
{
    uint16_t work[WORD_COUNT];
    char digits[26];
    unsigned count = 0;
    int i;

    memcpy(work, value, sizeof(work));

    do {
        uint32_t remainder = 0;
        unsigned nonzero = 0;

        /* 每次除以10，保存余数 */
        for (i = WORD_COUNT - 1; i >= 0; i--) {
            uint32_t part =
                (remainder << 16) | work[i];

            work[i] = (uint16_t)(part / 10);
            remainder = part % 10;
            nonzero |= work[i];
        }

        digits[count++] = (char)('0' + remainder);

        if (!nonzero)
            break;

    } while (1);

    /* 逆序输出保存的数字 */
    while (count > 0)
        putchar(digits[--count]);
}

int main(void)
{
    unsigned n;
    const uint16_t *result;

    printf("Enter n (1-100): ");

    if (scanf("%u", &n) != 1 || n < 1 || n > MAX_N) {
        printf("Invalid input.\n");
        return 1;
    }

    /* 初始化递归终止条件 */
    ready[0] = 1;
    ready[1] = 1;
    memo[1][0] = 1;

    result = fib(n);

    printf("F(%u) = ", n);
    print_big(result);
    putchar('\n');

    printf("Maximum recursive depth: %u\n", max_depth);

    return 0;
}

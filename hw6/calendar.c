
#include <stdio.h>

const char *monthNames[12] = {
    "January", "February", "March", "April",
    "May", "June", "July", "August",
    "September", "October", "November", "December"
};

const int monthDays[12] = {
    31, 28, 31, 30, 31, 30,
    31, 31, 30, 31, 30, 31
};

/* 判断闰年：整百年份必须能被400整除 */
int isLeap(int year)
{
    return (year % 400 == 0 ||
           (year % 4 == 0 && year % 100 != 0));
}

/* 获取指定月份的天数 */
int getDays(int year, int month)
{
    int days = monthDays[month - 1];

    if (month == 2 && isLeap(year))
        days++;

    return days;
}

/* 计算每月1日是星期几，0表示星期日 */
int getWeekday(int year, int month)
{
    int weekday = 1;  /* 1900年1月1日是星期一 */

    for (int y = 1900; y < year; y++)
        weekday += isLeap(y) ? 2 : 1;

    for (int m = 1; m < month; m++)
        weekday += getDays(year, m);

    return weekday % 7;
}

/* 按星期排列并输出月历 */
void printCalendar(int year, int month)
{
    int first = getWeekday(year, month);
    int days = getDays(year, month);
    int column = first;

    printf("\n%d  %s\n", year, monthNames[month - 1]);
    printf("Su Mo Tu We Th Fr Sa\n");

    /* 第一周前面需要留空 */
    for (int i = 0; i < first; i++)
        printf("   ");

    for (int day = 1; day <= days; day++) {
        printf("%3d", day);
        column++;

        if (column == 7) {
            printf("\n");
            column = 0;
        }
    }

    if (column != 0)
        printf("\n");
}

int main(void)
{
    int year, month;

    printf("Please input year (1900-2099): ");
    if (scanf("%d", &year) != 1 ||
        year < 1900 || year > 2099) {
        printf("Invalid year!\n");
        return 1;
    }

    printf("Please input month (1-12): ");
    if (scanf("%d", &month) != 1 ||
        month < 1 || month > 12) {
        printf("Invalid month!\n");
        return 1;
    }

    printCalendar(year, month);

    return 0;
}

#include <windows.h>
#include <iostream>
#include <vector>
#include <string>
#include <ctime>
#include <thread>
#include <chrono>

struct ScheduleItem {
    int hour;
    int minute;
    std::wstring title;
    std::wstring message;
};

int main() {
    // 完整作息时间表
    std::vector<ScheduleItem> schedule = {
        // 上午时段
        {9,  0,  L"工作 Task 1", L"时间到了：09:00 - 09:40 工作 Task 1\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {9,  40, L"休息时间",    L"时间到了：09:40 - 09:50 休息\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {9,  50, L"工作 Task 2", L"时间到了：09:50 - 10:30 工作 Task 2\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {10, 30, L"休息时间",    L"时间到了：10:30 - 10:40 休息\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {10, 40, L"工作 Task 3", L"时间到了：10:40 - 11:20 工作 Task 3\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {11, 20, L"休息时间",    L"时间到了：11:20 - 11:30 休息\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {11, 30, L"工作 Task 4", L"时间到了：11:30 - 12:00 工作 Task 4（到午休时间）\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},

        // 下午时段
        {14, 0,  L"工作 Task 5", L"时间到了：14:00 - 14:40 工作 Task 5\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {14, 40, L"休息时间",    L"时间到了：14:40 - 14:50 休息\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {14, 50, L"工作 Task 6", L"时间到了：14:50 - 15:30 工作 Task 6\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {15, 30, L"休息时间",    L"时间到了：15:30 - 15:40 休息\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {15, 40, L"工作 Task 7", L"时间到了：15:40 - 16:20 工作 Task 7\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {16, 20, L"休息时间",    L"时间到了：16:20 - 16:30 休息\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {16, 30, L"工作 Task 8", L"时间到了：16:30 - 17:10 工作 Task 8\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {17, 10, L"休息时间",    L"时间到了：17:10 - 17:20 休息\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {17, 20, L"工作 Task 9", L"时间到了：17:20 - 18:00 工作 Task 9\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},

        // 晚间时段
        {18, 0,  L"晚餐休息",    L"时间到了：18:00 - 19:00 晚餐休息\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {19, 0,  L"工作 Task 10", L"时间到了：19:00 - 19:40 工作 Task 10\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {19, 40, L"休息时间",    L"时间到了：19:40 - 19:50 休息\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {19, 50, L"工作 Task 11", L"时间到了：19:50 - 20:30 工作 Task 11\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {20, 30, L"休息时间",    L"时间到了：20:30 - 20:40 休息\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {20, 40, L"工作 Task 12", L"时间到了：20:40 - 21:20 工作 Task 12\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {21, 20, L"休息时间",    L"时间到了：21:20 - 21:30 休息\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {21, 30, L"工作 Task 13", L"时间到了：21:30 - 22:10 工作 Task 13\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {22, 10, L"休息时间",    L"时间到了：22:10 - 22:20 休息\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"},
        {22, 20, L"工作 Task 13", L"时间到了：22:20 - 23:00 工作 Task 13\n\n点击【确定】知道了并继续，点击【取消】退出闹钟。"}
    };

    std::cout << "=== 闹钟程序已启动，正在监听时间 ===" << std::endl;

    int last_triggered_min = -1; // 记录上次触发的分钟，防止同一分钟内重复弹窗

    while (true) {
        std::time_t now = std::time(nullptr);
        std::tm* local_tm = std::localtime(&now);

        int cur_hour = local_tm->tm_hour;
        int cur_min = local_tm->tm_min;

        if (cur_min != last_triggered_min) {
            for (const auto& item : schedule) {
                if (item.hour == cur_hour && item.minute == cur_min) {
                    last_triggered_min = cur_min;

                    // 播放系统提示音
                    MessageBeep(MB_ICONINFORMATION);

                    // 弹出置顶窗口：MB_OKCANCEL (确定/取消) + MB_TOPMOST (窗口置顶)
                    int ret = MessageBoxW(
                        NULL,
                        item.message.c_str(),
                        item.title.c_str(),
                        MB_OKCANCEL | MB_ICONINFORMATION | MB_TOPMOST
                    );

                    if (ret == IDCANCEL) {
                        std::cout << "用户点击了退出闹钟，程序结束。" << std::endl;
                        return 0;
                    }
                    break;
                }
            }
        }

        // 每隔 5 秒检查一次时间，降低 CPU 占用
        std::this_thread::sleep_for(std::chrono::seconds(5));
    }

    return 0;
}
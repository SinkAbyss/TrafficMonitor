# Windows 11 左对齐任务栏预留网速区域（实验）

适用范围为 Windows 11 主屏、任务栏左对齐、TrafficMonitor 嵌入在通知区左侧。保留应用标签和网速显示。此分支的 C++ 改动让网速窗口跟随通知区的相对坐标，**真正的按钮区留白由 Windows 11 Taskbar Styler 实现**。仅编译程序不会改变 Explorer 布局。测量脚本也能配合原版使用。

## 应用和撤销

1. 打开 TrafficMonitor 任务栏窗口，选好要显示的项目和字体。保持任务栏可见，在仓库根目录运行 `.\tools\Get-TaskbarReservation.ps1`。脚本只输出配置，不写注册表。
2. 在 [Windows 11 Taskbar Styler](https://windhawk.net/mods/windows-11-taskbar-styler) 的 Control styles 里增加一条规则。把输出的 target 填入 Target，把 styles 中的 Margin 字符串填入 Styles 第一行。已有相同目标的 Margin 时先记录原值，合并修改右边距。保留其他规则。
3. 保存后逐步打开带长标题的窗口，检查最后一个按钮能否在网速区之前收缩或合并，网速是否保持可见且能点击。关闭多余窗口、展开并收起托盘、切换显示缩放后复测。系统决定实际合并时机。若按钮仍重叠，可能是当前系统布局不匹配，请撤销规则。
4. 删除新增规则或恢复原值并保存即可撤销。此规则是静态的，退出 TrafficMonitor 后留白仍会存在，也可能影响其他屏幕。改字体、显示项目、偏移或主屏后请重新测量。

## 计算与测试

脚本读取通知区左边缘与监控窗口左边缘的物理像素差，乘以 96 再除以任务栏 DPI，向上取整后加 6 个逻辑像素。可用 `-Gap 8` 调整额外间距。运行 `.\tools\Test-TaskbarReservation.ps1` 测试缩放、负坐标和异常输入。测试不覆盖 Explorer 的实际布局。

参考 [上游问题 #1718](https://github.com/zhongyang219/TrafficMonitor/issues/1718) 和 [社区的右边距方案](https://github.com/ramensoftware/windhawk-mods/issues/674#issuecomment-2105730719)。本规则将目标限定为 TaskbarFrameRepeater，避免改动其他列表。

## ExplorerPatcher

如果检测到 ExplorerPatcher 替换了任务栏，脚本会停止。原生 Windows 11 任务栏下脚本仍会提示兼容性风险。检测窗口类只能判断任务栏类型，不能保证两个工具同时运行时稳定。不要将此规则用于经典任务栏。

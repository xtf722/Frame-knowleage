# 从小例子读懂 Dart、Flutter 和项目代码

[知识库首页](../README.md) · [练习运行方法](../labs/beginner/README.md) · [随手查语法](syntax-desk.md)

如果你认识一些类名，但 `async`、回调、`State<T>` 这些写法本身也不熟，从这里开始。每课直接给出解释、练习和折叠答案，可以自己往下学，不需要每答一道题都等 AI 回复。

<a id="start-here"></a>
## 看得懂需求，暂时写不出代码，从这里开始

**第一次只做 [00 运行第一个程序](00-first-run.md)。** 你只需要改一个空格，猜一次输出。先打开终端跑通，再试着不看答案解释结果。下一次再读 [01 值与函数](01-values-functions.md) 和 [01A 条件判断](01a-conditions.md)，就可以试试[礼物表单的第一题](../besideyou-app/14-gift-validation.md)。

下面的 A、B 是插在原课之间的补充课。选择自己最先卡住的那一行，不必从头读完所有内容。

| 现在卡在哪里 | 先看哪个小例子 | 读完去哪里动手 |
| --- | --- | --- |
| 命令写在哪？保存了怎么重跑？英文错误先看哪一行？ | [00 改一个输入，看三行输出](00-first-run.md) | [八行 Dart 程序](../labs/beginner/first_run.dart) |
| “两个框都必填”要怎么翻译成代码？ | [01A 真假、两个 if 和 Set](01a-conditions.md) | [14 表单校验](../besideyou-app/14-gift-validation.md) |
| 照片按什么顺序查，为什么从 0 开始？ | [04 类型](04-types-nullability.md) → [04A 挨个查位置](04a-collections-loops.md) | [15 照片补传](../besideyou-app/15-photo-retry.md) |
| 明明写了 return，谁还会去改画面？ | [02 回调](02-callbacks.md) → [05 类与 State](05-widget-state.md) → [05A 错误提示从哪里来](05a-notify.md) | [14 回项目看表单](../besideyou-app/14-gift-validation.md) |
| 请求被 await 挡住时，为什么别的代码还能运行？ | [03 等待](03-future-await.md) → [03A 控制回包顺序](03a-controlled-future.md) | [16 旧查询](../besideyou-app/16-slot-receipt.md) |
| 才学会一次 return，怎么又出现了 yield？ | [04A 循环](04a-collections-loops.md) → [04B 每次交一小份](04b-streams.md) | [17 视频分块](../besideyou-app/17-video-stream.md) |

**动手的小习惯**　对每个程序先写“我猜会输出____”。再运行，找到第一处不同，只改一行，重新预测。完整程序一次运行一份，标为“片段”的几行要放回对应函数。[查看实际运行记录](../evidence/beginner-december-validation.md)

## 每课怎么读

1. 先看一个用户动作或小问题，确认这次只要弄懂什么。
2. 读短代码和逐句解释。代码标为“片段”时，先理解它在函数或 State 中的位置。
3. 遇到预测题，停十秒写下结果，再展开答案看原因。
4. 做一个很小的改动，用自己的话解释新结果；完成本课的停止点就进入下一课。

答错时回到答案指向的那一步，不必重新通读全书。已经会的课可以直接做最后一道改动题，通过后跳过正文。

## 第一段：读懂 Dart 写法

| 课 | 本课只解决的问题 | 完成后能做什么 |
| --- | --- | --- |
| [01 值与函数](01-values-functions.md) | 数据怎样交给函数，又怎样交回来？ | 看懂参数、赋值、比较与返回 |
| [02 回调](02-callbacks.md) | 为什么传入 `showPhoto`，却在别处执行？ | 读懂 `onPressed`、匿名函数和箭头 |
| [03 Future 与 await](03-future-await.md) | 开始工作和等待完成分别发生在哪？ | 预测异步执行顺序，取得结果 |
| [04 类型、泛型与空值](04-types-nullability.md) | 尖括号和问号告诉我什么？ | 读懂 `List<String>`、`Future<String>`、`String?` |

## 第二段：读懂 Flutter 页面

| 课 | 本课只解决的问题 | 完成后能做什么 |
| --- | --- | --- |
| [05 Widget 与 State](05-widget-state.md) | 变量变化后，界面怎么跟着变？ | 区分配置、状态和 `setState` |
| [06 生命周期](06-lifecycle.md) | 初始化、重建和最终释放怎样分工？ | 放对初始化、显示与清理代码 |
| [07 配置变化](07-config-updates.md) | 同一份 State 收到新宠物参数怎么办？ | 读懂 `didUpdateWidget` 与身份复用 |
| [08 异步更新界面](08-async-ui.md) | 加载有等待、有错误，页面还可能被关闭怎么办？ | 串起加载、mounted、错误和恢复按钮 |

## 第三段：从小代码走到大项目

| 课 | 本课只解决的问题 | 完成后能做什么 |
| --- | --- | --- |
| [09 旧结果](09-stale-results.md) | 页面还在，为什么 A 的结果不能覆盖后选的 B？ | 区分存活检查和业务归属检查 |
| [10 定时器与监听](10-timers-listeners.md) | 谁安排下一次回调，结束时谁负责取消？ | 识别 Timer、订阅和 listener 的所有者 |
| [11 只追一个动作](11-source-reading.md) | 几千行的文件，怎样只读需要的十几行？ | 用输入、分支、修改、后续动作追代码 |

下面四篇是进入原专题前的短导读。每次只挑一篇，不要求一次通读四个模块。

| 导读 | 只追这一小段 | 后续深入入口 |
| --- | --- | --- |
| [Portrait](guided/portrait.md) | 切换宠物时，旧加载结果怎样失效 | [Portrait 专题](../modules/portrait.md) |
| [Moment](guided/moment.md) | 一张照片怎样按时间前进与暂停 | [Moment 专题](../modules/moment.md) |
| [Wi-Fi](guided/wifi.md) | 网络连接为什么还要和业务请求分开判断 | [Wi-Fi 专题](../modules/wifi.md) |
| [App Update](guided/app-update.md) | 下载完成以后，为什么还要等待明确安装动作 | [App Update 专题](../modules/app-update.md) |

## 不用重学所有已经理解的内容

可以用三道题确定入口，答案在对应课程中：

- 能解释“函数调用已开始，但调用方没有等待”？从 03 的最后练习检查，再看 04。
- 能解释“变量改变但不主动安排 build”？从 05 的练习检查，再看 06。
- 能解释“State 没销毁，参数却从 A 变 B”？从 07 的练习检查，再看 08。

会背一个方法名和能修改一段代码是不同的进度。课程不会因为你看过一页就自动标为掌握，也不要求按固定天数完成。

## 用 AI 的时候，按一课而不是一道题推进

可以直接使用这个请求：

> 带我学习 Frame 知识库第 08 课。先用一个小例子讲清本课，再给我三道逐渐变化的练习。把答案折叠起来，让我自己核对；只在我解释错或追问时停下来。一次只引入一个必要概念，不展开大型源码。

也可以把自己的解释发给 AI，让它只指出遗漏的条件。完整阅读与复习方式见 [复习计划](../review/plan.md)。

## 内容适用范围

课程示例是原创教学程序，不是产品源码。基础方法以每课官方文档为依据；模块导读沿用原专题记录的 2026-09-09 源码快照。进入当前项目时先按 [来源说明](../evidence/README.md) 核对，不从练习结果推定真实设备行为。

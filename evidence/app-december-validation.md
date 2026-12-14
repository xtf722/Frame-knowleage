# App 动手四课复核记录

[课程](../besideyou-app/README.md#december) · [离线练习](../labs/app-december/README.md) · [来源索引](app-december-source-map.md) · [文件指纹](app-december-sources.json)

核对日期为 2026-12-14。本次改动限于知识库。选题依据是 App 的实际提交、维护文档、实现和测试断言。讲义中的改写例子和练习使用原创教学代码。个人掌握情况留给学习者填写。

## 更新前

知识库 `main` 基线为 `984f33e`，本地默认检查覆盖 67 篇 Markdown，结构和内部链接错误为 0。

| 历史清单 | 对照对象 | 内容发生变化的文件数 / 清单总数 |
| --- | --- | ---: |
| `app-sources.json` | 手机 App 工作区 | 55 / 59 |
| `app-october-sources.json` | 手机 App 工作区 | 21 / 26 |
| `sources.json` | Frame 工作区 | 17 / 67 |
| `blog-sources.json` | Frame 工作区 | 11 / 35 |

四份旧清单的结构与链接检查均无错误。文件变化表示本地字节与历史指纹不同。清单间有重叠，不能相加统计，更不能据此认定功能失效。保留历史快照，本次只复核四课涉及的内容。

## 文档和代码

| 实际检查 | 结果 |
| --- | --- |
| `python -X utf8 -B tools/verify_knowledge.py` | 75 篇 Markdown，结构与内部链接错误 0 |
| 同一命令加 `--manifest evidence/app-december-sources.json --source-root /path/to/besideyou-flutter` | 35 份文件指纹匹配，结构和内部链接错误 0 |
| `dart analyze labs/app-december` 及 `dart format --output=none --set-exit-if-changed labs/app-december` | Dart 3.12.1，无分析问题，无待格式化文件 |
| 从讲义提取第 14、15、17 课标为独立程序的代码分别运行 | 依次得到预期的空白判断、缺失位置和块长。第 16 课为方法片段，对应行为由完整练习覆盖 |
| `dart labs/app-december/check.dart` 和逐课运行 | 四题参考演示均通过，退出码 0 |
| 初始 `my_answers.dart` 加 `--mine`，逐课及合并检查 | 四个预设错误都被对应输入检出，退出码 1。用独立副本填入参考函数后，四题都通过 |
| 第 14 课加测制表符 | 正确预期通过，刻意写错预期后被检出 |
| 课号 `18` | 提示用法，退出码 64 |

初次在受限 Windows 环境运行故意失败的练习时，输出已检出错误，进程退出码出现句柄异常。用同一 SDK 在普通本机进程中复核，确认四题的失败退出码为 1。随库提供的 `my_answers.dart` 保留练习起点，`check.dart` 默认运行参考解。

## 复核重点与限制

- 对照 UI 和逻辑两层，区分输入变化、确认校验和上传。照片重试区分教学三图与测试四图，先补好中间项再演示换图。
- 空位用例先点白色加号打开报价，再启动旧刷新，最后确认解锁。刷新中首次点击加号会被拦截，操作顺序会影响复现。
- 视频文件缓冲区与模拟器进程对照使用不同基线。第 17 课的数值来自历史测量记录，未重新测量。
- 没有运行产品 Flutter 测试、构建、模拟器、真机、真实服务或支付。Dart 练习只验证受控输入和时序。离线链接检查不验证外部网址或私有仓库权限。

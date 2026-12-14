# 四个 Dart 小练习

[从第 14 课开始](../../besideyou-app/14-gift-validation.md) · [查看四课路线](../../besideyou-app/README.md#december) · [本次运行记录](../../evidence/app-december-validation.md)

第一次只改一个函数。你负责写判断条件，检查程序负责造数据、对答案。只需已有的 Dart 3 SDK。全程离线，无需 Flutter 项目、第三方包、模拟器或登录。

## 第一次，跟着做一遍

1. 用编辑器打开这份知识库，在能看到 `README.md`、`labs`、`besideyou-app` 的目录打开终端。运行 `dart --version`，确认能看到 Dart 版本号。
2. 打开 [my_answers.dart](my_answers.dart)，只看第一个函数。名称是空字符串，描述是空格加换行。先猜程序会认出几项。
3. 在终端运行下面这行。初始答案有意漏掉了一个判断，出现“请再试一次”说明已经进入练习。

```sh
dart labs/app-december/check.dart 14 --mine
```

你会看到一条具体的反例。

```text
期望 [名称, 描述]，实际 [名称]。分别检查两个字段，想想一个空格的长度是多少。
```

4. 想想为什么第一个字段能被发现，第二个却漏掉了。只改 `my_answers.dart`，保存后用终端的上箭头再运行一次。若下一个输入又失败，看看这次漏掉的是哪个字段。
5. 看到“第 14 课通过”后，再给自己造一个不同的输入。如果卡住，先看[第 14 课](../../besideyou-app/14-gift-validation.md)的小例子。去掉 `--mine` 可以看参考输出，不会覆盖你的文件。

## 下一题换哪条命令

| 只跑这一题 | 在 `my_answers.dart` 里改 | 先在纸上算 |
| --- | --- | --- |
| `dart labs/app-december/check.dart 14 --mine` | [missingFields](../../besideyou-app/14-gift-validation.md) | 只有空格的名称应该报错吗？ |
| `dart labs/app-december/check.dart 15 --mine` | [pendingSlots](../../besideyou-app/15-photo-retry.md) | 0、2 已经成功，缺了哪个位置？ |
| `dart labs/app-december/check.dart 16 --mine` | [canApply](../../besideyou-app/16-slot-receipt.md) | 版本 1 返回时已经是版本 2，写不写？ |
| `dart labs/app-december/check.dart 17 --mine` | [chunkLengths](../../besideyou-app/17-video-stream.md) | 9 个字节每次最多给 4 个，最后一块多大？ |

`dart labs/app-december/check.dart --mine` 会检查全部四题。只做了一题时，其他题显示未通过很正常。`dart labs/app-december/check.dart` 跑四题参考演示，完整参考函数在 [check.dart](check.dart) 末尾。初次阅读可以略过检查器的参数处理和测试代码。

## 按现象排查

| 看到什么 | 先查哪里 |
| --- | --- |
| 找不到 `dart` 命令 | 当前终端是否能使用已有 SDK。暂时也可以用每课的表格手算 |
| 找不到 `check.dart` | 检查终端目录。若已在 `labs/app-december`，使用 `dart check.dart 14 --mine` |
| 修改后永远显示“参考演示” | 核对命令末尾的 `--mine`，以及文件是否已保存 |
| 还没出现题号就报错 | 先读编译器指向的文件和行号，检查四个函数的括号、分号、参数。Dart 会一起编译整个答案文件 |
| 通过了但不明白为什么 | 只换一个输入，先说预期，再手算一轮。把猜错的第一步写入[复盘卡](../../review/note-template.md) |

这里模拟的是字段、位置、版本和块长。第 16 题用 `Completer` 控制返回顺序。第 17 题只生成整数，重复打开的是教学流。练习不渲染页面、不传照片、不验证服务端回执，也不能测量实际内存。

## 通过以后，自己再补一条测试

第 14 题通过后，打开 [check.dart](check.dart) 搜索 `tap(' 球 '`，紧接着新增一条调用。前两个参数分别是名称和描述，第三个参数写你预计会提示的字段列表。试试“名称有字，描述只有制表符”。把这条检查放在最后一次完整填写之前，避免改变那次提交的计数。

<details>
<summary>写完再核对</summary>

这是放在 `gift` 函数里的单行调用，依赖其中的 `tap`。

```dart
  tap('小球', '\t', ['描述']);
```

重新运行第 14 题。再把你新加这行的预期暂时改成 `['名称']`，看它能否报出不一致，最后改回正确预期。这样你也亲手确认了新测试确实会检查结果。

</details>

## 下次遇到需求时试一次

先用自己的话写一句“给定什么输入，做什么操作，应该看到什么，绝不能发生什么”。再把这句话交给 AI，请它给一个能推翻自己判断的输入，先别给出代码。自己补一条判断、跑一次、说出变化后，再对照已有实现。一次只练其中一步也可以。

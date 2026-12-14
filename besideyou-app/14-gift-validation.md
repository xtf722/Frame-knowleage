# 14　点了 Wrap，为什么两个输入框都要提示？

[四课入口](README.md#december) · [练习](../labs/app-december/README.md) · [源码定位](../evidence/app-december-source-map.md#gift) · [下一课](15-photo-retry.md)

**先做一件小事。** 已经选好照片，名称没填，描述框里敲了一个空格和一次回车。你按下 `Wrap my gift`。哪几处要变红？照片上传了几次？把你的两个答案写在纸上。

这一课只看活动开放、费用已确认、没有旧请求待核对的新草稿。第一次读到“自己改两行”就可以停。如果还没自己运行过 Dart，先试 [00 改一个空格](../beginner/00-first-run.md)。遇到 `String`、`bool` 或 `return`，可以先看[值与函数](../beginner/01-values-functions.md)。

## 把需求变成可以检查的结果

<details>
<summary>写完再展开，核对刚才的两个答案</summary>

名称和描述都要在框内提示，上传次数是 0。输入框能装下空格，业务上仍然算缺项。只检查有没有红字，会漏掉“已经开始上传”的错误。

</details>

把“两个字段必填”拆开，试着再加一行自己的输入。下表每行都从可编辑状态点击一次，假设照片尚未上传，其他条件不变。`\n` 表示换行。

| 名称 | 描述 | 应提示 | 允许走到照片上传吗 |
| --- | --- | --- | --- |
| `''` | `' \n '` | 名称、描述 | 否 |
| `'球'` | `'   '` | 描述 | 否 |
| `' '` | `'一起玩'` | 名称 | 否 |
| `' 小 球 '` | `'一起玩'` | 无 | 是，是否受理还要等结果 |

为什么要保留中间两行？如果代码只校验了名称，第一行也可能亮红灯，但第二行会把错误暴露出来。

## 先读懂一行

以下是独立 Dart 程序，先猜三行输出。可以把它放进空白文件里运行。

```dart
void main() {
  final raw = ' \n ';
  print(raw.isEmpty);
  print(raw.trim().isEmpty);
  print(' 小 球 '.trim());
}
```

<details>
<summary>逐句看值是怎么变的</summary>

1. `raw` 里有空格和换行，因此第一行是 `false`。
2. 从左到右读 `raw.trim().isEmpty`。先拿到原字符串，`trim()` 返回去掉首尾空白的结果，再问它长度是不是 0。第二行是 `true`。`raw` 仍是原值。
3. 最后一行输出 `小 球`，中间的空格保留。删掉所有空格会改掉用户写的名字。

</details>

不确定两个条件怎样配合时，先看 [01A 逐行跟着缺项集合走](../beginner/01a-conditions.md)。

现在看这个教学函数。`Set<String>` 是一组不重复的字符串，`add` 把一个名字放进去。这里返回具体缺项，让调用方知道哪几个框该变红。

先到 [my_answers.dart](../labs/app-december/my_answers.dart) 找 `missingFields`，把刚学会的空白判断用到两个字段上。先自己试一次，下面再核对写法。

<details>
<summary>展开对照代码</summary>

```dart
Set<String> missingFields(String name, String description) {
  final missing = <String>{};
  if (name.trim().isEmpty) missing.add('名称');
  if (description.trim().isEmpty) missing.add('描述');
  return missing;
}
```

</details>

两个 `if` 各自检查一次。假如名称不合格就立即 `return`，同时缺两项的人只能先看到第一项。等两个检查都做完，再由调用者在集合非空时停止提交。`final` 固定的是变量指向的集合，仍可以往这个集合里加元素。

## 自己改两行

在知识库根目录打开 [my_answers.dart](../labs/app-december/my_answers.dart)，只看 `missingFields`。先运行一次，看清程序具体把哪项漏掉了，再对照上面的输入表修改。保存后运行同一条命令。

```sh
dart labs/app-december/check.dart 14 --mine
```

通过后，合上本页，再把这两行写一遍。给自己加一道题，把“名称、描述”换成“反馈标题、正文”，给出一个只有第二项缺失的输入和一条“不应调用发送”的断言。

## 回到 App，找出是谁让页面变化

还分不清“返回结果”和“通知界面”时，先试 [05A 把通知这行注释掉](../beginner/05a-notify.md)。用控制台看错误字段和回调分别发生了什么。

**2026-12-14 读码快照。** 按顺序搜索下列符号，先不用打开支付和上传实现。

| 用户操作 | 代码做的判断和写入 | 屏幕上的结果 |
| --- | --- | --- |
| 还没点按钮 | 新表单没有这两项错误 | 空框仍显示正常提示 |
| 点击按钮 | `_wrap` 调用 `ChristmasGiftSession.confirm`。新草稿收集缺项，写入 `_issues`，提前返回 `false` | 留在编辑页，保留照片和文字 |
| 函数提前返回 | `finally` 解除提交中状态，会话有效时 `notifyListeners()`。`ListenableBuilder` 监听会话，`_GiftField` 按错误和文字绘制 | 对应框出现红色描边和框内提示。只用原生 hint 会被已输入的空白挡住 |
| 只补好名称 | `updateName` 保存原文，有效时通过 `_clearIssue` 移除名称错误 | 名称提示消失，描述提示仍在 |
| 补完描述，再点按钮 | 校验通过才走上传、保存本次请求、提交。编辑页收到受理结果并且页面仍挂载，才切到 `wrapping` | 只输入文字不会自动提交，照片上传成功也不足以进入包装页 |

**再猜一次。** 已经消掉名称错误后，把名称擦空，还没再点按钮，红字会立刻回来吗？

<details>
<summary>看 updateName 和 confirm 各做了哪一半</summary>

不会。这里的输入回调负责清除已有错误，填成空白时没有新增错误。下一次确认才重新收集缺项。若你猜会立刻变红，回去找真正把 `name` 放进错误集合的那一处。

</details>

排查时，先看会话测试怎样断言上传为 0、待确认请求为空。再看 Widget 测试怎样用提示文字的两个角判断它落在框内。前者能发现偷偷上传，后者能发现提示跑到框外。找到这两处就停。

**过关标准**　给你一张只有红字的截图，你能指出还缺哪条证据，并独立写出两个空白判断。

[核对字符串语义](https://api.dart.dev/dart-core/String/trim.html) · [核对 ListenableBuilder](https://api.flutter.dev/flutter/widgets/ListenableBuilder-class.html) · [下一课，三张图只补传一张](15-photo-retry.md)

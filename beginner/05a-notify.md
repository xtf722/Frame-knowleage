# 05A　返回了 false，输入框为什么会变红？

[基础路线](README.md#start-here) · [先修，回调](02-callbacks.md) · [先修，类与 State](05-widget-state.md) · [回到礼物表单](../besideyou-app/14-gift-validation.md)

假如一个函数只写了 `return false;`，没有谁把这个值用到界面上，Flutter 知道要把哪个输入框画红吗？

把一次点击拆成两条线。一条线告诉调用按钮的代码“接下来要不要继续”。另一条线告诉关心表单状态的地方“有变化，来重新读”。两条线传的内容和接收人都可能不同。

## 从一个普通对象开始

下面是完整的 Dart 控制台程序。我们让一个函数扮演“收到通知后读一次状态的人”，用打印文字观察先后顺序。只看名称，先不处理描述、费用或网络。

```dart
class GiftDraft {
  String name = '';
  bool showError = false;

  void edit(String value) {
    name = value;
  }

  bool confirm(void Function() notify) {
    try {
      showError = name.trim().isEmpty;
      if (showError) return false;
      return true;
    } finally {
      notify();
    }
  }
}

void main() {
  final draft = GiftDraft();
  void readAgain() {
    print('收到通知，显示错误吗？${draft.showError}');
  }

  draft.edit(' ');
  final accepted = draft.confirm(readAgain);
  print('调用者可以继续吗？$accepted');
}
```

### 按 main 的顺序读

1. `GiftDraft()` 创建一个对象。`name` 和 `showError` 写在类里面、方法外面，叫字段。只要还在用这份对象，下次方法调用就能读到它保存的值。
2. `void readAgain()` 定义了一个小函数，目前没有调用它。它可以读到外面的 `draft`。字符串里的 `${draft.showError}` 表示先算大括号里的表达式，再把值插入文字。
3. `draft.edit(' ')` 把一个空格传给 `value`。`value` 是本次调用的参数，`name = value` 把它留在对象里。`final draft` 固定变量指向的对象，这个对象的可变字段仍能改。
4. `draft.confirm(readAgain)` 把函数交过去。进入 `confirm` 后，这个函数在参数列表里叫 `notify`。看到 `notify()` 才真正调用。
5. `accepted` 保存 `confirm` 交回的布尔值。最后一行只关心能否继续。

**先猜。** 哪句先打印？`return false` 已经写在 `notify()` 前面了，后者还能执行吗？

<details>
<summary>用一次空白输入追到最后一行</summary>

| 当前走到哪里 | name | showError | 发生了什么 |
| --- | --- | --- | --- |
| 创建对象 | `''` | false | 还没点确认，不显示错误 |
| `edit` 结束 | `' '` | false | 只改了名字 |
| 进入 `confirm` | `' '` | true | 去掉空白后为空，把判断结果写进字段 |
| 遇到 `return false` | `' '` | true | 准备将 false 交回调用者 |
| 经过 `finally` | `' '` | true | 调用 readAgain，先打印“收到通知，显示错误吗？true” |
| 回到 `main` | `' '` | true | 再打印“调用者可以继续吗？false” |

`try` 里的分支提前返回时，也会先走 `finally`。这个例子里收尾正常完成，调用者随后收到原本要返回的值。`finally` 也会在异常向外传递前执行，它不负责把异常变成成功。

</details>

## 做两次小实验

**实验一**　把 `draft.edit(' ');` 换成 `draft.edit('小球');`。两行布尔值各变成什么？

**实验二**　恢复空格输入，把 `notify();` 临时改成 `// notify();`。再在 `main` 最后加一行 `print(draft.showError);`。错误字段有没有变？收通知的函数运行了吗？

<details>
<summary>先运行再展开</summary>

第一次依次打印 false 和 true。第二次看不到“收到通知”那行，但调用者拿到 false，最后仍能读到错误字段为 true。赋值已经发生，少的是通知。`//` 后面是注释，这一行不会运行。

这个程序的 `notify` 只调用一个传入的函数。Flutter 可以有多个监听者，真实的重建和绘制也有自己的调度。控制台打印顺序不能代替屏幕出现的时间。

</details>

## 现在回到第 14 课的实际名字

这里的两条线也可以画出来。

```text
点击确认 → 会话写入缺项
              ├─ 收尾时发通知 → 监听组件安排重建 → 重读缺项，显示提示
              └─ 调用者拿到 false → 留在当前步骤
```

图中两条线分别表示信息传给谁。图上第一行的提示不保证早于调用者拿到结果就已经画好。

在[项目源码索引](../evidence/app-december-source-map.md#gift)里只选 `christmas_gift_activity.dart`、`christmas_gift.dart` 和 `christmas_gift_sheet.dart`。看见陌生的排版代码可以先跳过。

| 你熟悉的动作 | 去找什么 | 到这里知道什么就可以停 |
| --- | --- | --- |
| 输文字 | `onChanged`、`updateName` | 用户输入时，回调收到当前文字。补上有效名称可以清除之前的名称错误 |
| 点 Wrap | `_wrap`、`confirm` | 这次有哪些缺项，由会话写到 `_issues`。返回值还供按钮的处理逻辑决定是否进入下一步 |
| 缺项时结束提交 | `finally`、`notifyListeners` | 提交状态复位，会话仍有效时通知监听者 |
| 画出提示 | `ListenableBuilder`、`_GiftField` | 监听组件安排重新构建，读取缺项和当前文字，决定哪个框里显示哪条提示 |

[第 05 课](05-widget-state.md)的点赞数字保存在自己的 State 中，`setState` 的回调同步修改字段，框架再安排构建。这里关键的错误信息由会话保存，监听它的组件在收到通知后重读。两条路径都要找到“谁保存值”和“谁安排重新读”。即使漏了一次通知，其他原因触发的重建也可能读到新值，不能靠偶然更新判断接线正确。

**完成标准**　看到“点击没反应”，你能依次检查回调有没有进、值有没有写、通知有没有发、界面有没有读对字段。再回[第 14 课](../besideyou-app/14-gift-validation.md)解释为什么补完文字也不会自动上传。

2026-12-14 核对 [Dart 类](https://dart.dev/language/classes)、[异常与 finally](https://dart.dev/language/error-handling)、Flutter [notifyListeners](https://api.flutter.dev/flutter/foundation/ChangeNotifier/notifyListeners.html)、[ListenableBuilder](https://api.flutter.dev/flutter/widgets/ListenableBuilder-class.html) 和 [setState](https://api.flutter.dev/flutter/widgets/State/setState.html)。本例使用 Dart 3，Flutter 部分只做阅读对照。

# 01A　把“两个都必填”写成判断

[基础路线](README.md#start-here) · [先修，值与函数](01-values-functions.md) · [回到礼物表单](../besideyou-app/14-gift-validation.md)

你会把“必填”解释给同事听。现在试着让电脑也按这句话办。只看文字，新草稿、照片已选好，暂时不管后续上传。

## 第一步，先把一句话变成四个例子

先把“有名字吗”和“有描述吗”当成两个只能回答真假的问题。两项都有才允许继续。先遮住最后一列。

| `hasName` | `hasNote` | 要提示什么 | 可以继续吗 |
| --- | --- | --- | --- |
| false | false | 名称和描述 | false |
| true | false | 描述 | false |
| false | true | 名称 | false |
| true | true | 无 | true |

`hasName && hasNote` 要求两边都为真。`hasName || hasNote` 只要一边为真就成立。`!hasName` 把“有名称”反过来读成“缺名称”。

**试着自己填。** 名称是“球”，描述是一个空格。下面三个表达式分别是什么值？

```dart
void main() {
  final hasName = '球'.trim().isNotEmpty;
  final hasNote = ' '.trim().isNotEmpty;
  print(hasName && hasNote);
  print(hasName || hasNote);
  print(!hasName || !hasNote);
}
```

<details>
<summary>展开，把变量换成 true 和 false</summary>

`hasName` 为真，`hasNote` 为假。第一行 `true && false` 得到 `false`，第二行 `true || false` 得到 `true`，第三行 `false || true` 也得到 `true`。

第一行问“能不能继续”，第三行问“要不要拦下”。问法相反，得到的答案也相反。第二行如果用在提交按钮上，就会放过只填了名称的人。

</details>

还有一个细节。`&&` 左边已经是假，整个结果一定是假，就跳过右边。`||` 左边已经是真，同样跳过右边。这叫短路求值。如果右边的函数还负责登记错误，跳过它就可能漏掉第二个提示。

## 第二步，亲手跟踪两个 if

`if (条件) { 动作 }` 读作“条件为真才执行这段动作”。看下面的小程序。先猜同时缺两项时会打印几行，哪一行不会出现。

```dart
void submit(String name, String note) {
  final missing = <String>{};
  if (name.trim().isEmpty) {
    missing.add('名称');
  }
  if (note.trim().isEmpty) {
    missing.add('描述');
  }
  print(missing);
  if (missing.isNotEmpty) return;
  print('开始上传');
}

void main() {
  submit(' ', '');
  print('回到按钮');
}
```

<details>
<summary>跟着 missing 走一遍</summary>

| 走到哪儿 | 做了什么 | missing 的内容 |
| --- | --- | --- |
| `<String>{}` | 创建只装字符串的空集合 | `{}` |
| 第一个 `if` | 名称去掉空格后为空，加入名称 | `{名称}` |
| 第二个 `if` | 描述也是空的，再加入描述 | `{名称, 描述}` |
| `print(missing)` | 显示当前缺项 | `{名称, 描述}` |
| `return;` | 结束这一次 submit | 不再执行“开始上传” |
| 回到 `main` | 从调用的下一行继续 | 显示“回到按钮” |

这里一共两行输出。`return;` 只结束当前函数。若函数声明返回 `bool`，则用 `return false;` 这样的写法把值交还给调用者。调用者收到它后怎么做，要看下一句。

</details>

### 为什么这里用了 Set

`<String>{}` 是空的 `Set<String>`。集合适合回答“某种错误有没有出现”。重复 `add('名称')` 也只保留一项。`<String>[]` 是有顺序、可以重复存放文字的列表。没有类型提示时，`final value = {};` 建立的是空 Map。注意方括号、大括号和尖括号的位置。

项目里还会遇到集合内部的 `if`。下面是替换上面“建集合和两个判断”的片段，仍在 `submit` 内使用 `name` 和 `note`。

```dart
final missing = <String>{
  if (name.trim().isEmpty) '名称',
  if (note.trim().isEmpty) '描述',
};
```

读到每个 `if`，就问要不要把后面的那一项放进集合。外面包着大括号，最终得到一份集合。

## 第三步，自己加一个要求

把上面的完整程序单独存为 `labs/beginner/conditions.local.dart`，运行 `dart labs/beginner/conditions.local.dart`。先试试只填描述。再给 `submit` 加第三个参数 `bool hasPhoto`。当它为假时，给缺项加上“照片”。先写测试输入，预期同时显示名称和照片，不能打印“开始上传”。

<details>
<summary>展开最小改动，自己对照三处</summary>

函数开头改成 `void submit(String name, String note, bool hasPhoto) {`。在 `print(missing);` 前加 `if (!hasPhoto) missing.add('照片');`。调用改为 `submit(' ', '一起玩', false);`。预期先打印 `{名称, 照片}`，再打印 `回到按钮`。

用 `submit('球', '一起玩', true);` 验证成功路径。应先出现 `{}`，再出现“开始上传”和“回到按钮”。程序只打印文字，不会发送任何请求。

</details>

**过关标准**　你能给出一个让 `||` 和 `&&` 结果不同的输入，解释两个 `if` 为什么要各走一次。现在去[第 14 课](../besideyou-app/14-gift-validation.md)改 `missingFields`。练习函数返回缺项集合，由外面的调用者决定是否上传。

2026-12-14 核对 Dart 3 的[运算符](https://dart.dev/language/operators)、[条件分支](https://dart.dev/language/branches)和[集合元素](https://dart.dev/language/collections)。两个完整程序可分别运行，[方法见这里](00-first-run.md)。

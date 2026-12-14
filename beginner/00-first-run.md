# 00　第一次运行 Dart，亲手改一个值

[入门路线](README.md#start-here) · [打开完整文件](../labs/beginner/first_run.dart) · [下一步，值与函数](01-values-functions.md)

**今天只解决一个问题。** 有人给你一段代码，你怎么知道它做了什么，改完又怎么证明自己的猜测？

不用先会 Flutter。下面八行就是整个程序。先找出它从哪里开始，猜最后会显示 `true` 还是 `false`。

```dart
void main() {
  String name = '  球  ';
  String clean = name.trim();
  bool missing = clean.isEmpty;
  print('原文[$name]');
  print('去空白后[$clean]');
  print('缺少名称吗？$missing');
}
```

## 第一次，让它跑起来

1. 在电脑上用编辑器打开本地的 `Frame-knowleage` 文件夹。看到 `beginner`、`besideyou-app` 和 `labs` 并排放着，就找对了。在 VS Code 里可以用“终端 → 新建终端”。
2. 在终端里输入下面两条命令，每行按一次回车。`dart` 是执行程序的工具，后面是文件相对于当前文件夹的位置。上面八行属于文件内容，下方两行才写进终端。
3. 如果现在只用手机看 GitHub，也可以先在纸上写出三行输出，再展开答案。

```sh
dart --version
dart labs/beginner/first_run.dart
```

<details>
<summary>展开看第一次运行的三行输出</summary>

```text
原文[  球  ]
去空白后[球]
缺少名称吗？false
```

方括号是我们特意打印出来的，方便看清文字两侧还有几个空格。最后一行问的是“是否缺少”，有名字就回答 `false`。

</details>

## 第二次，按执行顺序看每一行

遇到 `=`，先算右边，再把结果存到左边。拿纸分成三列，列名写 `name`、`clean`、`missing`。每走一行，只填这行改变的格子。

| 看这里 | 用自己的话读 | 这一步得到什么 |
| --- | --- | --- |
| `void main() {` | 从这里进入程序，直到配对的 `}` | `void` 表示调用者不用从这个函数取结果 |
| `String name = '  球  ';` | 给一段文字起名叫 name。引号圈住文字，分号结束这条语句 | 左右各有两个空格 |
| `String clean = name.trim();` | 从 name 取到文字，调用它的 `trim()` 方法，把处理结果存到 clean | clean 是 `'球'`，name 还保留原文 |
| `bool missing = clean.isEmpty;` | 读取 clean 的 `isEmpty` 属性，问它是不是空字符串 | 一个真假值 `false` |
| `print('原文[$name]');` | 把 name 的值放到 `$name` 那个位置，输出这一整行 | 后两条 `print` 同理 |

点号后面可以跟不同的东西。`trim()` 的括号表示调用这个方法，`isEmpty` 在这里是可以直接读取的属性。想知道代码有没有修改原文，就对比前两行输出。

## 第三次，改一个输入

把 `labs/beginner/first_run.dart` 另存为同目录下的 `mine.local.dart`。本知识库会忽略这份个人练习文件。把副本第二行引号里的内容换成一个空格，保留两边英文单引号。保存文件，回到知识库根目录的终端，运行 `dart labs/beginner/mine.local.dart`。以后每次保存后，按上箭头可以找回这条命令。**先说出哪一行会从 false 变成 true。**

<details>
<summary>改完再核对</summary>

```text
原文[ ]
去空白后[]
缺少名称吗？true
```

第一行的两个括号之间还有一个空格，第二行没有。它们经过 `trim()` 后才有了不同。若只看到 `true` 就停下，会漏掉是哪一步把空格处理掉了。

</details>

再换成 `' 小 球 '`。如果你猜会得到 `小球`，试着把前两行输出并排写一下。`trim()` 只处理两端。

## 第四次，故意看懂一条报错

继续用刚才的副本。

在副本里暂时把 `bool missing` 写成 `String missing`，保存并运行。找到第一条包含文件名、行号和错误原因的提示。不同 SDK 的英文措辞可能不同。

<details>
<summary>不知道从哪里下手时看这里</summary>

这次运行时看到 `4:26`，表示第 4 行、第 26 列。报错里同时出现了 `bool` 和 `String`。先看等号左边，它现在要求放一段文字。再看右边，`isEmpty` 回答的是“是或否”。两边类型对不上。改回 `bool` 再运行。把 `true` 写进引号会得到字符串，后面拿它做条件判断又会出问题。

</details>

| 遇到的现象 | 先查哪一处 |
| --- | --- |
| 提示找不到 `dart` | 当前终端没有找到 Dart 工具。先用本页输入表手算，确认已有 SDK 的终端能运行 `dart --version` |
| 找不到文件 | 看终端路径。如果已经进入 `labs/beginner`，只要输入 `dart first_run.dart` |
| 改了却和原来一样 | 确认保存成功，运行的文件名和你正在修改的文件一致 |
| 第一条错误指向下一行 | 也看上一行结尾的引号、括号和分号，修一处后重新运行 |

后续课程里标有“独立程序”的代码，可以一次复制一份到新的 `*.local.dart` 文件里，命令末尾换成同一个文件名。一次运行一个 `main`。

**完成标准**　换一个输入，不用看答案就说出三行结果。能指出程序里的输入、处理和输出各在哪里。今天做到这里就可以停。

想自己写函数，接着读 [01 值与函数](01-values-functions.md)。如果已经知道 `return` 的用法，去做 [01A 两个必填条件](01a-conditions.md)。

2026-12-14 核对 [Dart 程序入口](https://dart.dev/language/functions)、[变量](https://dart.dev/language/variables)和 [String.trim](https://api.dart.dev/dart-core/String/trim.html)。本课使用 Dart 3，实际运行范围见[练习记录](../evidence/beginner-december-validation.md)。

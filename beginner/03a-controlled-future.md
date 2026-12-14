# 03A　谁在等回包，谁还能继续？

[基础路线](README.md#start-here) · [先修，Future 与 await](03-future-await.md) · [回到空位刷新](../besideyou-app/16-slot-receipt.md)

你点开扩容报价，后台开始查空位。等查询回来之前，购买已经成功。怎样每次都让“先发的查询最后才回来”，不用靠网速碰运气？

## 先认出两个不同的等待

`Completer<int>` 允许我们自己决定何时交出一个整数。在本课中，它扮演一个尚未回消息的服务。`old.future` 交给等待数据的那一方，控制顺序的人保留 `old`，稍后用 `old.complete(1)` 交出 1。**这次交出结果后就用完了。** 下一次请求要有自己的结果。

先看完整的教学程序。把 `read` 和 `main` 当成两列，遇到 `await` 就看看另一列还有没有事能做。

```dart
import 'dart:async';

Future<void> read(Future<int> reply) async {
  print('开始查询');
  final count = await reply;
  print('查询得到 $count');
}

Future<void> main() async {
  final old = Completer<int>();
  final waiting = read(old.future);
  print('购买成功，显示 2');
  old.complete(1);
  await waiting;
  print('查询处理完毕');
}
```

`import` 让这个文件能使用 Dart 自带的 `Completer`。先不用研究库结构。请写出四行输出，再回答“购买成功”有没有等查询完成。

<details>
<summary>展开两列执行顺序</summary>

| 时刻 | main | read |
| --- | --- | --- |
| 1 | 创建 old，调用 `read(old.future)` | 进入函数，打印“开始查询” |
| 2 | 得到 `waiting`，可以执行下一句 | 停在 `await reply`，还没有整数 |
| 3 | 打印“购买成功，显示 2”，再调用 `old.complete(1)` | 等着恢复执行 |
| 4 | 在 `await waiting` 等整个 read 做完 | 拿到 1，打印“查询得到 1”，函数结束 |
| 5 | 打印“查询处理完毕” | 已结束 |

`reply` 成功时给出整数，类型是 `Future<int>`。`waiting` 代表处理过程，类型是 `Future<void>`。一个在等数据，另一个在等处理完。输出中的“显示 2”只是一条打印语句，程序没有绘制界面。

</details>

**如果把 `await waiting` 移到 `old.complete(1)` 之前呢？**

<details>
<summary>先找是哪一行还没机会执行</summary>

`main` 等 `read` 结束，`read` 等整数，但唯一负责交出整数的语句排在等待之后。在这个例子里，后续两条输出都不会出现。没有其他事件时，命令行进程甚至可能直接结束。要先允许结果产生，再等它被处理。

</details>

## 再加一个版本号

先看这个独立小程序。两个数字从 0 开始，为什么 `a` 和 `b` 不一样？

```dart
void main() {
  var first = 0;
  var second = 0;
  final a = ++first;
  final b = second++;
  print('a=$a first=$first');
  print('b=$b second=$second');
}
```

<details>
<summary>前面加一和后面加一</summary>

第一行 `a=1 first=1`，先增加，再把增加后的值交给 a。第二行 `b=0 second=1`，先把旧值交给 b，再增加。作为单独的语句，两者都会让原数字增加一。拿它的结果去赋值时才会看出这里的差别。

</details>

回到 [check.dart](../labs/app-december/check.dart) 搜索 `Future<void> slots`，只读这一段。`read` 是写在 `slots` 里面的小函数，能访问外面的 `generation` 和 `visible`。每次调用 `read` 都有自己那份 `started`。

1. `final started = ++generation;` 这次把 1 留给自己。
2. `await reply` 期间，购买成功的代码把共享的 `generation` 改成 2。先前留下的 `started` 仍是 1。
3. `mayWrite(started, generation)` 把 1 和 2 交给你的判断函数。这两个数不相等，正确的判断会返回假，挡住旧回包。
4. 随后新发起的查询是 3 对 3。即使新数量更小，也有资格更新。前一条检查失败时，程序会提前报出反例，还看不到这一步。

## 做一个小改动

只把第一个程序的 `old.complete(1)` 改成 `old.complete(7)`。四行里哪一行会变？为什么购买提示不会自动跟着变？

<details>
<summary>参考结果</summary>

第三行变为“查询得到 7”。购买提示的数字直接写在字符串里，没有读取 `count`。先找数据究竟被谁读过，才能判断改一个值会影响什么。

</details>

**完成标准**　能分别指认发起调用、交出结果、等待处理结束的三行。然后去做[第 16 课](../besideyou-app/16-slot-receipt.md)。这次固定走成功路径。若等待的操作失败，请接着看[异步错误处理](08-async-ui.md)。

2026-12-14 核对 Dart 3 的 [Completer](https://api.dart.dev/dart-async/Completer-class.html)、[complete](https://api.dart.dev/dart-async/Completer/complete.html) 和[算术运算符](https://dart.dev/language/operators)。[运行方法](00-first-run.md)

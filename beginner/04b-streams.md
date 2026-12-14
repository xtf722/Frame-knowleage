# 04B　一次拿一个结果，多次拿一串结果

[基础路线](README.md#start-here) · [先修，for 循环](04a-collections-loops.md) · [回到视频上传](../besideyou-app/17-video-stream.md)

想象手里有 9 张照片，每次最多交 4 张。你知道要分三次。我们先写出这三次各交多少，再让一边给、一边收。最后把单位换成字节，就能接上视频课。

## 先看清一轮怎么算

这个完整程序只算数字。把手指停在 `left` 那行，先问“已经交了几张”。

```dart
void main() {
  final total = 9;
  final limit = 4;
  for (var offset = 0; offset < total; offset += limit) {
    final left = total - offset;
    final size = left < limit ? left : limit;
    print('从 $offset 开始，还剩 $left，本次给 $size');
  }
}
```

- `offset += limit` 在这里是 `offset = offset + limit` 的简写。每次从下一组的起点开始，依次为 0、4、8。
- `left < limit ? left : limit` 有三个部分。先看问号前的判断。成立时选 `left`，否则选 `limit`。它的值存在 `size` 里。
- 这里的问号用于选择结果。`String?` 里的问号跟在类型后面，表示可以没有值。看左右两边，就知道它是哪一种。

**猜最后一轮。** 起点 8，还剩多少？给完以后，循环变量又加 4 变成 12，是否多交了 3 张？

<details>
<summary>展开检查最后一次</summary>

三行的 `left` 分别为 9、5、1，`size` 分别为 4、4、1。最后一次实际交出去的是 1。12 只是接下来要检查的起点，`12 < 9` 为假，没有进入下一轮。总量是 `4 + 4 + 1 = 9`。

本例要求 `limit > 0`。如果改成 0，起点始终不前进。用纸算一轮即可，不要运行这个无穷循环。

</details>

## 再分清谁给、谁收

先看一个只交两次数量的完整程序。请先找 `main`，再找 `give`。函数定义写在上面，执行从 `main` 进入。

```dart
Stream<int> give() async* {
  yield 4;
  yield 1;
}

Future<void> main() async {
  var received = 0;
  await for (final size in give()) {
    received += size;
    print('收到 $size，累计 $received');
  }
  print('这一批结束');
}
```

| 写法 | 这一行做了什么 |
| --- | --- |
| `Stream<int>` | 这条流会陆续交出整数。一般的流也可能直接结束或发出错误 |
| `async*` | 定义一个异步生成器，调用它得到流。开始监听后，函数体才开始产生事件 |
| `yield 4` | 交出一个 4，后面还可以继续产生值 |
| `await for` | 等待下一个值，每收到一个就进入一次循环体。正常结束后接着执行循环外的代码 |
| `received += size` | 把这一次收到的数量加到累计值上 |

一个 `Future<int>` 成功完成时只给一个整数，也可能以错误结束。这里要让调用者先后拿到多次结果，所以用了 `Stream<int>`。这段示例固定正常结束。

<details>
<summary>为什么第二次累计得到 5？</summary>

先收到 4，累计从 0 到 4，再收到 1，累计从 4 到 5。最后打印“这一批结束”。把 `var received = 0;` 放进循环体开头再试，第二次累计就只剩 1。每一轮都新建了一个计数。

</details>

## 自己连起来

给 `give` 加两个整数参数 `total` 和 `limit`，把第一段程序的循环放进去。每轮把 `size` 交给外面的接收者。`main` 里用 `give(9, 4)`。先试着从空白文件写，卡住再展开。

<details>
<summary>参考解，完整 Dart 程序</summary>

```dart
Stream<int> give(int total, int limit) async* {
  for (var offset = 0; offset < total; offset += limit) {
    final left = total - offset;
    final size = left < limit ? left : limit;
    yield size;
  }
}

Future<void> main() async {
  var received = 0;
  await for (final size in give(9, 4)) {
    received += size;
    print(received);
  }
}
```

打印的是累计值 4、8、9。若你写出 4、4、1，说明你读到了每次的 `size`。这两个答案分别回答了“这次多少”和“到现在一共多少”。

</details>

## 最后换成字节

把“9 张，每次最多 4 张”换成“9 字节，每次最多 4 字节”，算式保持不变。`1 KiB = 1024` 字节，所以 `256 KiB + 7` 字节用 `256 KiB` 一块来交，就是两次，块长分别为 262144 和 7。

打开 [check.dart](../labs/app-december/check.dart)，搜 `Future<void> video`。两次 `send(9, 4, ...)` 各自调用一次 `open(total, limit)`。本例的 `async*` 每次调用都会生成一条新的单订阅流，所以第二次也可以从头拿到 4、4、1。同一条这样的流只能监听一次。

**完成标准**　能分开解释起点、剩余量、块长、累计量，再去[第 17 课](../besideyou-app/17-video-stream.md)找 `yield` 前的校验。本课没有读文件或发网络请求。

2026-12-14 核对 Dart 3 的[条件表达式](https://dart.dev/language/operators)、[生成器](https://dart.dev/language/functions)和 [Stream](https://dart.dev/libraries/async/using-streams)。[运行方法](00-first-run.md)

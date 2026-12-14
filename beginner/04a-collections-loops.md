# 04A　自己走一遍 for 循环

[基础路线](README.md#start-here) · [先修，类型和空值](04-types-nullability.md) · [回到照片补传](../besideyou-app/15-photo-retry.md)

有四张照片 A、B、C、D。C 和 A 已经上传成功。你一眼看出还有 B 和 D，怎么把“挨个看一下”写成代码？

## 先分清三种括号

| 想保存什么 | Dart 写法 | 可以怎样问 |
| --- | --- | --- |
| 原来的照片顺序 | `final photos = ['A', 'B', 'C', 'D'];` | `photos[1]` 是 B。第一张的位置是 0 |
| 哪个位置已收到什么回执 | `final saved = <int, String>{2: 'C', 0: 'A'};` | `saved[1]` 得到 null，`saved.containsKey(1)` 得到 false |
| 哪几个位置还要处理 | `final pending = <int>[];` | `pending.add(1)` 在列表末尾放入 1 |

`List` 按下标取元素，`Map` 按键找值。`saved.length` 是 2，说明有两条记录。它没有告诉你哪两张成功了。列表越界会报错，和在 Map 里查找不存在的键不同。

## 把循环头拆成三句

下面的程序可独立运行。第一次先拿纸写下每轮的 `slot`，再运行一次对照。

```dart
void main() {
  final photos = ['A', 'B', 'C', 'D'];
  final total = photos.length;
  final saved = <int, String>{2: 'C', 0: 'A'};
  final pending = <int>[];

  for (var slot = 0; slot < total; slot++) {
    final done = saved.containsKey(slot);
    if (!done) pending.add(slot);
    print('位置 $slot，已确认 $done，待传 $pending');
  }
}
```

1. `var slot = 0` 只做一次。先把手指放在第一张照片上。
2. `slot < total` 在每轮开始前判断。只有成立时，才会进大括号里查回执。
3. `slot++` 在这轮结束后做一次。这里和单独写 `slot = slot + 1;` 效果相同。然后回到第 2 步。

**先猜。** 最后一次打印时，`slot` 是 3 还是 4？如果照片是空列表会打印几次？

<details>
<summary>展开逐轮对照表</summary>

| slot | slot 小于 4 吗 | done | !done | 本轮结束时 pending |
| ---: | --- | --- | --- | --- |
| 0 | 是 | true | false | `[]` |
| 1 | 是 | false | true | `[1]` |
| 2 | 是 | true | false | `[1]` |
| 3 | 是 | false | true | `[1, 3]` |
| 4 | 否 | 没有查 | 没有算 | 没进循环，不打印 |

所以最后一次打印的是 3。空列表长度为 0，第一轮的 `0 < 0` 就为假，打印零次。若把条件改成 `<=`，程序会凭空加一个位置 4。再去取 `photos[4]` 才会出现越界错误。

</details>

**两个感叹号怎么分？** `!done` 在布尔值前面，把真假取反。`saved[slot]!` 在可能为空的结果后面，表示你断言它不为空。缺回执的格子恰好可能是 null，这时加后缀 `!` 会在运行时出错。这里用 `containsKey` 就能直接回答“有记录吗”。

## 为什么有两个编号

待传列表 `[1, 3]` 本身也从下标 0 开始。下面的程序可独立运行。先看带方括号的地方，每次只替换一个值。

```dart
void main() {
  final photos = ['A', 'B', 'C', 'D'];
  final pending = [1, 3];
  for (final (index, slot) in pending.indexed) {
    print('本批第 $index 项 → 原位置 $slot → 照片 ' + photos[slot]);
  }
}
```

`pending.indexed` 把“当前下标”和“当前位置存的值”配成一对。`for ... in` 每轮取一对，`(index, slot)` 把这一对拆成两个有名字的值。这里用 `+` 把两段文字拼在一起。第一轮拿到 `(0, 1)`，所以 `photos[slot]` 就是 `photos[1]`，得到 B。

**轮到你。** 第二轮是什么？如果误写成 `photos[index]`，两轮会处理谁？

<details>
<summary>先说两个字母再展开</summary>

第二轮是 `(1, 3)`，取到 D。误用本批下标会取 `photos[0]` 和 `photos[1]`，得到 A、B。A 已经成功，D 却漏掉了。若只测“全失败、全部重传”，两组下标刚好相等，很难发现这个错误。

</details>

## 改一个输入，再自己写一次

把第一个程序的照片改成五张，再加一个位置 1 的回执。先猜变化，再动手。最后遮住原循环，只看三句话重新写一遍。

<details>
<summary>核对修改和预期</summary>

在原列表末尾加上 `'E'`，在循环前加 `saved[1] = 'B';`。最终待传位置应为 `[3, 4]`。如果看不到 4，先查上限是不是写死成了 4。如果每轮只剩一个数字，看看 `pending` 是不是放到了循环里，导致每一轮都重建了空列表。

</details>

**完成标准**　能说出初始值、继续条件、每轮如何前进，能解释为什么第一个待传项可以来自原位置 1。回到 [第 15 课](../besideyou-app/15-photo-retry.md)再改 `pendingSlots`。

2026-12-14 核对 Dart 3 的[循环](https://dart.dev/language/loops)、[containsKey](https://api.dart.dev/dart-core/Map/containsKey.html)和 [indexed](https://api.dart.dev/dart-collection/IterableExtensions/indexed.html)。[运行方法](00-first-run.md)

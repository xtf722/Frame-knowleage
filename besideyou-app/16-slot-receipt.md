# 16　刚买到第二个空位，旧查询回来后还剩几个？

[四课入口](README.md#december) · [上一课](15-photo-retry.md) · [练习](../labs/app-december/README.md) · [源码定位](../evidence/app-december-source-map.md#slots) · [下一课](17-video-stream.md)

在 Manage companions 里，你已经有一个灰色空位。你点白色加号，看到扩容报价。这时页面发起一次后台刷新，你再确认 Unlock。购买成功，出现两个灰位。刚才的刷新这时才回来，数据里写着一个。**如果你来做这个页面，最后显示几个？**

先猜，再想一个更难的问题。过了一会儿你确实用掉一个空位，重新刷新得到一个。这一次还要保留两个吗？

本课只看 2026-12-14 读到的 V2 流程，假设页面已接入操作回调、共享队列已有数据，当前会话有效。不需要发起任何真实购买。

## 先弄清楚两个按钮在问什么

| UI | 先看哪个值 | 点了要做什么 |
| --- | --- | --- |
| 灰色空位 | `canUseSlot` 为真时，按 `usableSlots` 画出可用格子 | 使用已有位置，资格允许后进入问卷 |
| 白色加号 | `canExpandSlot` | 查看扩容报价，确认解锁成功后留在管理页，可以继续预购 |

举个反例。容量 3，已经占用 1，接口说只有 1 个可用。自己算 `3 - 1` 会多画一个。还有一种情况，容量已到上限，仍有位置可用。这时灰色可以保留，白色可以消失。`hasSlotActions` 表示相关字段齐全，两个开关的值还要分别读。

## 手推一次旧回包

**回执**是这次操作成功后返回的确认结果。**快照**是页面当前使用的那份数据。下面用小整数记录版本，数值仅用于教学。每次真正新发起查询或应用成交回执，版本号往前走一步。

| 时刻 | 事件 | 这次查询记住的版本 | 当前版本 | 页面灰位 |
| --- | --- | ---: | ---: | ---: |
| 0 | 已有一个可用空位 | — | 0 | 1 |
| 1 | 发起查询 A，等它回来 | 1 | 1 | 1 |
| 2 | 确认 Unlock 后，扩容回执给出两个可用空位 | — | 2 | 2 |
| 3 | A 返回 1 | 1 | 2 | **先自己填** |
| 4 | 之后发起新查询 B，返回 1 | 3 | 3 | **再填一次** |

<details>
<summary>为什么两个请求返回同一个数，页面反应却不同？</summary>

时刻 3 仍为 2，时刻 4 改为 1。A 出发后发生了成交，A 持有的版本过期了。B 是成交后新发起的，回来时版本仍匹配。拿两个数字的最大值会把真实消耗也挡住。

这里能判断的是客户端经历过的先后顺序。如果新的查询本身就读到了服务端旧数据，还需要服务端的版本或一致性约定，本地计数器不能证明数据绝对新鲜。

</details>

## 把 await 翻译成一句话

下面是教学方法片段。外层对象有两个整数 `generation`、`visible`，调用者传入一个稍后才返回数量的 `reply`。片段只画成功路径，没有实际 Flutter 界面。

先在 [my_answers.dart](../labs/app-december/my_answers.dart) 给 `canApply` 写一个条件，同时满足表中两次返回。

<details>
<summary>展开对照代码</summary>

```dart
Future<void> read(Future<int> reply) async {
  final started = ++generation;
  final count = await reply;
  if (started == generation) visible = count;
}
```

</details>

1. `++generation` 先给当前版本加一。`started` 留住这一刻的值，后面不会跟着变。
2. `await` 让这个方法在这里等。界面仍能处理别的事件，比如成交回执先把 `generation` 加一，再把 `visible` 设成 2。
3. 等到 A 带着 1 回来，`count` 确实拿到了 1。`started == generation` 此时是 `1 == 2`，写入条件不成立。请求能结束，界面仍保留新值。

如果 `await` 很陌生，先读[一次等待的顺序](../beginner/03-future-await.md)。想弄清楚 `++generation` 先加一还是先取值、`old.complete(1)` 怎样让暂停的代码继续，跟着 [03A 的两列执行顺序](../beginner/03a-controlled-future.md)走一遍。

## 自己改一个条件

在 [my_answers.dart](../labs/app-december/my_answers.dart) 找 `canApply`。先算 `1 <= 2` 的值，再看为什么它放过了旧查询。修完后，检查第三条以 16 开头的记录，确认新查询能让灰位从 2 降到 1。

```sh
dart labs/app-december/check.dart 16 --mine
```

<details>
<summary>再猜一个常见改法。只检查 mounted 行不行？</summary>

这个例子里页面一直挂载着，A 和 B 回来时 `mounted` 都为真。要比较发起时保存的版本和现在的版本。若删掉成交时的版本递增，即使写了相等判断，也拦不住 A。回看时刻 2。

</details>

## 回项目找三处证据

1. **页面发起。** `_handleAddSpace` 区分使用和扩容。`_unlockSlot` 等待购买，仓库检查成交价、交易号和槽位字段。找到 `showQuoteAgain` 的调用处，`false` 在这里表示不用再展示报价，不能据此断定购买失败。
2. **谁改了数据。** `MySpacePageLogic.applySlotUnlockReceipt` 转给共享控制器。`UserPetCenterLoadController.applySlotUnlockReceipt` 保留原名单和摘要，替换槽位、推进版本并通知监听者。没有旧快照就无法这样更新，要重新读队列。页面经 `AnimatedBuilder` 重新计算灰位数和白色按钮。
3. **谁挡住旧值。** 在同一控制器找 `generation == _generation`。同会话下，旧读取可以把结果返回给调用者，但不能覆盖共享快照，旧失败也不能写成当前错误。切换会话另有检查。

**读测试练习**　找到 [V2 连续预购用例](../evidence/app-december-source-map.md#slots)。用例从零个灰位开始，第一次成交后有一个。第二次成交后，旧查询完成前和完成后各检查一次两个灰位。要是只保留最后一次检查，会漏掉什么？

<details>
<summary>检查时机也能表达需求</summary>

只看最后一帧，无法证明成交后立即出现了第二格。只看回执到达那一帧，又无法发现旧查询让它消失。两次检查分别保护“立即出现”和“不会回退”。

</details>

**过关标准**　闭卷画出 A、回执、B 的顺序，再把空位换成购物车商品数。说清为什么不能一直取最大值，指出该在哪两处检查界面。

[Completer](https://api.dart.dev/dart-async/Completer-class.html) · [第 10 课，另一种旧详情合并策略](10-async-identity-and-cache.md) · [下一课，视频上传](17-video-stream.md)

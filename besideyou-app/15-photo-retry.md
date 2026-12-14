# 15　三张照片里只失败了一张，第二次传哪张？

[四课入口](README.md#december) · [上一课](14-gift-validation.md) · [练习](../labs/app-december/README.md) · [源码定位](../evidence/app-december-source-map.md#photos) · [下一课](16-slot-receipt.md)

**先猜结果。** 新增宠物，选正脸 A、必填全身照 B 和可选照片 C。你在 Memory 页点 `Continue`。C 先上传成功，A 接着成功，B 上传失败。你关掉提示，没改照片，再点一次 `Continue`，这次成功。两次合起来调用几次上传？发起几次创建？交给创建接口的第一张图是谁？

先只练一件事，分清照片原来的位置和上传完成的顺序。读不懂 `<int, String>` 时先看[类型与空值](../beginner/04-types-nullability.md)。

## 用格子代替整页代码

这三张是教学输入。每格写的是服务端确认过的图片引用，空格代表客户端还没有确认。顺序从 0 算。

| 时刻 | 0 正脸 | 1 必填全身 | 2 可选 | 累计调用上传 | 累计调用创建 |
| --- | --- | --- | --- | ---: | ---: |
| 第一次已经发起三次上传 | — | — | — | 3 | 0 |
| C、A 分别成功，B 失败 | A | — | C | 3 | 0 |
| 第二次只补传 B 并成功 | A | B | C | 4 | 0 |
| 按位置组装完成并发起创建 | A | B | C | 4 | 1 |

四次指 `uploadSourceImage` 的调用次数。一次调用内部可能有多次网络往返。创建时 A 进入 `sourceImage`，B、C 依次进入 `auxiliaryImages`。若你猜第一张是 C，试着分别把“谁先回来”和“它放在哪一格”写成两列。

## 从成功张数走到成功位置

`List` 适合按顺序取照片，`Map` 适合拿位置去查结果。下面的独立 Dart 程序用字母代表上传回执，真实项目里会保存对象。

如果不清楚 `for` 括号里的三部分哪句先执行，先看 [04A 逐轮对照表](../beginner/04a-collections-loops.md)。

先试着画三格，给位置 0 和 2 打勾。现在去 [my_answers.dart](../labs/app-december/my_answers.dart) 想一想，循环应该从哪一格开始？

<details>
<summary>展开对照代码</summary>

```dart
void main() {
  const total = 3;
  final confirmed = <int, String>{2: 'C', 0: 'A'};
  final pending = <int>[];
  for (var slot = 0; slot < total; slot++) {
    if (!confirmed.containsKey(slot)) pending.add(slot);
  }
  print(confirmed.length);
  print(pending);
}
```

</details>

- `2: 'C'` 的意思是位置 2 已有 C 的回执。`confirmed.length` 是 2，只说明有两项。
- `slot` 依次为 0、1、2。这里 `total` 为 3。每一轮先判断 `slot < total`，执行完再用 `slot++` 加一。
- `containsKey(1)` 为 `false`，前面的 `!` 取反，于是把 1 放进待传列表。最终输出 `2` 和 `[1]`。

**轮到你。** [my_answers.dart](../labs/app-december/my_answers.dart) 的 `pendingSlots` 从已成功的张数开始找。先预测这个写法会把哪张传两次。把它改成逐个查位置，确保能处理总数变化。

```sh
dart labs/app-december/check.dart 15 --mine
```

<details>
<summary>为什么输出 [2] 就知道错在循环起点？</summary>

它从 `confirmed.length` 即 2 开始，只看到最后一格。即使在循环里再补一个“是否成功”的判断，仍然找不到位置 1。要从 0 开始，检查所有位置。先补传 B，三张都确认后再换掉第一张，应该能得到 `[0]`。

</details>

## 回到 App，哪个对象能记到下一次点击？

**2026-12-14 读码快照。** 这里选 `addPetMonthly` 的新增宠物流程，假设验证通过，账号、草稿和页面一直有效，失败为普通上传错误。

1. **点按钮。** `PetCreateMemoryPage` 的回调经 `submitPetAndContinue` 交给提交器。普通上传失败时留在表单，确认提示只是关闭提示，再点 `Continue` 才重试。首宠在这个步骤有另一条路径。
2. **选出要传的图。** `_prepareCreateRequest` 先校验草稿，按原位置建立 `pending`，仅解析和上传缺少回执的图。图像校验失败需要处理输入，不能套用网络错误的推演。
3. **每张成功就记。** 上传任务可以交错完成。每一张成功后先检查 `shouldApply()`，再把原位置和结果交给 `PetCreateFlowController.rememberUploadedPhoto`。记录放在当前流程的内存里，下一次点按钮还找得到。
4. **全部齐了再创建。** 按原位置收回结果，数量完整才组装。创建成功后清空上传记录。在本例的正常交接里打开新宠 Pet Space，新增 Basic 的去向另有规则。

请在提交器里找 `pending[index]`。只有 B 待传时，`pending` 是 `[1]`。这批结果的 `index` 是 0，`pending[0]` 才是照片原位置 1。直接写进位置 0 会覆盖正脸。这就是本课的源码阅读停止点。

**追问。** 把所有成功记录都放在 `await Future.wait(...)` 后面统一保存，会怎样？

<details>
<summary>看一张失败时，调用方还能拿到什么</summary>

默认的 `Future.wait` 等待这一批结束，有任务失败时，等待它的代码收到错误，拿不到整批成功列表。写在正常返回之后的保存逻辑也走不到。各上传任务自己记下有效回执，才能在部分失败后继续。`Future.wait` 本身不会替你记住上一轮成功过哪些照片。

</details>

## 换一个输入，看看规则还成立吗

| 用户接下来做什么 | 怎么判断 |
| --- | --- |
| 上传全成，创建明确失败，只改了 Memory | 同一草稿复用全部照片，只重新创建。创建结果未知时应先核对对应场景的恢复规则 |
| 用同一路径重新选了一张正脸 | 选图对象变了，正脸记录失效。不同位置即便用同一个对象也各自保留位置 |
| 两张可选图中移除第一张 | 仍选中的原对象往前移，已确认的结果跟着移动 |
| 同一草稿刷新凭证，或改为全新草稿 | 前者可保留，后者清空。切换账号同样不能沿用旧结果。内存记录也不保证跨重启 |

项目测试还给了另一道题，四张图中最后一张失败，第二轮补好。去[源码索引](../evidence/app-december-source-map.md#photos)找 `only retries the failed photo`，核对为什么它断言五次上传、一次创建。上表的三图题是另一个输入。

**过关标准**　合上文档，只给你 `{0: A, 2: C}` 和照片总数 4，你能写出 `[1, 3]`，并说明为什么把成功记录放进按钮函数的局部变量会丢掉上一次的结果。

[Dart 集合](https://dart.dev/language/collections) · [Future.wait](https://api.dart.dev/dart-async/Future/wait.html) · [下一课，为什么旧回包不能盖掉新空位](16-slot-receipt.md)

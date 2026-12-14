# 17　视频已经分块发送，为什么还占着整段内存？

[四课入口](README.md#december) · [上一课](16-slot-receipt.md) · [练习](../labs/app-december/README.md) · [源码与测量记录](../evidence/app-december-source-map.md#video) · [求职复述](../interview/app-practice.md)

选中一段 90 MiB 的本地视频发 Moments。假设每次交给上传组件的上限是 256 KiB。你能算出一共交几块吗？再猜一次，要发几个上传请求？先用下面的 9 字节题练手，第一遍可以跳过性能表。

## 从 9 个字节开始

把文件想成有编号的 9 个字节，编号从 0 到 8。每块最多 4 个。`offset` 表示下一块从哪里读。

| offset | 剩余 `9 - offset` | 允许的最大块长 | 实际块长 | 覆盖的编号 |
| ---: | ---: | ---: | ---: | --- |
| 0 | 9 | 4 | 4 | 0–3 |
| 4 | 5 | 4 | 4 | 4–7 |
| 8 | 1 | 4 | 1 | 8 |

下面是独立 Dart 程序。只生成块长，不访问文件或网络。

先试着用自己的话说出每次选块长的规则。再去 [my_answers.dart](../labs/app-december/my_answers.dart) 找到 `yield limit`，想想这句在第三轮会给出多少。

<details>
<summary>展开对照代码</summary>

```dart
Stream<int> sizes(int total, int limit) async* {
  for (var offset = 0; offset < total; offset += limit) {
    final left = total - offset;
    yield left < limit ? left : limit;
  }
}

Future<void> main() async {
  await for (final n in sizes(9, 4)) {
    print(n);
  }
}
```

</details>

- `Future<int>` 最终给一个整数。这里的 `Stream<int>` 可以陆续给出多个整数。
- `async*` 声明一个异步生成器。每次 `yield` 交出一个值，`await for` 每接到一个值就执行一次循环体。
- `left < limit ? left : limit` 读成“剩下的够不够一块？不足就给剩余量，够就给上限”。程序依次输出 4、4、1。练习约定 `limit > 0`。

在 [my_answers.dart](../labs/app-december/my_answers.dart) 找 `chunkLengths`。为什么只用 8 字节测不出当前错误？先预测 2、8、9 字节分别得到什么，改完再跑。

```sh
dart labs/app-december/check.dart 17 --mine
```

<details>
<summary>展开看边界和大文件答案</summary>

上限为 4 时，正确答案依次是 `[2]`、`[4, 4]`、`[4, 4, 1]`。8 恰好整除，写死每块 4 也能通过。

`1 MiB = 1024 KiB`。所以 `90 × 1024 ÷ 256 = 360` 块。这里一次完整上传尝试把这些块依次放进同一个 HTTP PUT 请求体里。申请上传凭证和最后保存 Moments 另算。

</details>

## 分块和按需读取分别解决了什么

**2026-12-14 读码快照。** 只跟随从本地文件选入的视频。这里先对比 `372cc4fa9` 和 `5aeef967c`，两者都能分块发送。下方模拟器表格的基线更早。

| 做法 | 怎么提供下一块 | 等待上传时还留着什么 |
| --- | --- | --- |
| 先读完整视频，分块发送 | 每次给整段数组的一小段视图 | 视图仍指向大数组。3 段各 90 MiB 的视频，上传对象合计保留 270 MiB 的完整内容 |
| 文件预检，上传时按需读取 | 打开文件，读一块，核对后交给传输层 | 上传对象保留文件引用、长度和摘要，免去常驻三份完整视频 |

**代价在哪里？** 文件可能在两次读取之间被改过。预检先算整个文件和各块的 SHA-256 摘要，可以把摘要理解为用内容算出的比对值。正式发送时再读并逐块核对。首传顺利也要读两遍，还有校验开销。256 KiB 限定的是单块大小，进程还有图片、网络缓冲区和其他对象。

## 回 App 追一次失败

1. **选取和预检。** 编辑页点击上传后，沿 `_handleUpload`、`_uploadOnce` 找到附件解析器。具体看 `SystemMomentMediaFileResolver._resolveInOrder`。相邻视频最多两个并行预检，遇到图片就分开，结果按选择顺序交付。真正上传仍逐项进行。图片和外部直接传入的视频字节有各自的保存方式。
2. **打开和发送。** 在 `AppVideoUploadFile.preflight` 看保存了哪些字段，在 `openStream` 搜 `yield`，往上找校验，往下找 `finally` 关闭文件。文件同样长也可能换了内容。若第二块变了，第一块可能已经发出。校验失败会拦住第二块，最终保存也不会执行。
3. **重新尝试。** 看 `putStream` 接收的 `snapshot.openStream`。这里传入一个能新开流的函数。比如第一次 PUT 返回 403，时间和会话仍允许时重新申请票据，再次从第一块读。每次请求重新开始，不能从第一个请求的末尾续传。

**预测题。** 文件大小为 `256 KiB + 7` 字节。模拟接收端读完第一次请求后回 403，续票后第二次成功。记录到哪些块长？如果最后创建动态的响应丢了，还能据此直接再新建一次吗？

<details>
<summary>区分“再传这份文件”和“再创建一条内容”</summary>

两次完整请求，块长依次为 `[262144, 7, 262144, 7]`。去[视频直传测试](../evidence/app-december-source-map.md#video)找 `signed PUT renewal`，还能看到两个请求体都等于原始内容。

最后保存有独立的恢复规则。创建结果未知时，已有提交 ID 且输入仍匹配才有条件重放原请求，视频票据只保留在当前编辑器内存里，重启后遇到未知结果先核对列表。不能只凭上传层可以重试，就推导可以再创建一条。

</details>

## 读性能表，练习判断一句话能说到哪里

项目在 2026-12-13 用 Android 模拟器、Profile 独立测试包和本机 HTTPS 接收端做过一次对照。混合批次是 17 张合成图片和 3 段各补至 90 MiB 的视频。每版各跑 5 轮，各指标独立取中位数。基线是 `0ff31107d`，对照是 `5aeef967c`，这轮还没有后来的双并发预检。

| 观察项 | 基线 | 流式版 |
| --- | ---: | ---: |
| 进程峰值相对解析前的增量 | 353.8 MiB | 57.3 MiB |
| 进程峰值 | 520.2 MiB | 223.0 MiB |
| 从解析到保存返回 | 54.34 秒 | 68.45 秒 |

有人把这张表总结成“App 内存降了 84%，上传也更快”。你会改掉哪几个词？

<details>
<summary>先找分母，再找时间和环境</summary>

在这组模拟器混合批次里，`(353.8 - 57.3) / 353.8 ≈ 83.8%`，分母是原来的**峰值增量**，即进程历史峰值 `VmHWM` 减去解析前 `VmRSS`。进程峰值本身要看第二行。总耗时中位数增加约 14 秒。

该记录不覆盖真机、线上存储、相册界面或草稿落盘，也不提供重试单独占用的内存。另一轮并发预检的本机传输条件不同，不能跨轮相减。这里练习解读历史记录，本课小程序只验证块长和重开顺序。

</details>

**过关标准**　合上文档，用 9 个字节解释一次 PUT 和三块数据的关系，再说出节省常驻内存所付出的成本。需要继续深入时再读[Dart Stream](https://dart.dev/libraries/async/using-streams)。

[把自己做过的那部分讲清楚](../interview/app-practice.md) · [回到学习路线](README.md#december)

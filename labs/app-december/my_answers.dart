// 练习用的四处小错误。只改这四个函数，检查程序会给出反例。
// 每次修一题，在知识库根目录运行 dart labs/app-december/check.dart 14 --mine
// 换成对应的课号即可。函数名、参数和返回类型保留。

// 14 判空。名称和描述都可能只含空白。
Set<String> missingFields(String name, String description) {
  final missing = <String>{};
  if (name.isEmpty) missing.add('名称');
  if (description.isEmpty) missing.add('描述');
  return missing;
}

// 15 补传。成功记录的键是原图位置，第一张的位置是 0。
List<int> pendingSlots(int total, Map<int, String> confirmed) {
  final pending = <int>[];
  for (var slot = confirmed.length; slot < total; slot++) {
    pending.add(slot);
  }
  return pending;
}

// 16 写入。两个参数分别是请求发出时和回包时的版本号。
bool canApply(int started, int current) {
  return started <= current;
}

// 17 分块。练习约定 total >= 0，limit > 0。每次产出一个块的字节数。
Stream<int> chunkLengths(int total, int limit) async* {
  for (var offset = 0; offset < total; offset += limit) {
    yield limit;
  }
}

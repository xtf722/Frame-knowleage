import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'my_answers.dart' as mine;

// 默认演示参考实现。加 --mine 后，用相同的输入检查自己的函数。
Future<void> main(List<String> args) async {
  const lessons = ['14', '15', '16', '17'];
  final practice = args.contains('--mine');
  final requested = args.where((arg) => arg != '--mine').toList();
  if (requested.length > 1 ||
      (requested.isNotEmpty && !lessons.contains(requested.single))) {
    stderr.writeln(
      '用法  dart labs/app-december/check.dart [14|15|16|17] [--mine]',
    );
    exitCode = 64;
    return;
  }
  print(practice ? '检查 my_answers.dart' : '参考演示（加 --mine 检查自己的答案）');
  for (final id in requested.isEmpty ? lessons : requested) {
    try {
      switch (id) {
        case '14':
          gift(practice ? mine.missingFields : missingFields);
        case '15':
          photos(practice ? mine.pendingSlots : pendingSlots);
        case '16':
          await slots(practice ? mine.canApply : canApply);
        case '17':
          await video(practice ? mine.chunkLengths : chunkLengths);
      }
      print('第 $id 课通过');
    } on StateError catch (error) {
      exitCode = 1;
      print('第 $id 课请再试一次。 ${error.message}');
    }
  }
}

void expectValue(String step, Object actual, Object expected, String hint) {
  if (actual == expected) return;
  throw StateError('$step\n  期望 $expected，实际 $actual。$hint');
}

void gift(Set<String> Function(String, String) missing) {
  var uploads = 0;

  void tap(String name, String note, List<String> expected) {
    final issues = missing(name, note);
    if (issues.isEmpty) uploads++;
    final sorted = issues.toList()..sort();
    expectValue(
      '输入 ${jsonEncode([name, note])}',
      sorted.toString(),
      (expected..sort()).toString(),
      '分别检查两个字段，想想一个空格的长度是多少。',
    );
    print('14  缺项 $sorted，累计模拟上传 $uploads 次');
  }

  tap('', ' \n ', ['名称', '描述']);
  tap(' 球 ', ' ', ['描述']);
  tap('\t', '一起玩', ['名称']);
  expectValue('填写不全', uploads, 0, '先判空，再决定是否上传。');
  tap(' 小 球 ', '一起玩', []);
  expectValue('全部填写后再点一次', uploads, 1, '有效文字之间可以有空格。');
}

void photos(List<int> Function(int, Map<int, String>) pending) {
  final saved = <int, String>{};
  void check(int total, List<int> expected) {
    final result = pending(total, Map.unmodifiable(saved));
    expectValue(
      '共 $total 张，已确认 $saved',
      result.toString(),
      expected.toString(),
      '从位置 0 开始逐个查，不要把成功张数当作下一张的位置。',
    );
    print('15  已确认 $saved，待传 $result');
  }

  check(3, [0, 1, 2]);
  saved[2] = 'C';
  saved[0] = 'A';
  check(3, [1]);
  saved[1] = 'B';
  check(3, []);
  print('15  组装顺序 ${List.generate(3, (i) => saved[i])}');
  saved.remove(0);
  check(3, [0]);
  check(4, [0, 3]);
}

Future<void> slots(bool Function(int, int) mayWrite) async {
  var visible = 1;
  var generation = 0;
  Future<void> read(Future<int> reply) async {
    final started = ++generation;
    final count = await reply;
    if (mayWrite(started, generation)) visible = count;
    print('16  查询版本 $started，当前版本 $generation，返回 $count，显示 $visible');
  }

  final old = Completer<int>();
  final waiting = read(old.future);
  generation++;
  visible = 2;
  print('16  成交回执到达，立即显示 $visible');
  old.complete(1);
  await waiting;
  expectValue('旧查询返回后', visible, 2, '回执改变了版本，检查等号两边的值。');
  await read(Future.value(1));
  expectValue('随后新发起的查询返回后', visible, 1, '合法的新结果也可能更小。');
}

Future<void> video(Stream<int> Function(int, int) open) async {
  Future<void> send(int total, int limit, List<int> expected) async {
    final chunks = <int>[];
    await for (final size in open(total, limit)) {
      chunks.add(size);
    }
    expectValue(
      '总共 $total 字节，单块上限 $limit',
      chunks.toString(),
      expected.toString(),
      '最后一次还剩多少？试着写出 total - offset。',
    );
    print('17  一次模拟 PUT，块长 $chunks');
  }

  await send(9, 4, [4, 4, 1]);
  await send(9, 4, [4, 4, 1]);
  await send(8, 4, [4, 4]);
  await send(2, 4, [2]);
  await send(262151, 262144, [262144, 7]);
  expectValue('空输入', (await open(0, 4).toList()).length, 0, '没有剩余字节就停止。');
}

// 参考解法。先写自己的版本，再对照下面四个函数。
Set<String> missingFields(String name, String description) {
  final missing = <String>{};
  if (name.trim().isEmpty) missing.add('名称');
  if (description.trim().isEmpty) missing.add('描述');
  return missing;
}

List<int> pendingSlots(int total, Map<int, String> confirmed) {
  final pending = <int>[];
  for (var slot = 0; slot < total; slot++) {
    if (!confirmed.containsKey(slot)) pending.add(slot);
  }
  return pending;
}

bool canApply(int started, int current) {
  return started == current;
}

Stream<int> chunkLengths(int total, int limit) async* {
  for (var offset = 0; offset < total; offset += limit) {
    final left = total - offset;
    yield left < limit ? left : limit;
  }
}

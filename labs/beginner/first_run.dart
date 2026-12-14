void main() {
  String name = '  球  ';
  String clean = name.trim();
  bool missing = clean.isEmpty;
  print('原文[$name]');
  print('去空白后[$clean]');
  print('缺少名称吗？$missing');
}

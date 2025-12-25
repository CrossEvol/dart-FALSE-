import 'dart:io';

void main(List<String> arguments) {
  print('请输入一个字符，然后按回车键...');

  // 读取单个字节
  int byte = stdin.readByteSync();

  print('读取到的字节值: $byte');
  print('对应的字符: ${String.fromCharCode(byte)}');
  print('十六进制表示: 0x${byte.toRadixString(16)}');
  print('二进制表示: ${byte.toRadixString(2)}');
}

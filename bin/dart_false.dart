import 'dart:io';

import 'package:dart_false/dart_false.dart';

void main(List<String> arguments) {
  final interpreter = Interpreter();

  print('False REPL - 输入代码执行，输入 "quit" 或 "exit" 退出');
  print('----------------------------------------');

  while (true) {
    stdout.write('> ');

    final line = stdin.readLineSync();

    if (line == null) {
      break;
    }

    final trimmed = line.trim();

    // 检查退出命令
    if (trimmed == 'quit' || trimmed == 'exit' || trimmed == 'q') {
      print('再见！');
      break;
    }

    // 跳过空行
    if (trimmed.isEmpty) {
      continue;
    }

    try {
      interpreter.eval(trimmed);
      print(interpreter.top);
    } catch (e) {
      print('错误: $e');
    }
  }
}

import 'dart:io' show stdin, stdout;

class Stack {
  final List<int> _elements = [];

  void push(int element) {
    _elements.add(element);
  }

  int pop() {
    if (_elements.isEmpty) {
      throw StateError('Cannot pop from an empty stack.');
    }
    return _elements.removeLast();
  }

  bool get isEmpty => _elements.isEmpty;

  int peek(int i) {
    if (_elements.isEmpty) {
      throw StateError('Cannot peek into an empty stack.');
    }
    if (i < 0 || i >= _elements.length) {
      throw RangeError('Index $i is out of stack range.');
    }
    return _elements[_elements.length - i - 1];
  }
}

typedef InstFunc = void Function();

class Interpreter {
  final Stack _stack;
  final List<int> _vars;
  final List<InstFunc> _funcs;
  String _code = '';
  int _ip = 0;

  Interpreter()
    : _stack = Stack(),
      _vars = List<int>.filled(128, 0),
      _funcs = [] {
    addBuiltins();
  }

  String get op => _code[_ip];

  /// Returns the top element of the stack without removing it, or null if stack is empty
  int? get top {
    if (_stack.isEmpty) {
      return null;
    }
    return _stack.peek(0);
  }

  /// Returns the top element of the stack and removes it, or null if stack is empty
  int? pop() {
    if (_stack.isEmpty) {
      return null;
    }
    return _stack.pop();
  }

  int getOpIndex(String ch) {
    return switch (ch) {
      ':' => 0,
      ';' => 1,
      '!' => 2,
      '+' => 3,
      '-' => 4,
      '*' => 5,
      '/' => 6,
      '_' => 7,
      '<' => 8,
      '=' => 9,
      '>' => 10,
      '&' => 11,
      '|' => 12,
      '~' => 13,
      '\$' => 14,
      '%' => 15,
      '\\' => 16,
      '@' => 17,
      'ø' => 18,
      '?' => 19,
      '#' => 20,
      '.' => 21,
      ',' => 22,
      '^' => 23,
      'ß' => 24,
      _ => -1,
    };
  }

  void addBuiltins() {
    ///  0 :     n,varadr  -               1a:
    _funcs.add(() {
      final address = _stack.pop();
      final value = _stack.pop();
      _vars[address] = value;
    });

    ///  1 ;     varadr    varvalue        a;
    _funcs.add(() {
      final address = _stack.pop();
      _stack.push(_vars[address]);
    });

    ///  2 !     function  -               f;!
    _funcs.add(() {
      final index = _stack.pop();
      _funcs[index].call();
    });

    ///  3 +     n1,n2     n1+n2           1 2+
    _funcs.add(() {
      final n2 = _stack.pop();
      final n1 = _stack.pop();
      _stack.push(n1 + n2);
    });

    ///  4 -     n1,n2     n1-n2           1 2-
    _funcs.add(() {
      final n2 = _stack.pop();
      final n1 = _stack.pop();
      _stack.push(n1 - n2);
    });

    /// 5 *     n1,n2     n1*n2           1 2*
    _funcs.add(() {
      final n2 = _stack.pop();
      final n1 = _stack.pop();
      _stack.push(n1 * n2);
    });

    /// 6 /     n1,n2     n1/n2           1 2/
    _funcs.add(() {
      final n2 = _stack.pop();
      final n1 = _stack.pop();
      if (n2 == 0) {
        _stack.push(0);
      } else {
        _stack.push(n1 ~/ n2);
      }
    });

    ///  7 _     n         -n              1_
    _funcs.add(() {
      final n = _stack.pop();
      _stack.push(-n);
    });

    ///  8 <     n1,n2     n1<n2           3 2<
    _funcs.add(() {
      final n2 = _stack.pop();
      final n1 = _stack.pop();
      _stack.push(n1 < n2 ? 1 : 0);
    });

    ///  9 =     n1,n2     n1=n2           1 2=
    _funcs.add(() {
      final n2 = _stack.pop();
      final n1 = _stack.pop();
      _stack.push(n1 == n2 ? 1 : 0);
    });

    /// 10 >     n1,n2     n1>n2           1 2>
    _funcs.add(() {
      final n2 = _stack.pop();
      final n1 = _stack.pop();
      _stack.push(n1 > n2 ? 1 : 0);
    });

    /// 11 &     n1,n2     n1 and n2       1 2&
    _funcs.add(() {
      final n2 = _stack.pop();
      final n1 = _stack.pop();
      _stack.push((n1 != 0 && n2 != 0) ? 1 : 0);
    });

    /// 12 |     n1,n2     n1 or n2        1 2|
    _funcs.add(() {
      final n2 = _stack.pop();
      final n1 = _stack.pop();
      _stack.push((n1 != 0 || n2 != 0) ? 1 : 0);
    });

    /// 13 ~     n         not n           0~
    _funcs.add(() {
      final n = _stack.pop();
      _stack.push(n == 0 ? 1 : 0);
    });

    /// 14 $     n         n,n             1$
    _funcs.add(() {
      final n = _stack.pop();
      _stack.push(n);
      _stack.push(n);
    });

    /// 15 %     n         -               1%
    _funcs.add(() {
      _stack.pop();
    });

    /// 16 \     n1,n2     n2,n1           1 2\
    _funcs.add(() {
      final n2 = _stack.pop();
      final n1 = _stack.pop();
      _stack.push(n2);
      _stack.push(n1);
    });

    /// 17 @     n1,n2,n3   n2,n3,n1         1 2 3@
    _funcs.add(() {
      final n3 = _stack.pop();
      final n2 = _stack.pop();
      final n1 = _stack.pop();
      _stack.push(n2);
      _stack.push(n3);
      _stack.push(n1);
    });

    /// 18 ø     n         nth item        2ø
    _funcs.add(() {
      final n = _stack.pop();
      _stack.push(_stack.peek(n));
    });

    /// 19 ?     bool,fun  -               a;2=[1f;!]?
    _funcs.add(() {
      final then_index = _stack.pop();
      final condition = _stack.pop();
      if (condition != 0) {
        _funcs[then_index].call();
      }
    });

    /// 20 #     bool,fun  -               1[$100<][1+]#
    _funcs.add(() {
      final step_index = _stack.pop();
      final condition_index = _stack.pop();
      while (true) {
        _funcs[condition_index].call();
        if (_stack.pop() == 0) break;
        _funcs[step_index].call();
      }
    });

    /// 21 .     n         -               1.
    _funcs.add(() {
      var num = _stack.pop();
      stdout.write(num);
    });

    /// 22 ,     ch        -               10,
    _funcs.add(() {
      final codeUnit = _stack.pop();
      stdout.writeCharCode(codeUnit);
    });

    /// 23 ^     -         ch              ^
    _funcs.add(() {
      final byte = stdin.readByteSync();
      _stack.push(byte);
    });

    /// 24 ß     -         -               ß
    _funcs.add(() {
      stdout.flush();
    });
  }

  bool isDigit(String s) => RegExp(r'^[0-9]$').hasMatch(s);

  bool isUpper(String s) => RegExp(r'^[A-Z]$').hasMatch(s);

  bool isLower(String s) => RegExp(r'^[a-z]$').hasMatch(s);

  void skipWhitespaces() {
    while (_ip < _code.length) {
      final char = op;
      if (char == ' ' || char == '\t' || char == '\n' || char == '\r') {
        _ip++;
      } else {
        break;
      }
    }
  }

  void skipComment() {
    // Skip everything between { and }
    while (_ip < _code.length && op != '}') {
      _ip++;
    }
    if (_ip < _code.length) {
      _ip++; // skip the closing }
    }
  }

  void eval(String code) {
    _code = code;
    _ip = 0;

    final instructions = parseBlock(isRoot: true);
    for (final inst in instructions) {
      inst();
    }
  }

  List<InstFunc> parseBlock({bool isRoot = false}) {
    var functions = <InstFunc>[];

    while (_ip < _code.length) {
      if (!isRoot && op == ']') {
        _ip++;
        return functions;
      }
      skipWhitespaces();
      if (_ip >= _code.length) return functions;
      if (op == '{') {
        skipComment();
      } else if (op == '[') {
        _ip++;
        final subFuncs = parseBlock(isRoot: false);
        final funcIndex = _funcs.length;
        _funcs.add(() {
          for (var func in subFuncs) {
            func();
          }
        });

        functions.add(() => _stack.push(funcIndex));
        continue;
      } else if (isDigit(op)) {
        var num = 0;
        while (_ip < _code.length && isDigit(op)) {
          num = num * 10 + (_code.codeUnitAt(_ip) - 48);
          _ip++;
        }
        functions.add(() {
          _stack.push(num);
        });
        continue;
      } else if (isLower(op)) {
        final byte = op.codeUnitAt(0);
        functions.add(() {
          _stack.push(byte);
        });
        _ip++;
      } else if (isUpper(op)) {
        final byte = op.toLowerCase().codeUnitAt(0);
        functions.add(() {
          _stack.push(_vars[byte]);
        });
        _ip++;
      } else if (op == '"') {
        _ip++;
        var content = StringBuffer();
        while (_ip < _code.length && op != '"') {
          content.write(op);
          _ip++;
        }
        _ip++;
        functions.add(() {
          stdout.write(content.toString());
        });
        continue;
      } else if (op == '\'') {
        _ip++;
        if (_ip < _code.length) {
          final byte = _code.codeUnitAt(_ip);
          functions.add(() => _stack.push(byte));
        }
        _ip++;
      } else {
        final opIndex = getOpIndex(op);
        if (opIndex != -1) {
          functions.add(() {
            _funcs[opIndex]();
          });
        } else {
          throw Exception("Unknown operator: $op");
        }
        _ip++;
      }
    }
    if (!isRoot) {
      throw FormatException("Unclosed '[' block");
    }
    return functions;
  }
}

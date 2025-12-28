import 'package:dart_false/dart_false.dart';
import 'package:test/test.dart';

void main() {
  group('Stack tests', () {
    test('test_stack', () {
      final s = Stack();
      // Push
      s.push(1);
      s.push(3);
      s.push(7);
      // Pick (peek in Dart)
      expect(s.peek(0), equals(7));
      expect(s.peek(1), equals(3));
      expect(s.peek(2), equals(1));
      // Pop
      expect(s.pop(), equals(7));
      expect(s.pop(), equals(3));
      s.push(2);
      s.push(3);
      s.push(4);
      expect(s.peek(2), equals(2));
    });
  });

  group('False interpreter tests', () {
    int? evalCode(String code) {
      final interpreter = Interpreter();
      interpreter.eval(code);
      // Try to get the result from the stack
      return interpreter.pop();
    }

    test('test_false_lit', () {
      expect(evalCode(""), isNull);
      expect(evalCode("  \n"), isNull);
      expect(evalCode("  { hello 123 + } \n"), isNull);
      expect(evalCode("123"), equals(123));
      expect(evalCode(" 123  "), equals(123));
      expect(evalCode("'A"), equals(65));
    });

    test('test_false_unary', () {
      expect(evalCode("12_"), equals(-12));
      expect(evalCode("12~"), equals(0)); // ~ is logical NOT, 12 != 0 so 0
    });

    test('test_false_binary', () {
      expect(evalCode("1 2+"), equals(3));
      expect(evalCode("1 2 +"), equals(3));
      expect(evalCode("1 2 -"), equals(-1));
      expect(evalCode("2 1 -"), equals(1));
      expect(evalCode("3 4 *"), equals(12));
      expect(evalCode("15 3 /"), equals(5));
      expect(evalCode("15 0 /"), equals(0)); // Division by zero returns 0
      expect(evalCode("1 2 3 4*++"), equals(15));

      expect(evalCode("5 3 >"), equals(1));
      expect(evalCode("1 3 >"), equals(0));
      expect(evalCode("5 3 <"), equals(0));
      expect(evalCode("4 6 <"), equals(1));
      expect(evalCode("5 3 ="), equals(0));
      expect(evalCode("3 3 ="), equals(1));

      expect(evalCode("4 3 |"), equals(1));
      expect(evalCode("5 3 &"), equals(1));
    });

    test('test_false_variables', () {
      expect(evalCode("5a:a;"), equals(5));
      expect(evalCode("5a: 3a;+"), equals(8));
      expect(evalCode("5a: 7b: a;b;+"), equals(12));
      expect(evalCode("5a: 7b: AB+"), equals(12));
    });

    test('test_false_stack', () {
      expect(evalCode("3\$+"), equals(6));
      expect(evalCode("1 2 3 % +"), equals(3));
      expect(evalCode("3 1 5 \\ - +"), equals(7));
    });

    test('test_false_blocks', () {
      expect(evalCode("[2 3+]!"), equals(5));
      expect(evalCode("[1+]a: 5a;!a;!"), equals(7));
      expect(evalCode("5 0[7]?"), equals(5));
      expect(evalCode("5 1[7]?"), equals(7));
    });
  });
}

import 'package:json_bigint/json_bigint.dart';
import 'package:test/test.dart';

void main() {
  final valueByText = <String, Object?>{
    'null': null,
    'true': true,
    '0': 0,
    '-7': -7,
    '9007199254740993': BigInt.parse('9007199254740993'),
    '-123456789012345678901234567890':
        BigInt.parse('-123456789012345678901234567890'),
    '1.0': 1.0,
    '0.1': 0.1,
    '-0.0': -0.0,
    'NaN': double.nan,
    '-Infinity': double.negativeInfinity,
    '""': '',
    r'"\"\\\n\r\t\b\f/"': '"\\\n\r\t\b\f/',
    '"\u0001"': '\u0001',
    '"olá, ação 😀"': 'olá, ação 😀',
    '{"1":[[],{},null,"a"]}': {
      1: [[], {}, null, 'a']
    },
  };
  valueByText.forEach((text, value) {
    test('encodes $text', () => expect(encodeJson(value), text));
  });

  test('indents only what is longer than the single line limit', () {
    const settings =
        EncoderSettings(indent: '  ', singleLineLimit: 5, afterKeyIndent: ' ');
    final value = {
      'a': [1, 2],
      'b': ['long', 'text']
    };
    expect(encodeJson(value, settings: settings),
        '{\n  "a": [1,2],\n  "b": [\n    "long",\n    "text"\n  ]\n}');
  });

  test('a long list keeps its elements, in a time that grows with its length',
      () {
    const length = 10000, factor = 10;
    final short = List.generate(length, (i) => i % 10);
    final long = List.generate(length * factor, (i) => i % 10);
    int fastest(List<int> list) => List.generate(5, (_) {
          final watch = Stopwatch()..start();
          encodeJson(list);
          return watch.elapsedMicroseconds;
        }).reduce((a, b) => a < b ? a : b);

    expect(encodeJson(long), '[${long.join(',')}]');
    expect(fastest(long) / fastest(short), lessThan(factor * 5));
  });
}

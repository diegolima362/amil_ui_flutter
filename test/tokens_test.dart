import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/generate_tokens.dart';

void main() {
  test('tokens.g.dart está em dia com tokens.json', () {
    final tokens =
        jsonDecode(File('tool/tokens.json').readAsStringSync()) as Json;
    expect(
      File('lib/src/tokens.g.dart').readAsStringSync(),
      generate(tokens),
      reason: 'rode dart run tool/generate_tokens.dart',
    );
  });

  test('converte OKLCH para sRGB', () {
    expect(toArgbHex('oklch(1 0 0)'), 'FFFFFFFF');
    expect(toArgbHex('oklch(0 0 0 / 0.6)'), '99000000');
    expect(toArgbHex('oklch(0.62796 0.25768 29.2339)'), 'FFFF0000');
    expect(toArgbHex('oklch(0.5461 0.2152 262.88)'), 'FF2563EB');
  });
}

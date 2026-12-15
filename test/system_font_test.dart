import 'package:amil_ui/amil_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (platform, body, title) in const [
    (TargetPlatform.iOS, 'CupertinoSystemText', 'CupertinoSystemDisplay'),
    (TargetPlatform.android, 'Roboto', 'Roboto'),
  ]) {
    testWidgets('systemFont usa a fonte do ${platform.name}', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      late TextTheme text;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(),
          child: AmilScope(
            theme: const AmilTheme(font: systemFont),
            child: Builder(
              builder: (context) {
                text = Theme.of(context).textTheme;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      debugDefaultTargetPlatformOverride = null;
      expect(text.bodyLarge!.fontFamily, body);
      expect(text.displayLarge!.fontFamily, title);
    });
  }
}

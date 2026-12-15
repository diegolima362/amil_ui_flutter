import 'package:amil_ui/amil_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final density in AmilDensity.values) {
    testWidgets('a seta do DropdownMenu cabe e fica no centro: $density', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (_, child) => AmilScope(
            theme: AmilTheme(density: density),
            touch: false,
            child: child!,
          ),
          home: const Scaffold(
            body: DropdownMenu<int>(
              initialSelection: 1,
              dropdownMenuEntries: [DropdownMenuEntry(value: 1, label: 'Um')],
            ),
          ),
        ),
      );
      final field = tester.getRect(find.byType(InputDecorator));
      final icon = tester.getRect(
        find.descendant(
          of: find.byType(InputDecorator),
          matching: find.byIcon(Icons.arrow_drop_down),
        ),
      );
      expect(icon.center.dy, moreOrLessEquals(field.center.dy));
      expect(icon.height, 18);
    });
  }
}

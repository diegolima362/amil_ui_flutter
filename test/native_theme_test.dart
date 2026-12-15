import 'package:amil_ui/amil_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Color? brand,
    double? radius,
    bool touch = false,
  }) => tester.pumpWidget(
    MaterialApp(
      builder: (_, child) => AmilScope(
        brightness: .light,
        theme: AmilTheme(brand: brand, radius: radius ?? 8),
        touch: touch,
        child: child!,
      ),
      home: Scaffold(body: Center(child: child)),
    ),
  );

  Material surface(WidgetTester tester, Type button) => tester.widget<Material>(
    find.descendant(of: find.byType(button), matching: find.byType(Material)),
  );

  testWidgets('botão nativo segue cor, raio e toque do tema', (tester) async {
    const brand = Color(0xFF0F766E);
    await pump(
      tester,
      FilledButton(onPressed: () {}, child: const Text('Ok')),
      brand: brand,
      radius: 12,
      touch: true,
    );
    await tester.pumpAndSettle();
    final material = surface(tester, FilledButton);
    expect(material.color, brand);
    expect(
      (material.shape! as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(12),
    );
    expect(tester.getSize(find.byType(FilledButton)).height, 48);
  });

  testWidgets('campo e botão nativos têm a mesma altura', (tester) async {
    for (final touch in [false, true]) {
      await pump(
        tester,
        Column(
          children: [
            const TextField(),
            OutlinedButton(onPressed: () {}, child: const Text('Ok')),
          ],
        ),
        touch: touch,
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(TextField)).height,
        tester.getSize(find.byType(OutlinedButton)).height,
      );
    }
  });

  testWidgets('seleção tem a mesma altura do campo', (tester) async {
    for (final touch in [false, true]) {
      await pump(
        tester,
        const Column(
          children: [
            TextField(),
            DropdownMenu<int>(
              dropdownMenuEntries: [DropdownMenuEntry(value: 1, label: 'Um')],
            ),
          ],
        ),
        touch: touch,
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(DropdownMenu<int>)).height,
        tester.getSize(find.byType(TextField).first).height,
      );
    }
  });

  testWidgets('diálogo nativo recebe o tema', (tester) async {
    await pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => AlertDialog(
              actions: [
                FilledButton(onPressed: () {}, child: const Text('Ok')),
              ],
            ),
          ),
          child: const Text('Abrir'),
        ),
      ),
      brand: const Color(0xFF0F766E),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(surface(tester, FilledButton).color, const Color(0xFF0F766E));
  });

  testWidgets('marca clara ganha contorno no botão', (tester) async {
    final button = FilledButton(onPressed: () {}, child: const Text('Ok'));
    await pump(tester, button, brand: const Color(0xFFFACC15));
    await tester.pumpAndSettle();
    final light = surface(tester, FilledButton).shape! as OutlinedBorder;
    expect(light.side.style, BorderStyle.solid);
    expect(light.side.width, greaterThan(0));
    await pump(tester, button, brand: const Color(0xFF0F766E));
    await tester.pumpAndSettle();
    final dark = surface(tester, FilledButton).shape! as OutlinedBorder;
    expect(dark.side.style, BorderStyle.none);
  });
}

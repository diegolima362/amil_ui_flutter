import 'package:amil_ui/amil_ui.dart';
import 'package:amil_ui/creator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const brands = [
    null,
    Color(0xFFFACC15),
    Color(0xFF0F766E),
    Color(0xFFDC2626),
    Color(0xFF7C3AED),
    Color(0xFF000000),
    Color(0xFFFFFFFF),
  ];
  for (final vibe in AmilVibe.values) {
    test('${vibe.name} mantém o contraste e a cor principal', () {
      for (final brand in brands) {
        for (final palette in AmilPalette.values) {
          for (final contrast in AmilContrast.values) {
            for (final brightness in Brightness.values) {
              final colors = AmilTheme(
                brand: brand,
                palette: palette,
                vibe: vibe,
                contrast: contrast,
              ).colors(brightness);
              expect(
                contrastIssues(colors),
                isEmpty,
                reason: '$brand, $palette, $contrast, $brightness',
              );
              if (brand != null) expect(colors[$primary], brand);
            }
          }
        }
      }
    });
  }

  testWidgets('densidade muda espaço e altura, e o toque fica em 48', (
    tester,
  ) async {
    Future<(double, double)> measure(AmilDensity density, bool touch) async {
      late double space;
      await tester.pumpWidget(
        MaterialApp(
          home: AmilScope(
            theme: AmilTheme(density: density),
            touch: touch,
            child: Builder(
              builder: (context) {
                space = context.space(4);
                return Center(
                  child: FilledButton(
                    onPressed: () {},
                    child: const Text('Salvar'),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return (space, tester.getSize(find.byType(FilledButton)).height);
    }

    expect(await measure(AmilDensity.compact, false), (12, 36));
    expect(await measure(AmilDensity.standard, false), (16, 40));
    expect((await measure(AmilDensity.spacious, false)).$2, 48);
    expect((await measure(AmilDensity.compact, true)).$2, 48);
    expect((await measure(AmilDensity.spacious, true)).$2, 56);
  });
}

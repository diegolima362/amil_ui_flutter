import 'package:amil_ui/amil_ui.dart';
import 'package:amil_ui/creator.dart';
import 'package:amil_ui/src/components/glass.dart' show glassOpacity;
import 'package:amil_ui/src/tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    show GlassContainer;
import 'package:material_ui/material_ui.dart';

void main() {
  const brands = [
    null,
    Color(0xFFFACC15),
    Color(0xFF0F766E),
    Color(0xFF000000),
    Color(0xFFFFFFFF),
  ];

  for (final brightness in Brightness.values) {
    for (final base in AmilBase.values) {
      test('${base.name} mantém o contraste no tema ${brightness.name}', () {
        for (final brand in brands) {
          for (final palette in AmilPalette.values) {
            for (final contrast in AmilContrast.values) {
              final colors = AmilTheme(
                brand: brand,
                base: base,
                palette: palette,
                contrast: contrast,
              ).colors(brightness);
              final reason = '$brand, $palette, $contrast';
              expect(contrastIssues(colors), isEmpty, reason: reason);
              if (contrast == .standard) continue;
              for (final (foreground, surface, minimum) in [
                ($mutedForeground, $card, 7.0),
                ($link, $background, 7.0),
                ($destructive, $muted, 7.0),
                ($primarySoftForeground, $primarySoft, 7.0),
                ($input, $card, 4.5),
                ($border, $card, 3.0),
              ]) {
                expect(
                  contrastRatio(
                    colors[foreground]! as Color,
                    colors[surface]! as Color,
                  ),
                  greaterThanOrEqualTo(minimum),
                  reason: '$foreground em $surface, $reason',
                );
              }
            }
          }
        }
      });
    }
  }

  test('sem configuração, o tema é igual aos tokens padrão', () {
    for (final (brightness, tokens) in [
      (Brightness.light, lightTokens),
      (Brightness.dark, darkTokens),
    ]) {
      expect(const AmilTheme().colors(brightness), tokens);
    }
  });

  test('a secundária fica exata e com texto legível', () {
    for (final secondary in brands.nonNulls) {
      for (final brightness in Brightness.values) {
        final colors = AmilTheme(secondary: secondary).colors(brightness);
        expect(colors[$secondary], secondary);
        expect(contrastIssues(colors), isEmpty);
      }
    }
  });

  test('token do app vale por cima do calculado, e o aviso aponta o par', () {
    const faint = Color(0xFFEEEEEE);
    final colors = AmilTheme(
      brand: const Color(0xFF0F766E),
      contrast: .high,
      light: {$mutedForeground: faint},
    ).colors(.light);
    expect(colors[$mutedForeground], faint);
    expect(contrastIssues(colors).map((issue) => issue.foreground).toSet(), {
      $mutedForeground,
    });
  });

  test('título e subtítulo têm fonte própria, ou seguem a do corpo', () {
    AmilFont font(String name) =>
        ({textStyle}) => textStyle!.copyWith(fontFamily: name);
    List<String?> families(AmilTheme theme) => [
      for (final token in [$display, $title, $heading, $subheading, $body])
        (theme.shared[token]! as TextStyle).fontFamily,
    ];
    expect(families(AmilTheme(font: font('C'))), ['C', 'C', 'C', 'C', 'C']);
    expect(
      families(
        AmilTheme(
          font: font('C'),
          titleFont: font('T'),
          subtitleFont: font('S'),
        ),
      ),
      ['T', 'T', 'T', 'S', 'C'],
    );
  });

  test('elevação zero tira as sombras', () {
    List<BoxShadow> shadow(double elevation) =>
        AmilTheme(elevation: elevation).colors(.light)[$shadowLg]!
            as List<BoxShadow>;
    expect(shadow(0), isEmpty);
    expect(shadow(2).first.blurRadius, shadow(1).first.blurRadius * 2);
  });

  Future<BuildContext> pump(
    WidgetTester tester,
    AmilTheme theme, {
    bool highContrast = false,
    Widget child = const SizedBox(),
  }) async {
    late BuildContext result;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(highContrast: highContrast),
          child: AmilScope(
            theme: theme,
            brightness: .light,
            touch: true,
            child: child!,
          ),
        ),
        home: Builder(
          builder: (context) {
            result = context;
            return Center(child: child);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('widget nativo segue base, fonte, texto e elevação', (
    tester,
  ) async {
    final theme = Theme.of(
      await pump(
        tester,
        AmilTheme(
          base: .neutral,
          elevation: 0,
          font: ({textStyle}) => textStyle!.copyWith(fontFamily: 'Inter'),
          text: {$label: const TextStyle(fontSize: 15)},
        ),
      ),
    );
    final background = theme.colorScheme.surface;
    expect(background.r, background.b);
    final label = theme.filledButtonTheme.style!.textStyle!.resolve({})!;
    expect((label.fontFamily, label.fontSize), ('Inter', 15));
    expect(label.fontWeight, FontWeight.w500);
    expect(theme.cardTheme.elevation, 0);
    expect(theme.dialogTheme.elevation, 0);
  });

  testWidgets('a seta do grupo aberto aparece com principal igual ao fundo', (
    tester,
  ) async {
    final theme = Theme.of(
      await pump(tester, const AmilTheme(brand: Color(0xFFFFFFFF))),
    );
    expect(
      contrastRatio(
        theme.expansionTileTheme.iconColor!,
        theme.colorScheme.surface,
      ),
      greaterThan(4.5),
    );
  });

  test('o vidro mantém o texto legível sobre branco e preto', () {
    for (final brand in brands) {
      for (final base in AmilBase.values) {
        for (final brightness in Brightness.values) {
          final colors = AmilTheme(brand: brand, base: base).colors(brightness);
          final surface = colors[$popover]! as Color;
          final text = colors[$foreground]! as Color;
          final muted = colors[$mutedForeground]! as Color;
          final bar = glassOpacity(surface, [text]);
          expect(bar, lessThan(0.85));
          for (final (opacity, text) in [
            (bar, text),
            (glassOpacity(surface, [text, muted]), muted),
          ]) {
            for (final behind in const [Color(0xFFFFFFFF), Color(0xFF000000)]) {
              final mixed = Color.alphaBlend(
                surface.withValues(alpha: opacity),
                behind,
              );
              expect(contrastRatio(text, mixed), greaterThanOrEqualTo(4.5));
            }
          }
        }
      }
    }
  });

  testWidgets('o vidro desfoca o fundo e some no alto contraste', (
    tester,
  ) async {
    const panel = AmilGlass(
      borderRadius: BorderRadius.all(Radius.circular(20)),
      child: SizedBox(width: 200, height: 80),
    );
    for (final (surface, contrast, blurred) in [
      (AmilSurface.solid, null, false),
      (AmilSurface.glass, null, true),
      (AmilSurface.glass, AmilContrast.high, false),
    ]) {
      await pump(
        tester,
        AmilTheme(surface: surface, contrast: contrast),
        child: panel,
      );
      expect(
        find.byType(GlassContainer),
        blurred ? findsOneWidget : findsNothing,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('o estilo adaptável é vidro só no iOS', (tester) async {
    for (final platform in TargetPlatform.values) {
      late BuildContext inner;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(),
          child: AmilScope(
            platform: platform,
            child: Builder(
              builder: (context) {
                inner = context;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      expect(AmilSurfaceStyle.isGlass(inner), platform == TargetPlatform.iOS);
      expect(Theme.of(inner).platform, platform);
    }
  });

  testWidgets('a elevação muda a sombra de card, menu e diálogo', (
    tester,
  ) async {
    Future<List<double>> heights(double elevation) async {
      final theme = Theme.of(
        await pump(tester, AmilTheme(elevation: elevation)),
      );
      return [
        theme.cardTheme.elevation!,
        theme.popupMenuTheme.elevation!,
        theme.dialogTheme.elevation!,
      ];
    }

    expect(await heights(0), [0, 0, 0]);
    expect(await heights(1), [1, 4, 16]);
    expect(await heights(4), [4, 16, 24]);
  });

  testWidgets('espaçamento muda margens e mantém a altura do botão', (
    tester,
  ) async {
    Future<(Size, double)> measure(double spacing) async {
      final context = await pump(
        tester,
        AmilTheme(spacing: spacing),
        child: FilledButton(onPressed: () {}, child: const Text('Salvar')),
      );
      return (tester.getSize(find.byType(FilledButton)), context.space(5));
    }

    final (compact, compactGap) = await measure(3);
    final (roomy, roomyGap) = await measure(6);
    expect((compactGap, roomyGap), (15, 30));
    expect(roomy.width, greaterThan(compact.width));
    expect((compact.height, roomy.height), (48, 48));
  });

  testWidgets('alto contraste segue o sistema, e o app pode fixar', (
    tester,
  ) async {
    Future<Color> divider(AmilContrast? contrast) async => $border.resolve(
      await pump(tester, AmilTheme(contrast: contrast), highContrast: true),
    );
    expect(await divider(null), await divider(.high));
    expect(await divider(.standard), isNot(await divider(.high)));
  });
}

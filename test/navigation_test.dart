import 'package:amil_ui/amil_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    show GlassTabBar;
import 'package:material_ui/material_ui.dart'
    show DefaultMaterialLocalizations, NavigationBar, Theme;

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(1280, 800),
    Brightness brightness = .light,
    AmilTheme theme = const AmilTheme(surface: .solid),
    TargetPlatform platform = .linux,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFFFFFFFF),
        localizationsDelegates: const [DefaultMaterialLocalizations.delegate],
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (_, child) => AmilScope(
          theme: theme,
          platform: platform,
          brightness: brightness,
          child: child!,
        ),
        home: Align(
          alignment: .topLeft,
          child: SizedBox(width: 300, child: child),
        ),
      ),
    );
  }

  group('navegação', () {
    const bed = IconData(0xe000);
    Widget navigation({ValueChanged<int>? onSelect, int selected = 0}) =>
        AmilNavigation(
          items: const [
            AmilNavItem(label: 'Início', icon: bed),
            AmilNavItem(label: 'Histórico', icon: bed),
          ],
          selected: selected,
          onSelect: onSelect ?? (_) {},
          child: ListView(
            children: [
              for (var i = 0; i < 40; i++)
                SizedBox(height: 50, key: ValueKey(i)),
            ],
          ),
        );

    Future<void> pumpAt(
      WidgetTester tester,
      double width,
      Widget child, {
      AmilTheme theme = const AmilTheme(surface: .solid),
      TargetPlatform platform = .linux,
    }) => pump(
      tester,
      theme: theme,
      platform: platform,
      OverflowBox(
        alignment: .topLeft,
        minWidth: width,
        maxWidth: width,
        minHeight: 640,
        maxHeight: 640,
        child: child,
      ),
      size: const Size(1280, 640),
    );

    testWidgets('some ao rolar para baixo e volta ao rolar para cima', (
      tester,
    ) async {
      await pumpAt(tester, 360, navigation());
      final label = find.text('Histórico');
      expect(tester.getRect(label).bottom, lessThan(640));
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.getRect(label).top, greaterThan(640));
      await tester.drag(find.byType(ListView), const Offset(0, 100));
      await tester.pumpAndSettle();
      expect(tester.getRect(label).bottom, lessThan(640));
    });

    testWidgets('a última linha da lista fica acima da barra', (tester) async {
      await pumpAt(tester, 360, navigation());
      final list = tester.widget<ListView>(find.byType(ListView));
      expect(list.padding, isNull);
      await tester.drag(find.byType(ListView), const Offset(0, -5000));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byKey(const ValueKey(39))).bottom,
        lessThan(640 - 60),
      );
    });

    testWidgets('o destaque desliza até o item escolhido', (tester) async {
      for (final width in [360.0, 800.0, 1100.0]) {
        await pumpAt(tester, width, navigation());
        await tester.pumpAndSettle();
        final selection = find.byKey(const ValueKey('selection'));
        final start = tester.getCenter(selection);
        await pumpAt(tester, width, navigation(selected: 1));
        await tester.pump(const Duration(milliseconds: 40));
        final middle = tester.getCenter(selection);
        await tester.pumpAndSettle();
        final end = tester.getCenter(selection);
        expect((middle - start).distance, greaterThan(0));
        expect((end - middle).distance, greaterThan(0));
        expect(
          tester
              .getRect(selection)
              .contains(tester.getCenter(find.text('Histórico'))),
          isTrue,
        );
      }
    });

    testWidgets('no Android a barra é a nativa, na largura toda', (
      tester,
    ) async {
      int? tapped;
      for (final scale in [1.0, 2.0]) {
        await pumpAt(
          tester,
          360,
          MediaQuery.withClampedTextScaling(
            minScaleFactor: scale,
            child: navigation(onSelect: (index) => tapped = index),
          ),
          platform: .android,
        );
        await tester.pumpAndSettle();
        final bar = tester.getRect(find.byType(NavigationBar));
        expect((bar.left, bar.right, bar.bottom), (0, 360, 640));
        // Da cor do fundo: quem separa é a linha.
        final theme = Theme.of(tester.element(find.byType(NavigationBar)));
        expect(
          theme.navigationBarTheme.backgroundColor,
          theme.colorScheme.surface,
        );
        expect(bar.height, scale == 1 ? lessThan(84) : greaterThan(64));
        expect(tester.takeException(), isNull);
      }
      await tester.tap(find.text('Histórico'));
      expect(tapped, 1);
    });

    testWidgets('a barra nativa não reserva a margem do topo da tela', (
      tester,
    ) async {
      final heights = <double>[];
      for (final top in [0.0, 52.0]) {
        await pumpAt(
          tester,
          360,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(padding: .only(top: top, bottom: 24)),
              child: navigation(),
            ),
          ),
          platform: .android,
        );
        await tester.pumpAndSettle();
        heights.add(tester.getSize(find.byType(NavigationBar)).height);
      }
      expect(heights.last, heights.first);
    });

    testWidgets('no iOS e com leitor de tela a barra não some ao rolar', (
      tester,
    ) async {
      for (final (platform, reader) in [
        (TargetPlatform.iOS, false),
        (TargetPlatform.android, true),
      ]) {
        await pumpAt(
          tester,
          360,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(accessibleNavigation: reader),
              child: navigation(),
            ),
          ),
          platform: platform,
        );
        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(tester.getRect(find.text('Histórico')).bottom, lessThan(640));
      }
    });

    testWidgets('a barra de vidro navega e anuncia o item atual', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      int? tapped;
      await pumpAt(
        tester,
        360,
        navigation(onSelect: (index) => tapped = index),
        theme: const AmilTheme(surface: .glass),
      );
      await tester.pumpAndSettle();
      expect(find.byType(GlassTabBar), findsOneWidget);
      // A lente desenha os rótulos de novo, sem repetir no leitor de tela.
      expect(find.semantics.byLabel('Início'), findsOne);
      expect(find.semantics.byLabel('Histórico'), findsOne);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Início').first),
        isSemantics(isSelected: true),
      );
      await tester.tap(find.text('Histórico').first);
      await tester.pumpAndSettle();
      expect(tapped, 1);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });

    testWidgets('mudar a largura não deixa o destaque para trás', (
      tester,
    ) async {
      await pumpAt(tester, 200, navigation());
      await pumpAt(tester, 400, navigation());
      final selection = find.byKey(const ValueKey('selection'));
      final width = tester.getSize(selection).width;
      await tester.pumpAndSettle();
      expect(tester.getSize(selection).width, width);
      expect(width, greaterThan(150));
    });

    testWidgets('movimento reduzido troca o destaque sem deslizar', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpAt(tester, 360, navigation());
      final selection = find.byKey(const ValueKey('selection'));
      await pumpAt(tester, 360, navigation(selected: 1));
      await tester.pump(const Duration(milliseconds: 1));
      final now = tester.getCenter(selection);
      await tester.pumpAndSettle();
      expect(tester.getCenter(selection), now);
    });

    testWidgets('a passagem entre barra e painel não estoura', (tester) async {
      for (final width in [360.0, 1100.0, 800.0, 360.0]) {
        await pumpAt(tester, width, navigation());
        for (var frame = 0; frame < 25; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
          expect(tester.takeException(), isNull, reason: '$width, $frame');
        }
      }
      expect(tester.getRect(find.byType(ListView)).left, 0);
      expect(find.text('Histórico'), findsOneWidget);
    });

    testWidgets('vira painel lateral em largura maior e mantém a rolagem', (
      tester,
    ) async {
      int? picked;
      final child = navigation(onSelect: (index) => picked = index);
      await pumpAt(tester, 360, child);
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      final offset = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels;
      await pumpAt(tester, 1100, child);
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(ListView)).left, 244);
      final lists = tester.stateList<ScrollableState>(find.byType(Scrollable));
      expect(lists.any((s) => s.position.pixels == offset), isTrue);
      await tester.tap(find.text('Histórico'));
      expect(picked, 1);
    });
  });
}

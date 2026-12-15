import 'package:amil_ui/amil_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show Material, MaterialApp, Theme;
import 'package:material_symbols_icons/symbols.dart';

import '../pages/create_page.dart';
import '../pages/components_page.dart';
import '../pages/foundations_page.dart';
import '../pages/gallery_page.dart';
import 'settings.dart';

class CatalogApp extends StatefulWidget {
  const CatalogApp({
    this.initialLocation = '/create',
    this.settings,
    super.key,
  });

  final String initialLocation;

  /// Sem valor, começa do padrão.
  final CatalogSettings? settings;

  @override
  State<CatalogApp> createState() => _CatalogAppState();
}

class _CatalogAppState extends State<CatalogApp> {
  late final _settings = widget.settings ?? CatalogSettings();
  late final _router = GoRouter(
    initialLocation: widget.initialLocation,
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            _Shell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/components',
            pageBuilder: (_, _) => const NoTransitionPage(
              key: ValueKey('components'),
              child: ComponentsPage(),
            ),
          ),
          GoRoute(
            path: '/components/:id',
            pageBuilder: (_, state) => NoTransitionPage(
              key: const ValueKey('components'),
              child: ComponentsPage(selected: state.pathParameters['id']),
            ),
          ),
          GoRoute(
            path: '/foundations',
            pageBuilder: (_, _) =>
                const NoTransitionPage(child: FoundationsPage()),
          ),
          GoRoute(
            path: '/gallery',
            pageBuilder: (_, _) => const NoTransitionPage(child: GalleryPage()),
          ),
          GoRoute(
            path: '/create',
            pageBuilder: (_, _) => const NoTransitionPage(child: CreatePage()),
          ),
        ],
      ),
    ],
    errorPageBuilder: (_, _) =>
        const NoTransitionPage(child: ComponentsPage(selected: '')),
  );

  @override
  void dispose() {
    _router.dispose();
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SettingsScope(
    settings: _settings,
    child: MaterialApp.router(
      title: 'Amil UI creator',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      builder: (context, child) => CatalogTheme(
        child: Builder(
          builder: (context) =>
              // A cor do Scaffold fica transparente quando há desenho no fundo.
              Material(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: child,
              ),
        ),
      ),
    ),
  );
}

class _Shell extends StatelessWidget {
  const _Shell({required this.location, required this.child});

  static const _paths = ['/create', '/gallery', '/components', '/foundations'];

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final index = _paths.indexWhere(location.startsWith);
    return AmilNavigation(
      items: const [
        AmilNavItem(label: 'Create', icon: Symbols.tune_rounded),
        AmilNavItem(label: 'Gallery', icon: Symbols.grid_view_rounded),
        AmilNavItem(label: 'Components', icon: Symbols.widgets_rounded),
        AmilNavItem(label: 'Foundations', icon: Symbols.palette_rounded),
      ],
      selected: index < 0 ? 0 : index,
      onSelect: (index) => context.go(_paths[index]),
      child: child,
    );
  }
}

import 'package:amil_ui/amil_ui.dart';
import 'package:amil_ui/themes.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../catalog/settings.dart';

/// Os temas prontos. Escolher um abre ele no criador.
class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = CatalogSettings.of(context);
    final text = Theme.of(context).textTheme;
    final gutter = $gutter.resolve(context);
    final padding = MediaQuery.paddingOf(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        gutter,
        padding.top + gutter,
        gutter,
        padding.bottom + gutter,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: context.space(2),
        children: [
          Text('Gallery', style: text.headlineMedium),
          const Text('Pick a theme to open it in the creator.'),
          SizedBox(height: context.space(2)),
          AmilThemeGallery(
            themes: amilPresets,
            selected: amilPresets.where(settings.matches).firstOrNull,
            tileWidth: 280,
            onSelect: (preset) {
              settings.apply(preset);
              context.go('/create');
            },
          ),
        ],
      ),
    );
  }
}

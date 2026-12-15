import 'package:amil_ui/amil_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../catalog/settings.dart';
import 'create/blocks.dart';
import 'create/controls.dart';
import 'create/device_preview.dart';

/// Controles ao lado da prévia quando cabem. Em espaço menor, eles abrem numa
/// folha baixa, e a prévia continua visível acima dela.
class CreatePage extends StatefulWidget {
  const CreatePage({super.key});

  @override
  State<CreatePage> createState() => _CreatePageState();
}

class _CreatePageState extends State<CreatePage> {
  /// Nulo mostra os blocos soltos.
  Device? _device;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final padding = MediaQuery.paddingOf(context);
      final preview = Expanded(
        child: _Preview(
          device: _device,
          onDeviceChanged: (device) => setState(() => _device = device),
        ),
      );
      if (constraints.maxWidth < 640) {
        return Column(
          children: [
            const CreateToolbar(),
            // A barra já ocupou o recuo do topo.
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: Column(children: [preview]),
              ),
            ),
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              context.space(4),
              padding.top + context.space(3),
              0,
              context.space(3),
            ),
            child: SizedBox(
              width: 300,
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    // As ações ficam fixas, porque os controles rolam.
                    Padding(
                      padding: EdgeInsets.all(context.space(4)),
                      child: const CreateActions(),
                    ),
                    const Divider(),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.only(bottom: padding.bottom),
                        child: const CreateControls(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          preview,
        ],
      );
    },
  );
}

class _Preview extends StatefulWidget {
  const _Preview({required this.device, required this.onDeviceChanged});

  final Device? device;
  final ValueChanged<Device?> onDeviceChanged;

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  TargetPlatform _platform = TargetPlatform.iOS;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final device = widget.device;
      final gutter = $gutter.resolve(context);
      final padding = MediaQuery.paddingOf(context);
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final labels = constraints.maxWidth >= 560 * scale;
      ButtonSegment<Device?> segment(
        Device? device,
        String label,
        IconData icon,
      ) => ButtonSegment(
        value: device,
        icon: Icon(icon, semanticLabel: labels ? null : label),
        label: labels ? Text(label) : null,
        tooltip: labels ? null : label,
      );

      return Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              padding.top + context.space(3),
              gutter,
              context.space(3),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: context.space(2),
              children: [
                Flexible(
                  // Folga para fontes largas, que chegam depois da primeira tela.
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: labels ? 460 * scale : 0,
                    ),
                    child: SegmentedButton<Device?>(
                      showSelectedIcon: false,
                      segments: [
                        segment(null, 'Blocks', Symbols.dashboard_rounded),
                        segment(
                          Device.mobile,
                          'Mobile',
                          Symbols.smartphone_rounded,
                        ),
                        segment(
                          Device.tablet,
                          'Tablet',
                          Symbols.tablet_mac_rounded,
                        ),
                        segment(
                          Device.desktop,
                          'Desktop',
                          Symbols.desktop_windows_rounded,
                        ),
                      ],
                      selected: {device},
                      onSelectionChanged: (selected) =>
                          widget.onDeviceChanged(selected.single),
                    ),
                  ),
                ),
                const _ThemeToggle(),
              ],
            ),
          ),
          if (device == Device.mobile || device == Device.tablet)
            Padding(
              padding: EdgeInsets.only(bottom: context.space(3)),
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: 200 * scale),
                child: SegmentedButton<TargetPlatform>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: TargetPlatform.iOS,
                      label: Text('iOS'),
                    ),
                    ButtonSegment(
                      value: TargetPlatform.android,
                      label: Text('Android'),
                    ),
                  ],
                  selected: {_platform},
                  onSelectionChanged: (selected) =>
                      setState(() => _platform = selected.single),
                ),
              ),
            ),
          Expanded(
            child: switch (device) {
              null => SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  4,
                  gutter,
                  padding.bottom + context.space(6),
                ),
                child: const Blocks(),
              ),
              final device => Padding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  4,
                  gutter,
                  padding.bottom + context.space(3),
                ),
                child: DevicePreview(
                  device,
                  platform: device == Device.desktop
                      ? TargetPlatform.macOS
                      : _platform,
                ),
              ),
            },
          ),
        ],
      );
    },
  );
}

/// Muda só o tema que aparece na prévia. O arquivo exportado traz os dois.
class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final settings = CatalogSettings.of(context);
    return IconButton.outlined(
      onPressed: () => settings.update(
        () => settings.brightness = dark ? Brightness.light : Brightness.dark,
      ),
      icon: Icon(dark ? Symbols.light_mode_rounded : Symbols.dark_mode_rounded),
      tooltip: dark ? 'Preview light theme' : 'Preview dark theme',
    );
  }
}

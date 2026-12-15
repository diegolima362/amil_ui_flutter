import 'package:amil_ui/amil_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../catalog/settings.dart';
import 'demo_app.dart';

enum Device {
  mobile(Size(390, 780)),
  tablet(Size(820, 1100)),
  desktop(Size(1280, 800));

  const Device(this.size);

  final Size size;
}

/// O app de demonstração no tamanho de [device], reduzido quando não cabe.
class DevicePreview extends StatelessWidget {
  const DevicePreview(this.device, {required this.platform, super.key});

  final Device device;

  /// Sistema que a demo imita.
  final TargetPlatform platform;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(device == Device.mobile ? 32 : 16);
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Container(
          width: device.size.width,
          height: device.size.height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(borderRadius: shape),
          foregroundDecoration: BoxDecoration(
            borderRadius: shape,
            border: Border.all(width: 2, color: $input.resolve(context)),
          ),
          // Tela, recuo e tema próprios, para a demo reagir à moldura e não à
          // janela.
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              size: device.size,
              padding: EdgeInsets.zero,
              viewPadding: EdgeInsets.zero,
              viewInsets: EdgeInsets.zero,
            ),
            child: CatalogTheme(
              touch: device != Device.desktop,
              platform: platform,
              child: ScaffoldMessenger(
                // Menus e diálogos da demo abrem dentro da moldura.
                child: Navigator(
                  key: ValueKey(device),
                  onGenerateRoute: (_) => PageRouteBuilder<void>(
                    pageBuilder: (_, _, _) => const DemoApp(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/widgets.dart';

import 'catalog/catalog_app.dart';
import 'catalog/saved_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(CatalogApp(settings: await loadSettings()));
}

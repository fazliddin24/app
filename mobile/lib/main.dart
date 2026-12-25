import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'controller.dart';
import 'store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await LoveStoryStore.open();
  final controller = LoveStoryController(store);
  await controller.boot();
  runApp(LoveStoryApp(controller: controller));
}

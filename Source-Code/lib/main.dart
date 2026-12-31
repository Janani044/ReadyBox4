import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/checklist_store.dart';
import 'services/demo_auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DemoAuthService.instance.loadSavedAccounts();
  await ChecklistStore.instance.loadItems();
  runApp(const RainWaterApp());
}

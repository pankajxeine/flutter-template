import 'package:flutter/services.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'core/config/app_logger.dart';
import 'core/config/environment.dart';
import 'core/config/local_storage.dart';
import 'utils/rest_api.dart';

import 'app.dart';

void main() async {
  AppLogger.configure(isProduction: false);
  final log = AppLogger.getLogger("main_local.dart");

  ProfileConstants.setEnvironment(Environment.dev);
  final apiBaseUrl = ProfileConstants.api.toString();
  if (apiBaseUrl != 'mock') {
    RestApi.configureGlobal(baseUrl: apiBaseUrl);
  }

  log.info("Starting App with env: {}", [Environment.dev.name]);

  WidgetsFlutterBinding.ensureInitialized();

  const defaultLanguage = "en";
  AppLocalStorage().setStorage(StorageType.sharedPreferences);
  await AppLocalStorage().save(StorageKeys.language.name, defaultLanguage);
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]).then((
    _,
  ) {
    // runApp(const AdminApp());
    runApp(const App(language: defaultLanguage));
  });
}

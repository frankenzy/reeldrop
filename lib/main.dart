import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:path_provider/path_provider.dart';

import 'core/theme/app_theme.dart';
import 'data/android_bridge.dart';
import 'data/facebook_session.dart';
import 'data/http_download_repository.dart';
import 'data/json_download_history_repository.dart';
import 'domain/video_source.dart';
import 'providers/direct_url_provider.dart';
import 'providers/facebook_provider.dart';
import 'providers/meta_authorized_provider.dart';
import 'ui/app_controller.dart';
import 'ui/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final documents = await getApplicationDocumentsDirectory();
  const session = FacebookSession();
  final controller = AppController(
    resolvers: ResolverRegistry([
      const MetaAuthorizedProvider(),
      FacebookProvider(cookieHeader: session.cookieHeader),
      const DirectUrlProvider(),
    ]),
    downloads: HttpDownloadRepository(await getTemporaryDirectory()),
    history: JsonDownloadHistoryRepository(
      File('${documents.path}/history.json'),
    ),
    android: AndroidBridge(),
    session: session,
  );
  runApp(ReelDropApp(controller: controller));
  await controller.start();
}

class ReelDropApp extends StatelessWidget {
  const ReelDropApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReelDrop',
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.light,
      home: HomePage(controller: controller),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';

import 'src/app.dart';
import 'src/config/app_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initializeNaverMap();
  runApp(const CardFinderApp());
}

Future<void> _initializeNaverMap() async {
  if (!AppConfig.hasNaverMapClientId) {
    return;
  }

  try {
    await FlutterNaverMap().init(
      clientId: AppConfig.naverMapClientId,
      onAuthFailed: (exception) {
        debugPrint('Naver Map auth failed: $exception');
      },
    );
  } catch (exception) {
    debugPrint('Naver Map init failed: $exception');
  }
}

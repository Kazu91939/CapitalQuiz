import 'package:capital/styles/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'screens/main_screen.dart'; // 作成した画面をインポート

void main() async {
  // Flutterのバインディング初期化（非同期処理を行う前に必要）
  WidgetsFlutterBinding.ensureInitialized();

  // AdMobの初期化
  await MobileAds.instance.initialize();

  // 2. ★ここを追加：あなたのAndroid端末をテストデバイスとして登録
  // ログに出ていた ID "DD76298CE76C9DF2932F7D125AD98FB5" を指定します
  RequestConfiguration configuration = RequestConfiguration(
    testDeviceIds: ["DD76298CE76C9DF2932F7D125AD98FB5"],
  );
  await MobileAds.instance.updateRequestConfiguration(configuration);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
  ));

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 共通のボタンテーマを定義
    final sharedFilledButtonTheme = FilledButtonThemeData(
      style: FilledButton.styleFrom(
        // StadiumBorder を指定することで、両端が完全な半円（カプセル型）になります
        shape: const StadiumBorder(),
      ),
    );

    return MaterialApp(
      title: '首都クイズ',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: AppColors.green500,
        brightness: Brightness.light,
        filledButtonTheme: sharedFilledButtonTheme,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        // ダークモードでも colorSchemeSeed を指定するとボタンの色などが統一されます
        colorSchemeSeed: AppColors.green700,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.nightBackground,
        filledButtonTheme: sharedFilledButtonTheme,
      ),
      themeMode: ThemeMode.system,
      home: const MainScreen(),
    );
  }
}
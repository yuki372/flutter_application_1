import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/title_screen.dart';
import 'services/socket_service.dart';
import 'services/unity_bridge_service.dart';
import 'providers/user_provider.dart';

// グローバルナビゲーションキー (Overlay表示などに使用)
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  // Flutterエンジンの初期化
  WidgetsFlutterBinding.ensureInitialized();

  // シングルトンサービスのインスタンス生成
  final socketService = SocketService();
  final unityBridge = UnityBridgeService();

  // Socket通信の初期化（設計書の定数定義に基づきURLを指定）
  // [cite: 12] constants.dart で定義されるURLを使用想定
  socketService.init("ws://localhost:3000"); 

  runApp(
    MultiProvider(
      providers: [
        // インフラ層サービスをDI (Dependency Injection)
        Provider.value(value: socketService),
        Provider.value(value: unityBridge),
        
        // 状態管理・ユースケース層 (MVVM)
        // UserProviderはUnityBridgeServiceに依存するためここで注入
        ChangeNotifierProvider(
          create: (_) => UserProvider(unityBridge),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'ブロックおに',
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.cyan,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const TitleScreen(),
    );
  }
}
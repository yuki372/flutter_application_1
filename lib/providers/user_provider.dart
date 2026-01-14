import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/unity_bridge_service.dart';

/// 担当: ユーザー情報・設定管理クラス [cite: 48]
/// 責務: データの永続化と Unity への同期
class UserProvider extends ChangeNotifier {
  final UnityBridgeService _unityBridge;
  
  // ユーザー状態
  String _username = '';
  
  // 設定状態
  String _quality = '中';
  bool _soundEnabled = true;
  bool _vcEnabled = true;

  UserProvider(this._unityBridge) {
    _loadSettings();
  }

  // ゲッター
  String get username => _username;
  String get quality => _quality;
  bool get soundEnabled => _soundEnabled;
  bool get vcEnabled => _vcEnabled;

  /// 初期化時にローカルストレージから設定を読み込む
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _username = prefs.getString('user_name') ?? '';
    
    // 設定JSONの読み込みまたは個別キーからの読み込み
    _quality = prefs.getString('quality') ?? '中';
    _soundEnabled = prefs.getBool('sound_enabled') ?? true;
    _vcEnabled = prefs.getBool('vc_enabled') ?? true;
    
    notifyListeners();
  }

  /// ユーザー名の保存処理 [cite: 51]
  /// バリデーション: 1~12文字、空白のみ不可 [cite: 33]
  Future<bool> saveUsername(String name) async {
    final trimmedName = name.trim();
    
    // バリデーションチェック
    if (trimmedName.isEmpty || trimmedName.length > 12) {
      return false; 
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', trimmedName);
      _username = trimmedName;

      // 保存成功後、Unity側に名前情報を送信 [cite: 51]
      _unityBridge.sendToUnity("UpdatePlayerName", {"name": trimmedName});
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Error saving username: $e");
      return false;
    }
  }

  /// 設定の更新処理 [cite: 52]
  /// ローカル保存および Unity エンジン設定への同期を行う
  Future<void> updateSettings({
    String? quality,
    bool? soundEnabled,
    bool? vcEnabled,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    if (quality != null) {
      _quality = quality;
      await prefs.setString('quality', _quality);
    }
    if (soundEnabled != null) {
      _soundEnabled = soundEnabled;
      await prefs.setBool('sound_enabled', _soundEnabled);
    }
    if (vcEnabled != null) {
      _vcEnabled = vcEnabled;
      await prefs.setBool('vc_enabled', _vcEnabled);
    }

    // Unity側のエンジン設定(Audio MixerやQualitySettings)を更新するメッセージを送信 [cite: 52]
    _unityBridge.sendToUnity("UpdateEngineSettings", {
      "quality": _quality,
      "audioVolume": _soundEnabled ? 1.0 : 0.0,
      "vcActive": _vcEnabled,
    });

    notifyListeners();
  }
}
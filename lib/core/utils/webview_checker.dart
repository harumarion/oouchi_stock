import 'dart:io';
import 'package:flutter/services.dart';

/// @brief WebView の利用可否を判定するヘルパークラス
///
/// Android 端末で広告 SDK 初期化前に呼び出し、WebView 非対応環境での PacProcessor 例外を回避する
class WebViewChecker {
  /// _channel: ネイティブ側の WebView 利用可否判定を呼び出す MethodChannel
  static const _channel = MethodChannel('com.example.oouchi_stock/webview');

  /// _mockResult: 単体テスト時に判定結果を上書きするためのモック値
  static bool? _mockResult;

  /// @brief テスト用に WebView 判定結果を上書き設定する
  /// @param result 上書きする真偽値（null を渡すとモック設定を解除する）
  static void setMockResult(bool? result) {
    _mockResult = result;
  }

  /// @brief 現在の実行環境で WebView が利用可能かどうかを判定する
  ///
  /// モック結果が設定されている場合はその値を優先し、Android 以外のプラットフォームでは true を返す。
  /// Android の場合は MethodChannel 経由でネイティブ判定を呼び出し、例外発生時は false を返す。
  /// @return WebView が利用可能であれば true、利用不可または例外発生時は false
  static Future<bool> isAvailable() async {
    if (_mockResult != null) return _mockResult!;
    if (!Platform.isAndroid) return true;
    try {
      final result = await _channel.invokeMethod<bool>('isWebViewAvailable');
      return result ?? false;
    } catch (_) {
      return false;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:oouchi_stock/i18n/app_localizations.dart';

/// @brief ログイン画面（LoginPage）
///
/// 画面名: ログイン画面
/// アプリ起動直後に表示され、匿名ログインと Google ログインを選択して認証する画面
class LoginPage extends StatelessWidget {
  /// onLoggedIn: ログイン完了後に呼び出されるコールバック
  final VoidCallback onLoggedIn;

  /// @brief LoginPage のコンストラクタ
  /// @param key ウィジェットキー
  /// @param onLoggedIn 認証成功時に実行されるコールバック
  const LoginPage({super.key, required this.onLoggedIn});

  /// @brief Google アカウントによるログイン処理を実行する
  ///
  /// ログイン画面で「Googleでログイン」ボタンを押したときに実行され、オフライン確認後に Google 認証・リンクを行う
  /// @param context ビルドコンテキスト
  /// @return 認証処理完了を表す Future
  Future<void> _signInWithGoogle(BuildContext context) async {
    try {
      // オフライン時は認証処理を行わず警告を表示
      final conn = await Connectivity().checkConnectivity();
      if (conn == ConnectivityResult.none) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.offline)),
        );
        return;
      }
      final user = FirebaseAuth.instance.currentUser;
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      if (user != null && user.isAnonymous) {
        await user.linkWithCredential(credential);
      } else {
        await FirebaseAuth.instance.signInWithCredential(credential);
      }
      onLoggedIn();
    } on FirebaseAuthException catch (e) {
      // 認証エラーの詳細を表示して原因特定を容易にする
      final msg = '${AppLocalizations.of(context)!.loginFailed}: '
          '${e.message ?? e.code}';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    }
  }

  /// @brief 匿名アカウントによるログイン処理を実行する
  ///
  /// ログイン画面で「匿名で続行」ボタンを押したときに実行される。
  /// Firebase の設定が不完全な場合は [FirebaseAuthException] が投げられるため、
  /// ここで捕捉してエラーメッセージを表示する（例: 匿名認証未有効時の CONFIGURATION_NOT_FOUND）。
  /// @param context ビルドコンテキスト
  /// @return 認証処理完了を表す Future
  Future<void> _signInAnonymously(BuildContext context) async {
    try {
      // オフラインの場合はまず接続を促す
      final conn = await Connectivity().checkConnectivity();
      if (conn == ConnectivityResult.none) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.offline)),
        );
        return;
      }
      await FirebaseAuth.instance.signInAnonymously();
      onLoggedIn();
    } on FirebaseAuthException catch (e) {
      // Firebase の設定不足や Play サービスの問題などで失敗した場合
      final msg = '${AppLocalizations.of(context)!.loginFailed}: '
          '${e.message ?? e.code}';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    }
  }

  /// @brief ログイン画面の UI を構築する
  ///
  /// 匿名ログイン・Google ログインの2つのボタンを画面中央に配置する
  /// @param context ビルドコンテキスト
  /// @return ログインボタン群またはローディングを含む Scaffold ウィジェット
  @override
  Widget build(BuildContext context) {
    // ローカライズデータが読み込まれる前はローディングを表示
    final loc = AppLocalizations.of(context);
    if (loc == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(loc.loginTitle)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => _signInAnonymously(context),
              child: Text(loc.anonymousLogin),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _signInWithGoogle(context),
              child: Text(loc.signInWithGoogle),
            ),
          ],
        ),
      ),
    );
  }
}

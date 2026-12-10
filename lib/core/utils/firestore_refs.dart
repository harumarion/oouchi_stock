import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// @brief 現在ログイン中のユーザーIDを取得する
///
/// FirebaseAuth の currentUser から UID を参照し、未ログイン時は null を返す
/// @return ログイン中のユーザーID（未ログイン時は null）
String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;

/// @brief ユーザーごとの Firestore コレクション参照を取得するヘルパー
///
/// `users/{uid}/{name}` パスのコレクション参照を生成する。
/// 未ログイン状態で呼び出された場合は StateError を送出する。
/// @param name 取得対象のサブコレクション名
/// @return 該当ユーザーのコレクション参照
CollectionReference<Map<String, dynamic>> userCollection(String name) {
  final uid = currentUserId;
  if (uid == null || uid.isEmpty) {
    throw StateError('ログインしていないためコレクション($name)にアクセスできません');
  }
  return FirebaseFirestore.instance.collection('users').doc(uid).collection(name);
}

/// @brief 未ログイン時に例外を投げず null を返すコレクション参照ヘルパー
///
/// ログイン済みであれば `users/{uid}/{name}` のコレクション参照を返し、
/// 未ログインまたは UID が空の場合は null を返す。
/// @param name 取得対象のサブコレクション名
/// @return 該当ユーザーのコレクション参照（未ログイン時は null）
CollectionReference<Map<String, dynamic>>? userCollectionOrNull(String name) {
  final uid = currentUserId;
  if (uid == null || uid.isEmpty) {
    return null;
  }
  return FirebaseFirestore.instance.collection('users').doc(uid).collection(name);
}

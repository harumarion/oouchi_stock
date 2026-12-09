import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// 現在ログイン中のユーザーIDを取得する（未ログイン時は null）
String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;

/// ユーザーごとのコレクション参照を取得するヘルパー
/// 未ログイン状態で呼び出された場合は StateError を送出する
CollectionReference<Map<String, dynamic>> userCollection(String name) {
  final uid = currentUserId;
  if (uid == null || uid.isEmpty) {
    throw StateError('ログインしていないためコレクション($name)にアクセスできません');
  }
  return FirebaseFirestore.instance.collection('users').doc(uid).collection(name);
}

/// 未ログイン時に例外を投げず null を返すコレクション参照ヘルパー
CollectionReference<Map<String, dynamic>>? userCollectionOrNull(String name) {
  final uid = currentUserId;
  if (uid == null || uid.isEmpty) {
    return null;
  }
  return FirebaseFirestore.instance.collection('users').doc(uid).collection(name);
}

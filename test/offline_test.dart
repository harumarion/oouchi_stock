import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Firestore Settings のオフライン永続化設定値が有効になる', () {
    const settings = Settings(persistenceEnabled: true);
    expect(settings.persistenceEnabled, isTrue);
  });
}

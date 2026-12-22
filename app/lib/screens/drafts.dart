import 'dart:async';

import 'package:foreman_app/platform/phone/phone_storage.dart';

/// What Didi wrote and did not send, per conversation. It outlives the app.
class Drafts {
  const Drafts(this._storage);

  final PhoneStorage _storage;

  static String _key(String conversationId) => 'draft.$conversationId';

  String of(String conversationId) => _storage.read(_key(conversationId)) ?? '';

  void save(String conversationId, String text) => unawaited(
    _storage.write(_key(conversationId), text.isEmpty ? null : text),
  );
}

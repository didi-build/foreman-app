import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:foreman_app/workspace/live/account.dart';

@JS('JSON.parse')
external JSObject _parse(String json);

@JS('JSON.stringify')
external String _stringify(JSObject value);

@JS('navigator.credentials')
external _Credentials get _credentials;

extension type _Credentials(JSObject _) implements JSObject {
  external JSPromise<_Credential?> create(JSObject options);
  external JSPromise<_Credential?> get(JSObject options);
}

extension type _Credential(JSObject _) implements JSObject {
  external JSObject toJSON();
}

@JS('PublicKeyCredential')
extension type _PublicKeyCredential._(JSObject _) implements JSObject {
  external static JSObject parseCreationOptionsFromJSON(JSObject options);
  external static JSObject parseRequestOptionsFromJSON(JSObject options);
}

/// The browser's own passkeys (WebAuthn).
class BrowserPasskeys implements PasskeyDevice {
  const BrowserPasskeys._();

  /// Null in a browser that is too old for them.
  static BrowserPasskeys? ifSupported() {
    final type = globalContext['PublicKeyCredential'] as JSObject?;
    final isSupported = type?.has('parseCreationOptionsFromJSON') ?? false;
    return isSupported ? const BrowserPasskeys._() : null;
  }

  @override
  Future<String> get name async => 'Web browser';

  @override
  Future<String?> create(String options) => _answer(
    () => _credentials.create(
      _publicKey(
        _PublicKeyCredential.parseCreationOptionsFromJSON(_parse(options)),
      ),
    ),
  );

  @override
  Future<String?> use(String options) => _answer(
    () => _credentials.get(
      _publicKey(
        _PublicKeyCredential.parseRequestOptionsFromJSON(_parse(options)),
      ),
    ),
  );

  JSObject _publicKey(JSObject options) =>
      JSObject()..setProperty('publicKey'.toJS, options);

  Future<String?> _answer(JSPromise<_Credential?> Function() ask) async {
    try {
      final credential = await ask().toDart;
      return credential == null ? null : _stringify(credential.toJSON());
    } on Object catch (error) {
      // The browser says the same when Didi backs out and when there is no passkey.
      if (_nameOf(error) == 'NotAllowedError') return null;
      rethrow;
    }
  }

  static String? _nameOf(Object error) {
    final thrown = error as JSAny?;
    if (thrown == null || !thrown.isA<JSObject>()) return null;
    return ((thrown as JSObject)['name'] as JSString?)?.toDart;
  }
}

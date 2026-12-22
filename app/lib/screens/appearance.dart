import 'dart:async';

import 'package:foreman_app/platform/phone/phone_storage.dart';
import 'package:material_ui/material_ui.dart';

/// Light, dark or the phone's own setting. A choice of this phone, so it stays on it.
class Appearance extends ValueNotifier<ThemeMode> {
  Appearance(this._storage)
    : super(
        ThemeMode.values.asNameMap()[_storage.read(_key)] ?? ThemeMode.system,
      );

  static const _key = 'appearance';

  final PhoneStorage _storage;

  @override
  set value(ThemeMode mode) {
    super.value = mode;
    unawaited(_storage.write(_key, mode.name));
  }
}

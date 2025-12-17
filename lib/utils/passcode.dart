import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum PasscodeType { app, diary }

String getStorageKey(PasscodeType type) {
  switch (type) {
    case PasscodeType.diary:
      return 'diary_passcode';
    case PasscodeType.app:
    default:
      return 'app_passcode';
  }
}

Future<bool> hasDiaryPasscode() async {
  const secureStorage = FlutterSecureStorage();
  final passcode = await secureStorage.read(key: getStorageKey(PasscodeType.diary));
  print(passcode);
  return passcode != null && passcode.isNotEmpty;
}

Future<bool> hasAppPasscode() async {
  const storage = FlutterSecureStorage();
  String? passcode = await storage.read(key: 'app_passcode');
  return passcode != null && passcode.isNotEmpty;
}
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

late SharedPreferencesWithCache prefs;

const platform = MethodChannel("com.theripper.sftpshare/intent");
const _channel = MethodChannel('mime_icon');

Future<Image> mimeIcon(String? mimeType) async {
  final iconData = await _channel.invokeMethod<Uint8List>('get', mimeType ?? 'application/octet-stream');
  return Image.memory(iconData!);
}

const Set<String> _allowedPrefs = {
  'isPrefsInit',
  'sftpBasePath',
  'sftpHost',
  'sftpUsername',
  'sftpPort',
  'sftpTimeout',
  'sftpIsKeyAuth',
  'maxFilenameLength',
  "subdirOrganization",
  "catalogFile",
  "urlStoreType",
  "textStoreType",
  "overwriteFiles",
};

Future<bool> initPrefs() async {
  prefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(allowList: _allowedPrefs),
  );

  await _setPrefDefaults(prefs);
  await SecPrefs.init();

  return true;
}

Future<void> _setPrefDefaults(SharedPreferencesWithCache p) async {
  if (p.containsKey('isPrefsInit')) return;

  await prefs.setBool('isPrefsInit', true);
  await prefs.setInt('sftpPort', 22);
  await prefs.setInt('sftpTimeout', 4000);
  await prefs.setBool('sftpIsKeyAuth', false);
  await prefs.setInt('maxFilenameLength', 50);
  await prefs.setString('subdirOrganization', 'mime');
  await prefs.setString('catalogFile', 'htmlCatalog');
  await prefs.setString('urlStoreType', '.html');
  await prefs.setString('textStoreType', 'textAsMimeType');
  await prefs.setBool('overwriteFiles', false);
}

class SecPrefs {
  static final FlutterSecureStorage _secPrefs = FlutterSecureStorage(aOptions: _getAndroidOptions());
  static String? sftpPassword;
  static String? sftpPrivateKey;

  static AndroidOptions _getAndroidOptions() {
    return const AndroidOptions();
    // return const AndroidOptions(encryptedSharedPreferences: true);
  }

  static Future<void> init() async {
    sftpPassword = await _secPrefs.read(key: "sftpPassword");
    sftpPrivateKey = await _secPrefs.read(key: "sftpPrivateKey");
  }

  static Future<void> setSftpPassword(String? pw) async {
    await _secPrefs.write(key: "sftpPassword", value: pw);
    sftpPassword = pw;
  }

  static Future<void> setSftpPrivateKey(String? key) async {
    await _secPrefs.write(key: "sftpPrivateKey", value: key);
    sftpPrivateKey = key;
  }

  static Future<bool> containsKey(String key) async {
    return await _secPrefs.containsKey(key: key);
  }
}

Future<void> closeAfterDelay([int delay = 10]) async {
  if (delay == 0) {
    SystemNavigator.pop();
    return;
  }

  Future.delayed(Duration(seconds: delay), () async {
    SystemNavigator.pop();
  });
}

Future<void> clearCache() async {
  Directory tmp = await getTemporaryDirectory();
  List<FileSystemEntity> items = tmp.listSync(recursive: false);

  for (FileSystemEntity f in items) {
    f.deleteSync(recursive: true);
  }
}

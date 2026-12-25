import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:sftpshare/utils.dart';
import 'package:dartssh2/dartssh2.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:format/format.dart';

enum TransferState { waiting, processing, success, error }

enum TranferType { file, text, uri, directory, unknown }

final _rOneLine = RegExp(r'[\t]+|\r|\n|([\s]+)');

final String _catalogHtmlEnd = "</table></body></html>";

class TransferItem {
  final int _maxFileNameLength = prefs.getInt('maxFilenameLength') ?? 60;

  String displayName = "Unknown";
  String targetFileName = "Unknown";
  String targetRelPath = "Unknown";
  TranferType transferType = TranferType.unknown;
  TransferState state = TransferState.waiting;

  bool isError = false;

  final String? uri;
  final String? type;
  final String? fileName;
  String? mimeType;
  final int? fileSize;
  final bool? isDirectory;
  final String? subject;
  String? value;
  final String? callingApp;
  final String? intentType;
  String? urlShortcutType;
  List<TransferItem> children = <TransferItem>[];

  TransferItem._create({
    this.uri,
    this.type,
    this.fileName,
    this.mimeType,
    this.fileSize,
    this.isDirectory,
    this.subject,
    this.value,
    this.callingApp,
    this.intentType,
  }) {
    /*
    if (isDirectory != null && isDirectory!) {
      transferType = TranferType.directory;
      return;
    }
    if (type == "file") {
      initFile();
    } else if (type == "uri" || mimeType == "text/uri-list") {
      initUri();
    } else if (type == "text") {
      initText();
    } else {
      debugPrint("Unknow type $type");
      isError = true;
    }
    */
  }

  static Future<TransferItem> fromMap(Map<String, dynamic> map) async {
    TransferItem ti = TransferItem._create(
      type: map["type"],
      uri: map["uri"],
      fileName: map["fileName"],
      mimeType: map["mimeType"],
      fileSize: map["fileSize"],
      isDirectory: map["isDirectory"],
      subject: map["subject"],
      value: map["value"],
      callingApp: map["callingApp"],
      intentType: map["intentype"],
    );

    if (ti.isDirectory != null && ti.isDirectory!) {
      ti.transferType = TranferType.directory;
      ti.getChildren();
      return ti;
    }
    if (ti.type == "file") {
      ti.initFile();
    } else if (ti.type == "uri" || ti.mimeType == "text/uri-list") {
      await ti.initUri();
    } else if (ti.type == "text") {
      ti.initText();
    } else {
      debugPrint("Unknow type ${ti.type}");
      ti.isError = true;
    }

    return ti;
  }

  Future<void> getChildren() async {
    if (isDirectory != null && isDirectory!) {
      children = await FileHelper.listFilesInDirectory(uri!);
    }
  }

  void initFile() {
    transferType = TranferType.file;

    if (fileName != null) {
      displayName = fileName!;
      targetFileName = cleanFilename(fileName!);
    } else if (uri != null) {
      var ctx = p.Context(style: p.Style.url);
      displayName = ctx.basename(uri!);
      targetFileName = cleanFilename(displayName);
    }
    if (mimeType != null) {
      targetRelPath = mimeType!;
    }

    if (isDirectory!) {
      transferType = TranferType.directory;
    }
  }

  void initText() {
    transferType = TranferType.text;

    if (prefs.getString('textStoreType') == "textAsMimeType") {
      if (mimeType != null) {
        targetRelPath = mimeType!;
      } else {
        targetRelPath = "text/plain";
      }
    } else if (prefs.getString('textStoreType') == "textAsFolder") {
      targetRelPath = "SharedText";
    }

    if (prefs.getString('textStoreType') == "textAppend") {
      targetFileName = "SharedText.txt";
      targetRelPath = "";
      displayName = "${txtLimitMaxLength(value!)}...";
    } else {
      if (value != null) {
        displayName = targetFileName = p.setExtension(txtToFilename(value!), ".txt");
      } else {
        isError = true;
      }
    }
  }

  Future<void> initUri() async {
    transferType = TranferType.uri;
    urlShortcutType = prefs.getString('urlStoreType');

    if (subject != null) {
      displayName = targetFileName = p.setExtension(txtToFilename(subject!), urlShortcutType!);
    } else if (value != null) {
      displayName = targetFileName = p.setExtension(txtToFilename(value!), urlShortcutType!);
    } else {
      isError = true;
      return;
    }

    switch (urlShortcutType) {
      case ".html":
        value = formatWith(await rootBundle.loadString('assets/url_html_template.html'), named: {"URI": value});
      case ".url":
        value = formatWith(await rootBundle.loadString('assets/url_uri_template.html'), named: {"URI": value});
      default:
    }

    mimeType = targetRelPath = "text/uri-list";
  }

  String cleanFilename(String name) {
    return name.replaceAll(RegExp(r'[<>:"/\|?*,;~\s*]'), '');
  }

  String txtLimitMaxLength(String name) {
    return name.substring(0, name.length > _maxFileNameLength ? _maxFileNameLength : name.length);
  }

  String txtToFilename(String name) {
    String oneLine = name.replaceAll(_rOneLine, '');
    oneLine = txtLimitMaxLength(oneLine);

    return oneLine.replaceAll(RegExp(r'[<>:"/\|?*\.,;~\s*]'), '');
  }

  @override
  String toString() {
    return {
      "uri": uri,
      "type": type,
      "fileName": fileName,
      "mimeType": mimeType,
      "fileSize": fileSize,
      "isDirectory": isDirectory,
      "subject": subject,
      "value": value,
      "callingApp": callingApp,
      "intentType": intentType,
    }.toString();
  }
}

class FileHelper {
  /// Liest die Datei-Inhalte als Bytes aus der URI
  static Future<Uint8List?> readFileFromUri(String uri) async {
    try {
      final bytes = await platform.invokeMethod<Uint8List>('readFileBytes', {'uri': uri});
      return bytes;
    } catch (e) {
      debugPrint("Fehler beim Lesen: $e");
      rethrow;
    }
  }

  /// Kopiert Datei in App-Cache und gibt lokalen Pfad zurück
  static Future<File?> copyFileFromUri(String uri) async {
    try {
      final String? path = await platform.invokeMethod<String>('copyFileToCache', {'uri': uri});
      if (path == null) return null;
      return File(path);
    } catch (e) {
      debugPrint("Fehler beim Kopieren: $e");
      rethrow;
    }
  }

  static Future<List<TransferItem>> listFilesInDirectory(String directoryUri) async {
    try {
      //final List<dynamic> raw = await platform.invokeMethod('listFilesInDirectory', {'uri': directoryUri});
      final List<dynamic>? raw =
          await platform.invokeMethod('listFilesInDirectory', {'uri': directoryUri}) as List<dynamic>?;
      if (raw == null) return <TransferItem>[];

      // final List<TransferItem> items = raw.map((item) {
      //   final map = Map<String, dynamic>.from(item as Map);
      //   return TransferItem.fromMap(map);
      // }).toList();

      final List<TransferItem> items = <TransferItem>[];
      for (dynamic item in raw) {
        final map = Map<String, dynamic>.from(item as Map);
        items.add(await TransferItem.fromMap(map));
      }

      return items;
    } on PlatformException catch (e) {
      debugPrint("Fehler: ${e.code} - ${e.message}");
      rethrow;
    }
  }
}

class SftpHelper {
  final String _basePath;
  final String _host;
  final String _user;
  final String _password;
  final int _port;
  final int _timeout;
  final bool _isKeyAuth;
  final String _privateKey;
  SSHClient? _client;
  SftpClient? _sftp;
  final Function? _callback;

  SftpHelper({Function? callback})
    : _host = prefs.getString('sftpHost') ?? "",
      _user = prefs.getString('sftpUsername') ?? "",
      _password = SecPrefs.sftpPassword ?? "",
      _basePath = prefs.getString("sftpBasePath") ?? "",
      _port = prefs.getInt('sftpPort') ?? 22,
      _timeout = prefs.getInt('sftpTimeout') ?? 3000,
      _isKeyAuth = prefs.getBool("sftpIsKeyAuth") ?? false,
      _privateKey = SecPrefs.sftpPrivateKey ?? "",
      _callback = callback;

  void _notify(TransferItem file) {
    if (_callback != null) _callback(file);
  }

  Future<void> connect({
    String? argHost,
    int? argPort,
    String? argUsername,
    String? argPassword,
    int? argTimeout,
    bool? argIsKeyAuth,
    String? argPrivateKey,
  }) async {
    //debugPrint("Timeout: ${}");
    SSHSocket socket = await SSHSocket.connect(
      argHost ?? _host,
      argPort ?? _port,
      timeout: Duration(milliseconds: argTimeout ?? _timeout),
    );

    if (argIsKeyAuth ?? _isKeyAuth) {
      if ((argPassword ?? _password).isNotEmpty) {
        _client = SSHClient(
          socket,
          username: argUsername ?? _user,
          identities: [...SSHKeyPair.fromPem(argPrivateKey ?? _privateKey, argPassword ?? _password)],
        );
      } else {
        _client = SSHClient(
          socket,
          username: argUsername ?? _user,
          identities: [...SSHKeyPair.fromPem(argPrivateKey ?? _privateKey)],
        );
      }
    } else {
      _client = SSHClient(socket, username: argUsername ?? _user, onPasswordRequest: () => argPassword ?? _password);
    }

    if (isConnected) {
      _sftp = await _client!.sftp();
    }
  }

  SftpClient? get sftp => _sftp;

  bool get isConnected => (_client != null && !_client!.isClosed);

  Future<List<SftpName>> listdir(String path) async {
    return _sftp!.listdir(path);
  }

  Future<void> upload(List<TransferItem> files) async {
    for (final file in files) {
      try {
        if (file.isError || file.transferType == TranferType.unknown) {
          file.state = TransferState.error;
          _notify(file);
          continue;
        }

        String? realPath = await ensurePathExists(file);
        if (realPath == null) {
          file.state = TransferState.error;
          _notify(file);
          continue;
        }

        String? target = await secureFileName(realPath, file);
        if (target == null) {
          file.state = TransferState.error;
          _notify(file);
          continue;
        }

        file.state = TransferState.processing;
        _notify(file);

        final remoteFile = await _sftp!.open(target, mode: SftpFileOpenMode.create | SftpFileOpenMode.write);
        switch (file.transferType) {
          case TranferType.file:
            //await remoteFile.writeBytes(await FileHelper.readFileFromUri(file.uri!) as Uint8List);
            await copyFile(remoteFile, file);
          case TranferType.text:
            if (prefs.getString('textStoreType') == "textAppend") {
              SftpFileAttrs att = await remoteFile.stat();
              DateTime now = DateTime.now();
              String content =
                  "-----------------${DateFormat('yyyy-MM-dd kk:mm:ss').format(now)}-----------------\n${file.value}\n";
              await remoteFile.writeBytes(utf8.encode(content), offset: att.size ?? 0);
            } else {
              await remoteFile.writeBytes(utf8.encode(file.value!));
            }
          case TranferType.uri:
            await remoteFile.writeBytes(utf8.encode(file.value!));
          case TranferType.directory:
            if (file.children.isNotEmpty) {
              await upload(file.children);
            }
          default:
            file.state = TransferState.error;
            _notify(file);
            await remoteFile.close();
            continue;
        }
        await remoteFile.close();

        switch (prefs.getString('catalogFile')) {
          case "htmlCatalog":
            await writeCatalogHtml(file);
          case "csvCatalog":
            await writeCatalogCsv(file);
          default:
        }

        file.state = TransferState.success;
        _notify(file);
      } catch (e) {
        debugPrint(e.toString());
        file.state = TransferState.error;
        _notify(file);
      }
    }

    //close();
  }

  Future<void> writeCatalogCsv(TransferItem file) async {
    String sep = ",";
    List<String> data = [
      DateFormat('yyyy-MM-dd kk:mm:ss').format(DateTime.now()),
      p.join(_basePath, file.targetRelPath, file.targetFileName),
      file.mimeType ?? "null",
      file.subject ?? "null",
      file.callingApp ?? "null",
    ];
    debugPrint(data.toString());
    String csvLine = data.fold<String>("", (previousValue, element) {
      return element.contains(sep) ? '$previousValue"$element"$sep' : "$previousValue$element$sep";
    });
    debugPrint(csvLine);
    final catalogFile = await _sftp!.open(
      p.join(_basePath, "Catalog.csv"),
      mode: SftpFileOpenMode.create | SftpFileOpenMode.append | SftpFileOpenMode.write,
    );

    await catalogFile.writeBytes(utf8.encode("${csvLine.substring(0, csvLine.length - 1)}\n"));
    catalogFile.close();
  }

  Future<void> writeCatalogHtml(TransferItem file) async {
    int offset = 0;
    final catalogFile = await _sftp!.open(
      p.join(_basePath, "Catalog.html"),
      mode: SftpFileOpenMode.create | SftpFileOpenMode.write,
    );
    SftpFileAttrs att = await catalogFile.stat();

    String content =
        """
      <tr>
        <td>${DateFormat('yyyy-MM-dd kk:mm:ss').format(DateTime.now())}</td>
        <td><a href='${p.join(file.targetRelPath, file.targetFileName)}' target='_blank'>${p.join(_basePath, file.targetRelPath, file.targetFileName)}</a></td>
        <td>${file.mimeType}</td>
        <td>${file.subject}</td>
        <td>${file.callingApp}</td>
      </tr>
      $_catalogHtmlEnd
    """;

    if ((att.size ?? 0) == 0) {
      String htmlHead = await rootBundle.loadString('assets/catalog_html_head.html');
      content = "$htmlHead\n$content";
    } else {
      offset = att.size! - utf8.encode(_catalogHtmlEnd).length;
    }
    await catalogFile.writeBytes(utf8.encode(content), offset: offset);
    catalogFile.close();
  }

  Future<bool> copyFile(SftpFile remoteFile, TransferItem file) async {
    try {
      if (file.fileSize != null && file.fileSize! <= 1000000) {
        await remoteFile.writeBytes(await FileHelper.readFileFromUri(file.uri!) as Uint8List);
      } else {
        File? fp = await FileHelper.copyFileFromUri(file.uri!);
        await remoteFile.write(fp!.openRead().cast());
        await remoteFile.close();
        fp.deleteSync(recursive: false);
      }
      return true;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future<String?> secureFileName(String dirPath, TransferItem file /*String fileName, TranferType type*/) async {
    if ((prefs.getBool('overwriteFiles') ?? false) ||
        (file.transferType == TranferType.text && prefs.getString('textStoreType') == "textAppend")) {
      return p.join(dirPath, file.targetFileName);
    }

    try {
      await _sftp!.stat(p.join(dirPath, file.targetFileName));
    } on SftpError catch (_) {
      return p.join(dirPath, file.targetFileName);
    }

    String fileBasePath = p.join(dirPath, p.basenameWithoutExtension(file.targetFileName));
    String ext = p.extension(file.targetFileName);

    for (int count = 1; count < 1000; count++) {
      String testName = "$fileBasePath${count.toString().padLeft(3, '0')}$ext";
      try {
        await _sftp!.stat(testName);
      } on SftpError catch (_) {
        file.targetFileName = p.basename(testName);
        return testName;
      }
    }

    return null;
  }

  Future<String?> ensurePathExists(TransferItem file) async {
    String fullPath = "";

    switch (prefs.getString('subdirOrganization')) {
      case "mime":
        {
          List<String> parts = p.split(file.targetRelPath);
          fullPath = _basePath;
          SftpFileAttrs att;
          for (String part in parts) {
            fullPath = p.join(fullPath, part);
            try {
              att = await _sftp!.stat(fullPath);
              if (!att.isDirectory) return null;
            } on SftpError catch (_) {
              await _sftp!.mkdir(fullPath);
            } catch (_) {
              return null;
            }
          }
        }
        break;
      case "mime_flat":
        {
          SftpFileAttrs att;
          String relPath = file.targetRelPath.replaceAll("/", "_");
          fullPath = p.join(_basePath, relPath);
          try {
            att = await _sftp!.stat(fullPath);
            if (!att.isDirectory) {
              return null;
            } else {
              file.targetRelPath = relPath;
            }
          } on SftpError catch (_) {
            await _sftp!.mkdir(fullPath);
            file.targetRelPath = relPath;
          } catch (_) {
            return null;
          }
        }
        break;
      default:
        fullPath = _basePath;
    }

    return fullPath;
  }

  Future<void> close() async {
    if (isConnected) {
      try {
        await _client?.close();
        await _sftp?.close();
      } catch (_) {}
    }
  }
}

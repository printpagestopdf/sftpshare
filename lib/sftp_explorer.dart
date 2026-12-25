import 'package:material_ui/material_ui.dart';
import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';
import 'package:sftpshare/utils.dart';
import 'package:sftpshare/sftp_helper.dart';
import 'package:dartssh2/dartssh2.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mime/mime.dart';
import 'dart:convert';
import 'package:open_filex/open_filex.dart';
import 'l10n/app_localizations.dart';

class SftpEntity {
  final String path;
  final bool isDirectory;
  final String displayName;
  bool isText = false;
  bool isWinUrl = false;
  String? mimeType;

  SftpEntity({this.path = "/", this.isDirectory = true, String? displayName})
    : displayName = displayName ?? p.basename(path) {
    if (p.extension(path) == ".url") {
      isWinUrl = true;
      isText = true;
      mimeType = "text/plain";
      return;
    }

    mimeType = lookupMimeType(p.basename(path));
    if (mimeType == null) {
      mimeType = "application/octet-stream";
      return;
    }

    if (mimeType!.startsWith("text") && mimeType != "text/html") {
      isText = true;
    }
  }
}

class SftpExplorerProvider extends ChangeNotifier {
  bool isConnected = false;
  final SftpHelper sftp;
  final appImages = <String, Image>{};

  SftpExplorerProvider() : sftp = SftpHelper(), super() {
    //sftpConnect();
  }

  Widget appImage(String mimeType) {
    if (appImages.containsKey(mimeType)) return appImages[mimeType]!;
    mimeIcon(mimeType).then((image) {
      appImages[mimeType] = image;
      notifyListeners();
    });

    return Padding(
      padding: const EdgeInsetsGeometry.symmetric(horizontal: 16),
      // ignore: deprecated_member_use
      child: CircularProgressIndicator(),
    );
  }

  Future<bool> sftpConnect() async {
    await sftp.connect();
    isConnected = true;
    //notifyListeners();
    return true;
  }

  Future<void> sftpClose() async {
    if (isConnected) await sftp.close();
    isConnected = false;
  }
}

class FileExplorerWidget extends StatefulWidget {
  const FileExplorerWidget({super.key});

  @override
  State<FileExplorerWidget> createState() => _FileExplorerWidgetState();
}

class _FileExplorerWidgetState extends State<FileExplorerWidget> with WidgetsBindingObserver {
  final SftpExplorerProvider sftpProvider = SftpExplorerProvider();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await sftpProvider.sftpConnect();
      setState(() {});
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // beim Zurückkommen ggf. neu verbinden
      try {
        sftpProvider.sftpConnect();
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => sftpProvider,
      builder: (context, child) {
        return Provider.of<SftpExplorerProvider>(context).isConnected
            ? Padding(
                padding: EdgeInsetsGeometry.all(15),
                child: TreeView(
                  root: SftpEntity(
                    path: prefs.getString("sftpBasePath") ?? "/",
                    displayName: prefs.getString("sftpHost") ?? "Server",
                  ),
                ),
              )
            : const Scaffold(
                body: Center(child: CircularProgressIndicator()),
                backgroundColor: Colors.white,
              );
      },
    );
  }
}

class TreeView extends StatefulWidget {
  final SftpEntity root;

  const TreeView({super.key, required this.root});

  @override
  State<TreeView> createState() => _TreeViewState();
}

class _TreeViewState extends State<TreeView> {
  late SftpExplorerProvider explorerState;

  @override
  Widget build(BuildContext context) {
    explorerState = context.watch<SftpExplorerProvider>();
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: DirectoryNode(directory: widget.root, level: 0) /* SftpEntity(directory: widget.root, level: 0)*/,
        ),
      ],
    );
  }

  @override
  void dispose() {
    super.dispose();
    explorerState.sftp.close();
  }
}

class DirectoryNode extends StatefulWidget {
  final SftpEntity directory;
  final int level;

  const DirectoryNode({super.key, required this.directory, required this.level});

  @override
  State<DirectoryNode> createState() => _DirectoryNodeState();
}

class _DirectoryNodeState extends State<DirectoryNode> {
  bool _isExpanded = false;
  List<SftpEntity>? _children;
  bool _isLoading = false;

  Future<void> _loadChildren() async {
    if (_children != null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      String base = widget.directory.path;
      List<SftpName> content = await Provider.of<SftpExplorerProvider>(context, listen: false).sftp.listdir(base);

      final List<SftpEntity> entities = <SftpEntity>[];
      for (SftpName item in content) {
        if (item.filename == "." || item.filename == "..") continue;
        if (item.attr.isDirectory) {
          entities.add(SftpEntity(path: p.join(base, item.filename), isDirectory: true));
        } else if (item.attr.isFile) {
          entities.add(SftpEntity(path: p.join(base, item.filename), isDirectory: false));
        }
      }
      entities.sort((a, b) {
        // Ordner vor Dateien sortieren
        if (a.isDirectory && !b.isDirectory) return -1;
        if (!a.isDirectory && b.isDirectory) return 1;
        return path.basename(a.path).compareTo(path.basename(b.path));
      });

      setState(() {
        _children = entities;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _children = [];
        _isLoading = false;
      });
    }
  }

  Future<void> shareFile(String path) async {
    SftpFile sftpFile = await Provider.of<SftpExplorerProvider>(
      context,
      listen: false,
    ).sftp.sftp!.open(path, mode: SftpFileOpenMode.read);
    final content = await sftpFile.readBytes();
    Directory tmp = await getTemporaryDirectory();
    String localPath = p.join(tmp.path, p.basename(path));
    File f = File(localPath);
    f.writeAsBytesSync(content, flush: true);
    final params = ShareParams(files: [XFile(localPath)]);

    await SharePlus.instance.share(params);
    f.delete();
  }

  Future<void> openFile(SftpEntity item) async {
    SftpFile sftpFile = await Provider.of<SftpExplorerProvider>(
      context,
      listen: false,
    ).sftp.sftp!.open(item.path, mode: SftpFileOpenMode.read);
    final content = await sftpFile.readBytes();
    Directory tmp = await getTemporaryDirectory();
    String localPath = p.join(tmp.path, p.basename(item.path));
    File f = File(localPath);
    f.writeAsBytesSync(content, flush: true);

    OpenResult res = await OpenFilex.open(localPath);
    debugPrint(res.type.toString());
    if (res.type != ResultType.done) {
      f.delete();
    }
  }

  Future<void> shareText(SftpEntity item) async {
    SftpFile sftpFile = await Provider.of<SftpExplorerProvider>(
      context,
      listen: false,
    ).sftp.sftp!.open(item.path, mode: SftpFileOpenMode.read);
    final content = await sftpFile.readBytes();

    if (item.isWinUrl) {
      String strContent = utf8.decode(content);
      final regExp = RegExp(r'URL=(.*)$', multiLine: true);
      final match = regExp.firstMatch(strContent);
      if (match != null && match.groupCount == 1) {
        await SharePlus.instance.share(ShareParams(text: match[1]));
      }
    } else {
      await SharePlus.instance.share(ShareParams(text: utf8.decode(content)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      spacing: 8,
      children: [
        InkWell(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
              if (_isExpanded) {
                _loadChildren();
              }
            });
          },
          child: Padding(
            padding: EdgeInsets.only(left: widget.level * 24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Icon(
                  _isExpanded ? Icons.folder_open : Icons.folder,
                  color: const Color.fromARGB(255, 250, 215, 120) /* Theme.of(context).primaryColor */,
                  size: 30,
                ),
                // const SizedBox(width: 8),
                Text(widget.directory.displayName),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.only(left: 8.0),
                    child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
              ],
            ),
          ),
        ),
        if (_isExpanded && _children != null)
          ...(_children!.map((entity) {
            if (entity.isDirectory) {
              return DirectoryNode(directory: entity, level: widget.level + 1);
            } else {
              return Padding(
                padding: EdgeInsets.only(left: (widget.level + 1) * 24.0, top: 0, bottom: 0),
                child: LayoutBuilder(
                  builder: (context, constraints) => Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    spacing: 8,
                    children: [
                      InkWell(
                        onTap: () async {
                          if (entity.isText) {
                            final shareAsText = await showDialog<bool>(
                              context: context,
                              barrierDismissible: true, // user must tap button!
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  title: Text(AppLocalizations.of(context)!.share),
                                  titleTextStyle: TextStyle(fontSize: 14),
                                  content: SingleChildScrollView(
                                    child: ListBody(
                                      children: <Widget>[Text(AppLocalizations.of(context)!.askHowToShare)],
                                    ),
                                  ),
                                  actions: <Widget>[
                                    OutlinedButton(
                                      child: Text(AppLocalizations.of(context)!.hintShareAsText),
                                      onPressed: () {
                                        Navigator.of(context).pop(true);
                                      },
                                    ),
                                    OutlinedButton(
                                      child: Text(AppLocalizations.of(context)!.hintShareAsFile),
                                      onPressed: () {
                                        Navigator.of(context).pop(false);
                                      },
                                    ),
                                  ],
                                );
                              },
                            );
                            if (shareAsText == null) return;
                            if (shareAsText) {
                              await shareText(entity);
                              return;
                            }
                          }
                          shareFile(entity.path);
                        },
                        child: Icon(Icons.share),
                      ),
                      InkWell(
                        onTap: () async {
                          await openFile(entity);
                        },
                        child: Tooltip(
                          message: AppLocalizations.of(context)!.hintOpenInApp,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              border: BoxBorder.all(color: const Color.fromARGB(78, 158, 158, 158), width: 2),
                              // color: const Color.fromARGB(78, 158, 158, 158),
                            ),
                            padding: EdgeInsets.symmetric(horizontal: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              spacing: 8,
                              children: [
                                SizedBox(
                                  width: 24,
                                  child: Provider.of<SftpExplorerProvider>(
                                    context,
                                    listen: true,
                                  ).appImage(entity.mimeType!),
                                ),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: constraints.maxWidth - (widget.level + 1) * 24.0 - 72,
                                  ),
                                  child: Text(
                                    entity.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: false,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
          }).toList()),
      ],
      // ),
    );
  }
}

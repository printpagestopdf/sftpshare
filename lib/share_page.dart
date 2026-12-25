import 'package:sftpshare/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sftpshare/sftp_helper.dart';
import 'l10n/app_localizations.dart';

class InitialShares extends ChangeNotifier {
  String? connectionError;

  final List<TransferItem> sharedFiles = <TransferItem>[];

  InitialShares();

  void initShareListener() {
    platform.setMethodCallHandler((call) async {
      if (call.method == "onIntent") {
        final List<dynamic>? receivedList = call.arguments as List<dynamic>?;

        if (receivedList == null) return;

        for (dynamic item in receivedList) {
          final map = Map<String, dynamic>.from(item as Map);
          try {
            sharedFiles.add(await TransferItem.fromMap(map));
          } catch (e) {
            debugPrint(e.toString());
          }
        }

        if (hasListeners) {
          notifyListeners();
          await _sftpUpload();
        }
      }
    });
  }

  @override
  void addListener(VoidCallback listener) async {
    super.addListener(listener);

    if (sharedFiles.isNotEmpty) {
      notifyListeners();
      await _sftpUpload();
    }
  }

  Future<void> _sftpUpload() async {
    if (sharedFiles.isEmpty) return;

    SftpHelper sftp = SftpHelper(callback: onUploadEvent);
    try {
      await sftp.connect();
      await sftp.upload(sharedFiles);
    } catch (err) {
      connectionError = err.toString();
      notifyListeners();
    } finally {
      await sftp.close();
    }
  }

  void onUploadEvent(TransferItem file) {
    notifyListeners();
  }
}

class SharePage extends StatefulWidget {
  const SharePage({super.key});

  @override
  State<SharePage> createState() => _SharePageState();
}

class _SharePageState extends State<SharePage> {
  //const SharePage({super.key});

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<InitialShares>();
    return PopScope(
      canPop: false, // verhindert Back Navigation
      onPopInvokedWithResult: (didPop, result) {},
      child: Scaffold(
        backgroundColor: Colors.transparent, // WICHTIG für Dialog-Theme
        body: Center(
          child: TapRegion(
            onTapInside: (tap) {
              closeAfterDelay(0);
            },
            onTapOutside: (tap) {
              closeAfterDelay(0);
            },
            child: AlertDialog(
              backgroundColor: Colors.white,
              title: Text(AppLocalizations.of(context)!.share),
              content: SingleChildScrollView(
                child: appState.connectionError != null
                    ? ListBody(
                        children: <Widget>[
                          Icon(Icons.error, color: Colors.red, size: 48),
                          Text(
                            AppLocalizations.of(context)!.errorConnectingServer,
                            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          Divider(thickness: 8, indent: 8, endIndent: 8, color: Colors.black),
                          Text(appState.connectionError!),
                        ],
                      )
                    : ListBody(
                        children: <Widget>[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            spacing: 10,
                            children: [
                              Icon(Icons.cloud_upload, color: Theme.of(context).primaryColor), // Colors.blue),
                              Text(
                                "${AppLocalizations.of(context)!.titleTransfering}:",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          if (appState.sharedFiles.isNotEmpty)
                            ...appState.sharedFiles.map(
                              (TransferItem f) => Row(
                                children: [
                                  switch (f.state) {
                                    TransferState.processing => CircularProgressIndicator(
                                      constraints: BoxConstraints.tight(Size(16, 16)),
                                      padding: EdgeInsets.only(right: 12),
                                    ),
                                    TransferState.success => Padding(
                                      padding: EdgeInsetsGeometry.only(right: 12),
                                      child: Icon(Icons.check, color: Colors.green),
                                    ),
                                    TransferState.waiting => Padding(
                                      padding: EdgeInsetsGeometry.only(right: 12),
                                      child: Icon(Icons.queue_outlined, color: Colors.lightBlue),
                                    ),
                                    TransferState.error => Padding(
                                      padding: EdgeInsetsGeometry.only(right: 12),
                                      child: Icon(Icons.error_outline, color: Colors.redAccent),
                                    ),
                                  },
                                  Flexible(child: Text(f.displayName)),
                                ],
                              ),
                            ),
                          if (appState.sharedFiles.isEmpty) Center(child: CircularProgressIndicator()),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

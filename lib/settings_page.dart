import 'dart:convert';
import 'package:sftpshare/sftp_explorer.dart';
import 'package:sftpshare/utils.dart';
import 'package:sftpshare/sftp_helper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'l10n/app_localizations.dart';
import 'package:file_picker/file_picker.dart';

final _remoteFormKey = GlobalKey<FormBuilderState>();
final _settingsFormKey = GlobalKey<FormBuilderState>();
const int _mobileWidth = 900;

DropdownMenuItem<String> _dropDownItemHint(String value, String text, String hint) {
  return DropdownMenuItem<String>(
    value: value,
    child: Text.rich(
      TextSpan(
        text: "$text\n",
        children: [
          TextSpan(
            text: "( $hint )",
            style: TextStyle(fontStyle: FontStyle.italic, fontSize: 10),
          ),
        ],
      ),
    ),
  );
}

class SettingsPageProvider extends ChangeNotifier {
  bool isKeyAuth = false;
  bool isPassordObscured = true;
  bool isPrefsInitialized = false;

  SettingsPageProvider() : super() {
    //isKeyAuth = prefs.getBool('sftpIsKeyAuth') ?? false;
  }

  void setPrefsInitialized() {
    isPrefsInitialized = true;
    isKeyAuth = prefs.getBool('sftpIsKeyAuth') ?? false;
    notifyListeners();
  }

  void setKeyAuth(bool isKey) {
    isKeyAuth = isKey;
    notifyListeners();
  }

  void toglePasswordObscured() {
    isPassordObscured = !isPassordObscured;
    notifyListeners();
  }

  void notify() {
    notifyListeners();
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  //const SettingsPage({super.key});

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final settingsPageState = context.watch<SettingsPageProvider>();

    return PopScope(
      canPop: false, // verhindert Back Navigation
      onPopInvokedWithResult: (didPop, result) {},
      child: settingsPageState.isPrefsInitialized
          ? FlutterEasyLoading(
              child: DefaultTabController(
                length: 3,
                child: Scaffold(
                  appBar: AppBar(
                    automaticallyImplyLeading: false,
                    bottom: TabBar(
                      tabs: [
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: 10,
                            children: [Icon(Icons.settings_remote), Text(AppLocalizations.of(context)!.remoteTabTitle)],
                          ),
                        ),
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: 10,
                            children: [Icon(Icons.settings), Text(AppLocalizations.of(context)!.settingsTabTitle)],
                          ),
                        ),
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: 10,
                            // children: [Icon(Icons.share), Text(AppLocalizations.of(context)!.share)],
                            children: [Icon(Icons.folder_open), Text("Browse")],
                          ),
                        ),
                      ],
                    ),

                    title: const Text("Sftp universal Sharing"),
                  ),

                  body: SafeArea(
                    minimum: EdgeInsets.symmetric(horizontal: 5),

                    child: TabBarView(children: [remoteTab(), settingsTab(), FileExplorerWidget()]),
                    // ),
                  ),
                ),
              ),
            )
          : const Scaffold(
              body: Center(child: CircularProgressIndicator()),
              backgroundColor: Colors.white,
            ),
    );
  }

  Widget remoteTab() {
    double fieldWidth = MediaQuery.of(context).size.width > _mobileWidth
        ? MediaQuery.of(context).size.width * 0.5 - 55
        : MediaQuery.of(context).size.width - 40;
    //context.loaderOverlay.show();
    final settingsPageState = context.watch<SettingsPageProvider>();
    return FormBuilder(
      key: _remoteFormKey,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsetsGeometry.only(left: 15, top: 5, bottom: 5),
              child: Text(
                AppLocalizations.of(context)!.labelServer,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, decoration: TextDecoration.underline),
              ),
            ),
            Card(
              child: Padding(
                padding: EdgeInsetsGeometry.all(15),
                child: Wrap(
                  alignment: WrapAlignment.start,
                  crossAxisAlignment: WrapCrossAlignment.start,
                  spacing: 20,
                  runSpacing: 20,
                  runAlignment: WrapAlignment.start,
                  children: [
                    SizedBox(
                      width: fieldWidth,
                      child: FormBuilderTextField(
                        decoration: InputDecoration(labelText: AppLocalizations.of(context)!.hostName),
                        name: 'sftpHost',
                        initialValue: prefs.getString('sftpHost'),
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: FormBuilderTextField(
                        maxLength: 12,
                        decoration: InputDecoration(labelText: AppLocalizations.of(context)!.port, counterText: ""),
                        name: 'sftpPort',
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        keyboardType: TextInputType.number,
                        initialValue: prefs.getInt('sftpPort') == null ? "22" : prefs.getInt('sftpPort').toString(),
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: FormBuilderTextField(
                        maxLength: 12,
                        decoration: InputDecoration(labelText: AppLocalizations.of(context)!.timeout, counterText: ""),
                        name: 'sftpTimeout',
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        keyboardType: TextInputType.number,
                        initialValue: prefs.getInt('sftpTimeout') == null
                            ? "3000"
                            : prefs.getInt('sftpTimeout').toString(),
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: FormBuilderTextField(
                        decoration: InputDecoration(labelText: AppLocalizations.of(context)!.basePath),
                        name: 'sftpBasePath',
                        initialValue: prefs.getString('sftpBasePath'),
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: FormBuilderTextField(
                        decoration: InputDecoration(labelText: AppLocalizations.of(context)!.username),
                        name: 'sftpUsername',
                        initialValue: prefs.getString('sftpUsername'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsetsGeometry.only(left: 15, top: 5, bottom: 5),
              child: Text(
                AppLocalizations.of(context)!.labelAuthentication,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, decoration: TextDecoration.underline),
              ),
            ),
            Card(
              child: Padding(
                padding: EdgeInsetsGeometry.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: fieldWidth,
                      child: FormBuilderTextField(
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.password,
                          suffix: IconButton(
                            icon: settingsPageState.isPassordObscured
                                ? Icon(Icons.visibility)
                                : Icon(Icons.visibility_off),
                            onPressed: () {
                              settingsPageState.toglePasswordObscured();
                            },
                          ),
                        ),
                        name: 'sftpPassword',
                        obscureText: settingsPageState.isPassordObscured,
                        initialValue: SecPrefs.sftpPassword,
                      ),
                    ),
                    FormBuilderCheckbox(
                      name: 'sftpIsKeyAuth',
                      title: Text(
                        AppLocalizations.of(context)!.labelSwitchKeyAuth,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      initialValue: settingsPageState.isKeyAuth,
                      onChanged: (v) => settingsPageState.setKeyAuth(v ?? false),
                    ),

                    if (settingsPageState.isKeyAuth)
                      ListBody(
                        children: [
                          Text(
                            AppLocalizations.of(context)!.hintKeyPassword,
                            style: TextStyle(fontStyle: FontStyle.italic),
                          ),
                          //Divider(thickness: 3),
                          /*SizedBox(
                            width: fieldWidth,
                            child: */
                          FormBuilderTextField(
                            maxLines: null,
                            minLines: null,
                            textAlignVertical: TextAlignVertical.top,
                            keyboardType: TextInputType.multiline,
                            onTap: () => _remoteFormKey.currentState?.fields['sftpPrivateKey']?.validate(),
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)!.labelKey,

                              suffixIcon: IconButton(
                                icon: Icon(Icons.upload_file, color: Theme.of(context).primaryColor),
                                onPressed: () async {
                                  PlatformFile? file = await FilePicker.pickFile(type: FileType.any);
                                  if (file == null) return;
                                  try {
                                    _remoteFormKey.currentState?.fields['sftpPrivateKey']?.validate();
                                    _remoteFormKey.currentState!.fields['sftpPrivateKey']!.didChange(
                                      utf8.decode(await file.readAsBytes()),
                                    );
                                  } catch (e) {
                                    _remoteFormKey.currentState?.fields['sftpPrivateKey']?.invalidate(e.toString());
                                  }
                                },

                                // FilePicker.platform
                                //     .pickFiles(type: FileType.any, allowMultiple: false, withData: true)
                                //     .then((FilePickerResult? res) {
                                //       if (res == null) return;
                                //       try {
                                //         if (res.files.isNotEmpty) {
                                //           _remoteFormKey.currentState?.fields['sftpPrivateKey']?.validate();
                                //           _remoteFormKey.currentState!.fields['sftpPrivateKey']!.didChange(
                                //             utf8.decode(res.files[0].bytes!),
                                //           );
                                //         }
                                //       } catch (e) {
                                //         _remoteFormKey.currentState?.fields['sftpPrivateKey']?.invalidate(
                                //           e.toString(),
                                //         );
                                //       }
                                //     });
                                // },
                              ),
                            ),
                            name: 'sftpPrivateKey',

                            initialValue: SecPrefs.sftpPrivateKey,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsetsGeometry.only(left: 10, right: 10, top: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MaterialButton(
                    color: Theme.of(context).colorScheme.primary,
                    onPressed: () async {
                      _remoteFormKey.currentState?.validate();
                      await Future.wait([
                        prefs.setString("sftpHost", _remoteFormKey.currentState?.instantValue["sftpHost"]),
                        prefs.setString("sftpUsername", _remoteFormKey.currentState?.instantValue["sftpUsername"]),
                        //prefs.setString("sftpPassword", _remoteFormKey.currentState?.instantValue["sftpPassword"]),
                        SecPrefs.setSftpPassword(_remoteFormKey.currentState?.instantValue["sftpPassword"]),
                        SecPrefs.setSftpPrivateKey(_remoteFormKey.currentState?.instantValue["sftpPrivateKey"]),
                        prefs.setString("sftpBasePath", _remoteFormKey.currentState?.instantValue["sftpBasePath"]),
                        prefs.setInt("sftpPort", int.parse(_remoteFormKey.currentState?.instantValue["sftpPort"])),
                        prefs.setInt(
                          "sftpTimeout",
                          int.parse(_remoteFormKey.currentState?.instantValue["sftpTimeout"]),
                        ),
                        prefs.setBool("sftpIsKeyAuth", (_remoteFormKey.currentState?.instantValue["sftpIsKeyAuth"])),
                        // prefs.setString("sftpPrivateKey", _remoteFormKey.currentState?.instantValue["sftpPrivateKey"]),
                      ]);

                      if (mounted) {
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                Icon(Icons.check, color: Colors.lightGreenAccent),
                                Padding(padding: EdgeInsetsGeometry.only(right: 5)),
                                Text(
                                  AppLocalizations.of(context)!.savedSuccessfully,
                                  style: TextStyle(color: Colors.lightGreenAccent),
                                ),
                              ],
                            ),
                            showCloseIcon: true,
                            duration: Duration(seconds: 3),
                          ),
                        );
                      }
                    },
                    child: Text(AppLocalizations.of(context)!.save),
                  ),
                  MaterialButton(
                    color: Theme.of(context).colorScheme.tertiary,
                    onPressed: () async {
                      EasyLoading.show();
                      settingsPageState.notify();
                      if (!(_remoteFormKey.currentState?.validate() ?? false)) return;
                      SftpHelper sftp = SftpHelper();
                      try {
                        await sftp.connect(
                          argHost: _remoteFormKey.currentState?.instantValue["sftpHost"],
                          argPort: int.parse(_remoteFormKey.currentState?.instantValue["sftpPort"]),
                          argUsername: _remoteFormKey.currentState?.instantValue["sftpUsername"],
                          argPassword: _remoteFormKey.currentState?.instantValue["sftpPassword"],
                          argTimeout: int.parse(_remoteFormKey.currentState?.instantValue["sftpTimeout"]),
                          argIsKeyAuth: _remoteFormKey.currentState?.instantValue["sftpIsKeyAuth"],
                          argPrivateKey: _remoteFormKey.currentState?.instantValue["sftpPrivateKey"],
                        );

                        await sftp.close();
                        if (mounted) {
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  Icon(Icons.check, color: Colors.lightGreenAccent),
                                  Padding(padding: EdgeInsetsGeometry.only(right: 5)),
                                  Text(
                                    AppLocalizations.of(context)!.connectSuccessfully,
                                    style: TextStyle(color: Colors.lightGreenAccent),
                                  ),
                                ],
                              ),
                              showCloseIcon: true,
                              duration: Duration(seconds: 3),
                            ),
                          );
                        }
                      } catch (err) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  Icon(Icons.dangerous, color: Colors.redAccent),
                                  Padding(padding: EdgeInsetsGeometry.only(right: 5)),
                                  Text(
                                    "${AppLocalizations.of(context)!.connectionFailed}: ${err.toString()}",
                                    style: TextStyle(color: Colors.redAccent),
                                  ),
                                ],
                              ),
                              showCloseIcon: true,
                              duration: Duration(days: 365),
                            ),
                          );
                        }
                      } finally {
                        EasyLoading.dismiss();
                      }
                    },
                    child: Text(AppLocalizations.of(context)!.testConnection),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget settingsTab() {
    double fieldWidth = MediaQuery.of(context).size.width > _mobileWidth
        ? MediaQuery.of(context).size.width * 0.5 - 55
        : MediaQuery.of(context).size.width - 40;

    return FormBuilder(
      key: _settingsFormKey,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsetsGeometry.only(left: 15, top: 5, bottom: 5),
              child: Text(
                AppLocalizations.of(context)!.titleMainShelf,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, decoration: TextDecoration.underline),
              ),
            ),
            Card(
              child: Padding(
                padding: EdgeInsetsGeometry.all(15),
                child: Wrap(
                  alignment: WrapAlignment.start,
                  crossAxisAlignment: WrapCrossAlignment.start,
                  spacing: 20,
                  runSpacing: 20,
                  runAlignment: WrapAlignment.start,
                  children: [
                    SizedBox(
                      width: fieldWidth,
                      child: FormBuilderDropdown<String>(
                        decoration: InputDecoration(labelText: AppLocalizations.of(context)!.labelShelfOrganization),
                        name: 'subdirOrganization',

                        initialValue: prefs.getString('subdirOrganization') ?? "mime",
                        items: [
                          _dropDownItemHint(
                            "plain",
                            AppLocalizations.of(context)!.itemTextShelfPlain,
                            AppLocalizations.of(context)!.itemHintShelfPlain,
                          ),
                          _dropDownItemHint(
                            "mime",
                            AppLocalizations.of(context)!.itemTextShelfByMime,
                            AppLocalizations.of(context)!.itemHintShelfByMime,
                          ),
                          _dropDownItemHint(
                            "mime_flat",
                            AppLocalizations.of(context)!.itemTextShelfByMimeFlat,
                            AppLocalizations.of(context)!.itemHintShelfByMimeFlat,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: FormBuilderCheckbox(
                        name: 'overwriteFiles',
                        title: Text(
                          AppLocalizations.of(context)!.labelOverwriteFiles,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          AppLocalizations.of(context)!.hintOverwriteFiles,
                          style: TextStyle(fontStyle: FontStyle.italic, fontSize: 10),
                        ),

                        initialValue: prefs.getBool('overwriteFiles') ?? false,
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: FormBuilderDropdown<String>(
                        decoration: InputDecoration(labelText: AppLocalizations.of(context)!.labelCatalog),
                        name: 'catalogFile',
                        initialValue: prefs.getString('catalogFile') ?? "noCatalog",
                        items: [
                          _dropDownItemHint(
                            "noCatalog",
                            AppLocalizations.of(context)!.itemTextCatalogNone,
                            AppLocalizations.of(context)!.itemHintCatalogNone,
                          ),
                          _dropDownItemHint(
                            "htmlCatalog",
                            AppLocalizations.of(context)!.itemTextCatalogHtml,
                            AppLocalizations.of(context)!.itemHintCatalogHtml,
                          ),
                          _dropDownItemHint(
                            "csvCatalog",
                            AppLocalizations.of(context)!.itemTextCatalogCsv,
                            AppLocalizations.of(context)!.itemHintCatalogCsv,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: FormBuilderTextField(
                        maxLength: 12,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.labelMaxFilenameLength,
                          counterText: "",
                        ),
                        name: 'maxFilenameLength',
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        keyboardType: TextInputType.number,
                        initialValue: prefs.getInt('maxFilenameLength') == null
                            ? "60"
                            : prefs.getInt('maxFilenameLength').toString(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsetsGeometry.only(left: 15, top: 5, bottom: 5),
              child: Text(
                AppLocalizations.of(context)!.titleMainText,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, decoration: TextDecoration.underline),
              ),
            ),
            Card(
              child: Padding(
                padding: EdgeInsetsGeometry.all(15),
                child: Wrap(
                  alignment: WrapAlignment.start,
                  crossAxisAlignment: WrapCrossAlignment.start,
                  spacing: 20,
                  runSpacing: 20,
                  runAlignment: WrapAlignment.start,
                  children: [
                    SizedBox(
                      width: fieldWidth,
                      child: FormBuilderDropdown<String>(
                        decoration: InputDecoration(labelText: AppLocalizations.of(context)!.labelTextStoreAs),
                        name: 'textStoreType',
                        initialValue: prefs.getString('textStoreType') ?? "textAsMimeType",
                        items: [
                          _dropDownItemHint(
                            "textAppend",
                            AppLocalizations.of(context)!.itemTextAppendTo,
                            AppLocalizations.of(context)!.itemHintAppendTo,
                          ),
                          _dropDownItemHint(
                            "textAsMimeType",
                            AppLocalizations.of(context)!.itemTextMimeType,
                            AppLocalizations.of(context)!.itemHintMimeType,
                          ),
                          _dropDownItemHint(
                            "textAsFolder",
                            AppLocalizations.of(context)!.itemTextToFolder,
                            AppLocalizations.of(context)!.itemHintToFolder,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: fieldWidth),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsetsGeometry.only(left: 15, top: 5, bottom: 5),
              child: Text(
                AppLocalizations.of(context)!.titleMainUrl,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, decoration: TextDecoration.underline),
              ),
            ),
            Card(
              child: Padding(
                padding: EdgeInsetsGeometry.all(15),
                child: Wrap(
                  alignment: WrapAlignment.start,
                  crossAxisAlignment: WrapCrossAlignment.start,
                  spacing: 20,
                  runSpacing: 20,
                  runAlignment: WrapAlignment.start,
                  children: [
                    SizedBox(
                      width: fieldWidth,
                      child: FormBuilderDropdown<String>(
                        decoration: InputDecoration(labelText: AppLocalizations.of(context)!.labelUrlStoreAs),
                        name: 'urlStoreType',
                        initialValue: prefs.getString('urlStoreType') ?? "urlHtmlForward",
                        items: [
                          _dropDownItemHint(
                            ".url", //"urlWindowsLink",
                            AppLocalizations.of(context)!.itemUrlWindowsLink,
                            AppLocalizations.of(context)!.itemHintUrlWindowsLink,
                          ),
                          _dropDownItemHint(
                            ".html", //"urlHtmlForward",
                            AppLocalizations.of(context)!.itemTextUrlHtmlForward,
                            AppLocalizations.of(context)!.itemHintUrlHtmlForward,
                          ),
                          _dropDownItemHint(
                            ".txt", //"urlFile",
                            AppLocalizations.of(context)!.itemTextUrlFile,
                            AppLocalizations.of(context)!.itemHintUrlFile,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: fieldWidth),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsetsGeometry.only(left: 10, right: 10, top: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MaterialButton(
                    color: Theme.of(context).colorScheme.primary,
                    onPressed: () async {
                      _settingsFormKey.currentState?.validate();
                      await Future.wait([
                        prefs.setString(
                          "subdirOrganization",
                          _settingsFormKey.currentState?.instantValue["subdirOrganization"],
                        ),
                        prefs.setString("catalogFile", _settingsFormKey.currentState?.instantValue["catalogFile"]),
                        prefs.setString("urlStoreType", _settingsFormKey.currentState?.instantValue["urlStoreType"]),
                        prefs.setString("textStoreType", _settingsFormKey.currentState?.instantValue["textStoreType"]),
                        prefs.setInt(
                          "maxFilenameLength",
                          int.parse(_settingsFormKey.currentState?.instantValue["maxFilenameLength"]),
                        ),
                        prefs.setBool(
                          "overwriteFiles",
                          (_settingsFormKey.currentState?.instantValue["overwriteFiles"]),
                        ),
                      ]);

                      if (mounted) {
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                Icon(Icons.check, color: Colors.lightGreenAccent),
                                Padding(padding: EdgeInsetsGeometry.only(right: 5)),
                                Text(
                                  AppLocalizations.of(context)!.savedSuccessfully,
                                  style: TextStyle(color: Colors.lightGreenAccent),
                                ),
                              ],
                            ),
                            showCloseIcon: true,
                            duration: Duration(seconds: 3),
                          ),
                        );
                      }
                    },
                    child: Text(AppLocalizations.of(context)!.save),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

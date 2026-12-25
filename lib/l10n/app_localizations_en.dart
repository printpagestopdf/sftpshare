// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get save => 'Save';

  @override
  String get testConnection => 'Test connection';

  @override
  String get hostName => 'Hostname / IP';

  @override
  String get port => 'Port';

  @override
  String get timeout => 'Timeout (ms)';

  @override
  String get basePath => 'Base path';

  @override
  String get username => 'Loginname';

  @override
  String get password => 'Password';

  @override
  String get savedSuccessfully => 'Saved successfully';

  @override
  String get connectSuccessfully => 'connected successfully';

  @override
  String get connectionFailed => 'Connection failed';

  @override
  String get remoteTabTitle => 'Remote';

  @override
  String get settingsTabTitle => 'Settings';

  @override
  String get errorConnectingServer => 'Error connecting Server';

  @override
  String get nothingShared => 'Did not receive anything';

  @override
  String get labelSwitchPasswordAuth => 'Password authentication';

  @override
  String get labelSwitchKeyAuth => 'Use private key';

  @override
  String get labelServer => 'SFTP Server';

  @override
  String get labelAuthentication => 'Authentication';

  @override
  String get labelKey => 'Private Key';

  @override
  String get hintKeyPassword =>
      'if key is used, password is valid for key (leave empty if key is not protected)';

  @override
  String get titleMainShelf => 'Shelf (Files)';

  @override
  String get labelShelfOrganization => 'Shelf organization';

  @override
  String get itemTextShelfPlain => 'Plain';

  @override
  String get itemHintShelfPlain => 'All files are in the same (base) directory';

  @override
  String get itemTextShelfByMime => 'Subdirectories by Mime Type';

  @override
  String get itemHintShelfByMime =>
      'Files are in subdirectories by Mime Type (e.g. text/plain)';

  @override
  String get itemTextShelfByMimeFlat => 'Subdirectories by Mime Type (Flat)';

  @override
  String get itemHintShelfByMimeFlat =>
      'Files are in subdirectories one level by Mime Type (e.g. text_plain)';

  @override
  String get labelOverwriteFiles => 'Overwrite Files';

  @override
  String get hintOverwriteFiles =>
      'If not selected, duplicate file names will be numbered consecutively';

  @override
  String get labelCatalog => 'Catalog File';

  @override
  String get itemTextCatalogNone => 'No Catalog File';

  @override
  String get itemHintCatalogNone => 'Not maintainig Catalog File';

  @override
  String get itemTextCatalogHtml => 'HTML Catalog File';

  @override
  String get itemHintCatalogHtml => 'Catalog File in HTML format';

  @override
  String get itemTextCatalogCsv => 'CSV Catalog File';

  @override
  String get itemHintCatalogCsv => 'Catalog File in CSV format';

  @override
  String get labelMaxFilenameLength => 'Max. Filename length';

  @override
  String get titleMainText => 'Shared Text';

  @override
  String get labelTextStoreAs => 'Save text as';

  @override
  String get itemTextAppendTo => 'Append to single File';

  @override
  String get itemHintAppendTo => 'Appends it to File \'SharedText.txt\'';

  @override
  String get itemTextMimeType => 'File in Mime Type Folder';

  @override
  String get itemHintMimeType =>
      'Saves it as File in Mime Type Folder (text/plain)';

  @override
  String get itemTextToFolder => 'File in separate Folder';

  @override
  String get itemHintToFolder => 'Saves it as File in Folder (SharedText)';

  @override
  String get titleMainUrl => 'Shared Url';

  @override
  String get labelUrlStoreAs => 'Save Url as';

  @override
  String get itemUrlWindowsLink => 'Windows Url Link File';

  @override
  String get itemHintUrlWindowsLink => 'Saves as Windows Url link file';

  @override
  String get itemTextUrlHtmlForward => 'HTML forwarding file';

  @override
  String get itemHintUrlHtmlForward =>
      'Saves it as .html file that forwards to target';

  @override
  String get itemTextUrlFile => 'Url in Textfile';

  @override
  String get itemHintUrlFile => 'Saves the Url in plain Textfile';

  @override
  String get titleTransfering => 'Transfering';

  @override
  String get hintOpenInApp => 'Open in external App';

  @override
  String get hintShareAsFile => 'Share as File';

  @override
  String get hintShareAsText => 'Share as Text';

  @override
  String get askHowToShare => 'How should the text be shared';

  @override
  String get share => 'Sharing';
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @testConnection.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get testConnection;

  /// No description provided for @hostName.
  ///
  /// In en, this message translates to:
  /// **'Hostname / IP'**
  String get hostName;

  /// No description provided for @port.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get port;

  /// No description provided for @timeout.
  ///
  /// In en, this message translates to:
  /// **'Timeout (ms)'**
  String get timeout;

  /// No description provided for @basePath.
  ///
  /// In en, this message translates to:
  /// **'Base path'**
  String get basePath;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Loginname'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @savedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Saved successfully'**
  String get savedSuccessfully;

  /// No description provided for @connectSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'connected successfully'**
  String get connectSuccessfully;

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get connectionFailed;

  /// No description provided for @remoteTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get remoteTabTitle;

  /// No description provided for @settingsTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTabTitle;

  /// No description provided for @errorConnectingServer.
  ///
  /// In en, this message translates to:
  /// **'Error connecting Server'**
  String get errorConnectingServer;

  /// No description provided for @nothingShared.
  ///
  /// In en, this message translates to:
  /// **'Did not receive anything'**
  String get nothingShared;

  /// No description provided for @labelSwitchPasswordAuth.
  ///
  /// In en, this message translates to:
  /// **'Password authentication'**
  String get labelSwitchPasswordAuth;

  /// No description provided for @labelSwitchKeyAuth.
  ///
  /// In en, this message translates to:
  /// **'Use private key'**
  String get labelSwitchKeyAuth;

  /// No description provided for @labelServer.
  ///
  /// In en, this message translates to:
  /// **'SFTP Server'**
  String get labelServer;

  /// No description provided for @labelAuthentication.
  ///
  /// In en, this message translates to:
  /// **'Authentication'**
  String get labelAuthentication;

  /// No description provided for @labelKey.
  ///
  /// In en, this message translates to:
  /// **'Private Key'**
  String get labelKey;

  /// No description provided for @hintKeyPassword.
  ///
  /// In en, this message translates to:
  /// **'if key is used, password is valid for key (leave empty if key is not protected)'**
  String get hintKeyPassword;

  /// No description provided for @titleMainShelf.
  ///
  /// In en, this message translates to:
  /// **'Shelf (Files)'**
  String get titleMainShelf;

  /// No description provided for @labelShelfOrganization.
  ///
  /// In en, this message translates to:
  /// **'Shelf organization'**
  String get labelShelfOrganization;

  /// No description provided for @itemTextShelfPlain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get itemTextShelfPlain;

  /// No description provided for @itemHintShelfPlain.
  ///
  /// In en, this message translates to:
  /// **'All files are in the same (base) directory'**
  String get itemHintShelfPlain;

  /// No description provided for @itemTextShelfByMime.
  ///
  /// In en, this message translates to:
  /// **'Subdirectories by Mime Type'**
  String get itemTextShelfByMime;

  /// No description provided for @itemHintShelfByMime.
  ///
  /// In en, this message translates to:
  /// **'Files are in subdirectories by Mime Type (e.g. text/plain)'**
  String get itemHintShelfByMime;

  /// No description provided for @itemTextShelfByMimeFlat.
  ///
  /// In en, this message translates to:
  /// **'Subdirectories by Mime Type (Flat)'**
  String get itemTextShelfByMimeFlat;

  /// No description provided for @itemHintShelfByMimeFlat.
  ///
  /// In en, this message translates to:
  /// **'Files are in subdirectories one level by Mime Type (e.g. text_plain)'**
  String get itemHintShelfByMimeFlat;

  /// No description provided for @labelOverwriteFiles.
  ///
  /// In en, this message translates to:
  /// **'Overwrite Files'**
  String get labelOverwriteFiles;

  /// No description provided for @hintOverwriteFiles.
  ///
  /// In en, this message translates to:
  /// **'If not selected, duplicate file names will be numbered consecutively'**
  String get hintOverwriteFiles;

  /// No description provided for @labelCatalog.
  ///
  /// In en, this message translates to:
  /// **'Catalog File'**
  String get labelCatalog;

  /// No description provided for @itemTextCatalogNone.
  ///
  /// In en, this message translates to:
  /// **'No Catalog File'**
  String get itemTextCatalogNone;

  /// No description provided for @itemHintCatalogNone.
  ///
  /// In en, this message translates to:
  /// **'Not maintainig Catalog File'**
  String get itemHintCatalogNone;

  /// No description provided for @itemTextCatalogHtml.
  ///
  /// In en, this message translates to:
  /// **'HTML Catalog File'**
  String get itemTextCatalogHtml;

  /// No description provided for @itemHintCatalogHtml.
  ///
  /// In en, this message translates to:
  /// **'Catalog File in HTML format'**
  String get itemHintCatalogHtml;

  /// No description provided for @itemTextCatalogCsv.
  ///
  /// In en, this message translates to:
  /// **'CSV Catalog File'**
  String get itemTextCatalogCsv;

  /// No description provided for @itemHintCatalogCsv.
  ///
  /// In en, this message translates to:
  /// **'Catalog File in CSV format'**
  String get itemHintCatalogCsv;

  /// No description provided for @labelMaxFilenameLength.
  ///
  /// In en, this message translates to:
  /// **'Max. Filename length'**
  String get labelMaxFilenameLength;

  /// No description provided for @titleMainText.
  ///
  /// In en, this message translates to:
  /// **'Shared Text'**
  String get titleMainText;

  /// No description provided for @labelTextStoreAs.
  ///
  /// In en, this message translates to:
  /// **'Save text as'**
  String get labelTextStoreAs;

  /// No description provided for @itemTextAppendTo.
  ///
  /// In en, this message translates to:
  /// **'Append to single File'**
  String get itemTextAppendTo;

  /// No description provided for @itemHintAppendTo.
  ///
  /// In en, this message translates to:
  /// **'Appends it to File \'SharedText.txt\''**
  String get itemHintAppendTo;

  /// No description provided for @itemTextMimeType.
  ///
  /// In en, this message translates to:
  /// **'File in Mime Type Folder'**
  String get itemTextMimeType;

  /// No description provided for @itemHintMimeType.
  ///
  /// In en, this message translates to:
  /// **'Saves it as File in Mime Type Folder (text/plain)'**
  String get itemHintMimeType;

  /// No description provided for @itemTextToFolder.
  ///
  /// In en, this message translates to:
  /// **'File in separate Folder'**
  String get itemTextToFolder;

  /// No description provided for @itemHintToFolder.
  ///
  /// In en, this message translates to:
  /// **'Saves it as File in Folder (SharedText)'**
  String get itemHintToFolder;

  /// No description provided for @titleMainUrl.
  ///
  /// In en, this message translates to:
  /// **'Shared Url'**
  String get titleMainUrl;

  /// No description provided for @labelUrlStoreAs.
  ///
  /// In en, this message translates to:
  /// **'Save Url as'**
  String get labelUrlStoreAs;

  /// No description provided for @itemUrlWindowsLink.
  ///
  /// In en, this message translates to:
  /// **'Windows Url Link File'**
  String get itemUrlWindowsLink;

  /// No description provided for @itemHintUrlWindowsLink.
  ///
  /// In en, this message translates to:
  /// **'Saves as Windows Url link file'**
  String get itemHintUrlWindowsLink;

  /// No description provided for @itemTextUrlHtmlForward.
  ///
  /// In en, this message translates to:
  /// **'HTML forwarding file'**
  String get itemTextUrlHtmlForward;

  /// No description provided for @itemHintUrlHtmlForward.
  ///
  /// In en, this message translates to:
  /// **'Saves it as .html file that forwards to target'**
  String get itemHintUrlHtmlForward;

  /// No description provided for @itemTextUrlFile.
  ///
  /// In en, this message translates to:
  /// **'Url in Textfile'**
  String get itemTextUrlFile;

  /// No description provided for @itemHintUrlFile.
  ///
  /// In en, this message translates to:
  /// **'Saves the Url in plain Textfile'**
  String get itemHintUrlFile;

  /// No description provided for @titleTransfering.
  ///
  /// In en, this message translates to:
  /// **'Transfering'**
  String get titleTransfering;

  /// No description provided for @hintOpenInApp.
  ///
  /// In en, this message translates to:
  /// **'Open in external App'**
  String get hintOpenInApp;

  /// No description provided for @hintShareAsFile.
  ///
  /// In en, this message translates to:
  /// **'Share as File'**
  String get hintShareAsFile;

  /// No description provided for @hintShareAsText.
  ///
  /// In en, this message translates to:
  /// **'Share as Text'**
  String get hintShareAsText;

  /// No description provided for @askHowToShare.
  ///
  /// In en, this message translates to:
  /// **'How should the text be shared'**
  String get askHowToShare;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Sharing'**
  String get share;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

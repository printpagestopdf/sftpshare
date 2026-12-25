// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get save => 'Speichern';

  @override
  String get testConnection => 'Verbindung testen';

  @override
  String get hostName => 'Hostname / IP';

  @override
  String get port => 'Port';

  @override
  String get timeout => 'Timeout (ms)';

  @override
  String get basePath => 'Basispfad Server';

  @override
  String get username => 'Loginname';

  @override
  String get password => 'Passwort';

  @override
  String get savedSuccessfully => 'Einstellungen gespeichert';

  @override
  String get connectSuccessfully => 'Verbindung erfolgreich';

  @override
  String get connectionFailed => 'Verbindung fehlgeschlagen';

  @override
  String get remoteTabTitle => 'Remote';

  @override
  String get settingsTabTitle => 'Einstellungen';

  @override
  String get errorConnectingServer => 'Serververbindung fehlgeschlagen';

  @override
  String get nothingShared => 'Keine Inhalte empfangen';

  @override
  String get labelSwitchPasswordAuth => 'Passwort Anmeldung';

  @override
  String get labelSwitchKeyAuth => 'privaten key verwenden';

  @override
  String get labelServer => 'SFTP Server';

  @override
  String get labelAuthentication => 'Anmeldung';

  @override
  String get labelKey => 'Private Key';

  @override
  String get hintKeyPassword =>
      'Bei key basierter Anmeldung gilt das Passwort für den key (leer falls key kein passwort nutzt)';

  @override
  String get titleMainShelf => 'Dateiablage';

  @override
  String get labelShelfOrganization => 'Ablagestruktur';

  @override
  String get itemTextShelfPlain => 'Flach';

  @override
  String get itemHintShelfPlain => 'Alle Dateien im gleichen (basis) Directory';

  @override
  String get itemTextShelfByMime => 'Unterverzeichnisse nach Mime Type';

  @override
  String get itemHintShelfByMime =>
      'Dateien werden in Unterverzeichnissen nach Mime Type  abgelegt (z.B. text/plain)';

  @override
  String get itemTextShelfByMimeFlat =>
      'Unterverzeichnisse nach Mime Type (Flach)';

  @override
  String get itemHintShelfByMimeFlat =>
      'Dateien werden in einstufigen Unterverzeichnissen nach Mime Type abgelegt (z.B. text_plain)';

  @override
  String get labelOverwriteFiles => 'Dateien überschreiben';

  @override
  String get hintOverwriteFiles =>
      'Wenn nicht ausgewählt werden doppelte Dateinamen fortlaufend nummeriert';

  @override
  String get labelCatalog => 'Katalogdatei';

  @override
  String get itemTextCatalogNone => 'Keine Katalogdatei';

  @override
  String get itemHintCatalogNone => 'Es wird keine Katalogdatei geführt';

  @override
  String get itemTextCatalogHtml => 'HTML Katalogdatei';

  @override
  String get itemHintCatalogHtml => 'Katalogdatei in HTML format';

  @override
  String get itemTextCatalogCsv => 'CSV Katalogdatei';

  @override
  String get itemHintCatalogCsv => 'Katalogdatei in CSV format';

  @override
  String get labelMaxFilenameLength => 'Max. Länge Dateinamen';

  @override
  String get titleMainText => 'Geteilte Texte';

  @override
  String get labelTextStoreAs => 'Text speichern als';

  @override
  String get itemTextAppendTo => 'Anhängen an Datei';

  @override
  String get itemHintAppendTo =>
      'Hängt den Text an die Datei \'SharedText.txt\'';

  @override
  String get itemTextMimeType => 'Datei im Mime Type Ordner';

  @override
  String get itemHintMimeType =>
      'Speichert Text als Datei im Mime Type Ordner (text/plain)';

  @override
  String get itemTextToFolder => 'Datei in separatem Ordner';

  @override
  String get itemHintToFolder =>
      'Speichert Text als Datei im Ordner \'SharedText\'';

  @override
  String get titleMainUrl => 'Shared Link';

  @override
  String get labelUrlStoreAs => 'Link speichern als';

  @override
  String get itemUrlWindowsLink => 'Windows Link Datei';

  @override
  String get itemHintUrlWindowsLink => 'Speichert als Windows Url link Datei';

  @override
  String get itemTextUrlHtmlForward => 'HTML forwarding Datei';

  @override
  String get itemHintUrlHtmlForward =>
      'Speichert als .html Datei die zum Ziel forwarded';

  @override
  String get itemTextUrlFile => 'Link in Textdatei';

  @override
  String get itemHintUrlFile => 'Speichert den Link in einer Textdatei';

  @override
  String get titleTransfering => 'Übertrage';

  @override
  String get hintOpenInApp => 'Öffnen in anderer App';

  @override
  String get hintShareAsFile => 'Teilen als Datei';

  @override
  String get hintShareAsText => 'Teilen als Text';

  @override
  String get askHowToShare => 'Wie soll der Text geteilt werden';

  @override
  String get share => 'Teilen';
}

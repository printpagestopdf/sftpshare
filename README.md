# sftpshare

Share files and other content from any Android app straight to an SFTP server on your network, and get them back just as easily.

sftpshare is a free and open source Android app built with Flutter.

## Features

- **Share target:** registers for generic content types, so it appears in the Android share sheet. Shared data is saved to your SFTP share.
- **Password or key authentication:** connect with a password or with a public/private key pair.
- **Built-in file browser:** browse the configured SFTP directory and its subfolders.
- **Share and open:** share remote files with other Android apps, or open them in a matching app.

## Requirements

- An Android device
- A reachable SFTP server (for example a NAS, a home server or any machine running OpenSSH)

## Getting started

1. Install the app.
2. Open the settings and enter your SFTP connection details.
3. Choose password or key authentication.
4. In any app, tap **Share** and select **sftpshare**.

To retrieve a file, open sftpshare, browse to it, then share or open it.

## Building from source

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) and the Android SDK.

```bash
git clone https://github.com/printpagestopdf/sftpshare.git
cd <repository>
flutter pub get
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/`.

## Contributing

Bug reports and pull requests are welcome. Please open an issue first for larger changes.

## License

Released under the [MIT License](LICENSE).
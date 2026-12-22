## 0.1.0

* Support Flutter 3.22 and Dart 3.4 or later. Set iOS 12 and macOS 10.14 as deployment minimums.
* Replace forced native dictionary casts with a shared Dart XML and binary plist decoder. Retain the public getPlist method for dictionary files.
* Add parseFile, parseBytes, parseAsset and parseXml for arbitrary plist roots. Preserve UTC dates, binary data, large integers and Unicode.
* Surface invalid input as FormatException and file errors as FileSystemException. Remove the private native parsing channel, unused Java parser and dd-plist dependency.
* Add a working example, test fixtures, browser and native tests, and GitHub Actions checks.

## 0.0.2

* Previous release with native dictionary parsing on Android, iOS and macOS.

## 0.0.1

* Initial release.

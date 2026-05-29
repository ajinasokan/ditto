![ditto](https://raw.githubusercontent.com/ajinasokan/ditto/master/logo.svg)

# Ditto Template (Cloned from Ditto)

This project is a clone and template extraction of the original [ajinasokan/ditto](https://github.com/ajinasokan/ditto) repository. It has been upgraded, refactored, and optimized to support modern Flutter 3.x, sound null-safety, cross-platform file import/export, and highly efficient in-memory word caching for O(1) list view scrolling.

It provides a clean, customizable dictionary mobile app template built using Flutter, inspired by [knadh/dictpress](https://github.com/knadh/dictpress) but designed specifically for publishing offline mobile dictionary companions for any language.

It compiles dictionary datasets into compact binary index files (`words.bin`, `hashes.bin`, `defs.bin`), allowing instant phonetic and alphabetical search offline with extremely low memory overhead.

---

## 🛠️ Customization

To build a dictionary app for a new language, you only need to edit one file: [lib/config.dart](file:///d:/github/apps/ditto/ditto-template/lib/config.dart).

```dart
const String appTitle = "My Dictionary";
const String appName = "custom_dict";
const String searchHint = "Search a word...";
const String searchTab = "Search";
const String bookmarkTab = "Bookmarks";
const String wordIndexTab = "Words";
const String settingsTab = "Settings";
const String aboutText = "This is a custom dictionary app template.";
const String phoneticLanguage = "english"; // english, malayalam, or kannada
```

---

## 🚀 Getting Started

You can run targets using the [Makefile](file:///d:/github/apps/ditto/ditto-template/Makefile) or manual commands.

### 1. Compile the Demo/Sample Dataset (Offline)
The template comes with a small pre-defined sample dataset under `sample_data/sample.yaml`. To build a quick test database without downloading anything:

```bash
# Using Make:
make db-sample

# Or using Dart directly:
dart run scripts/builder.dart sample
```

### 2. Sourcing Real Datasets
To build real-world dictionaries, you can use the downloader script to fetch the source files:

```bash
# Using Make:
make download-alar

# Or using Dart directly:
dart run scripts/downloader.dart alar
```
*Note: The downloader automatically caches the downloaded zip archive files locally so you can work offline later.*

### 3. Compiling Real Datasets
Once downloaded, compile the raw datasets into optimized binary assets:

```bash
# Using Make:
make db-alar

# Or using Dart directly:
dart run scripts/builder.dart alar
```

### 4. Running the Web Dev Server
Once the binaries are built, verify the app runs on a local web-server:

```bash
# Using Make (clean build + run):
make clean-web

# Or manual commands:
flutter clean
flutter pub get
flutter run -d web-server --web-port 8081 --web-hostname 0.0.0.0
```

---

## 📦 Excluding Developer Scripts from App Build

The `scripts/` and `sample_data/` directories are only used for the offline data compilation pipeline. **They are automatically excluded from the compiled application package (APK, IPA, or Web release bundle) by the Flutter compiler** because they are not declared under the `assets` block in `pubspec.yaml`, ensuring that the final app bundle size is kept minimal.

---

## ⚠️ Flutter Web ViewInsets Assertion Crash in Debug Mode

If you resize the browser viewport rapidly, the Flutter Web engine may throw a debug-only assertion error:
`Assertion failed: ... _viewInsets.isNonNegative "ViewInsets cannot be negative..."`

This is a known Flutter Web framework debug-mode engine bug related to size calculations when the keyboard is dismissed. It **does not occur in profile/release builds** and does not affect the production app. To run without assertions, run the app in profile mode:
```bash
flutter run -d web-server --profile --web-port 8081 --web-hostname 0.0.0.0
```

---

## ✨ Features & Optimizations

This modernized version contains several core improvements:

*   **O(1) Scrolling & Search Optimization:** Replaced heavy raw database line splitting (`.split('\t')`) on every list view render frame and binary search loop with a pre-parsed in-memory cache list of `Word` objects populated once at startup. This eliminates garbage collector pressure and UI jank during fast scrolling.
*   **True Cross-Platform Settings Import/Export:** Migrated backup/restore logic from platform-specific `/sdcard` paths and `Permission.storage` checks to utilize the standard `getApplicationDocumentsDirectory()` and robust `FilePicker` path/bytes loading. This works out-of-the-box on Android, iOS, Windows, macOS, and Linux without runtime permission prompts.
*   **Web Debug Preview Protection:** Added `kIsWeb` guards to disable unsupported file storage writes/reads on Web previews, showing friendly SnackBar warning alerts instead of throwing event target assertion crashes.
*   **Night Mode Snackbar Visibility:** Configured explicit dark and light SnackBar themes in `app.dart` to guarantee that text is always readable (white text on `Colors.grey.shade900` background) in both Light and Night modes.
*   **Robust Text-to-Speech (TTS):** Handled short locale strings (e.g. `en`) safely to prevent index range errors, and wrapped native methods in try-catch blocks so TTS failures do not crash the app.

---

## 📄 Pull Request Documentation

For detailed information regarding package upgrades, sound null-safety migrations, platform check fixes (Flutter Web compatibility), and the removal of external package dependencies in favor of native platform channels, refer to [pr.md](file:///d:/github/apps/ditto/ditto-template/pr.md) in the project root.

---

## ⚖️ License

Ditto is licensed under the GPL 3.0 license.
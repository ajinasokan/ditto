import 'package:ditto/models/index.dart';
import 'package:flutter/material.dart';
import 'package:store_keeper/store_keeper.dart';
import 'package:ditto/flavours.dart';

export 'dart:async';
export 'dart:convert';
export 'dart:io';

export 'package:ditto/components/index.dart';
export 'package:ditto/models/index.dart';
export 'package:ditto/mutations/index.dart';
export 'package:ditto/screens/index.dart';

export 'package:flutter/cupertino.dart' show CupertinoPageRoute;
export 'package:flutter/material.dart';
export 'package:flutter_tts/flutter_tts.dart';
export 'package:path_provider/path_provider.dart';
export 'package:store_keeper/store_keeper.dart';
export 'package:ditto/flavours.dart';
export 'word_hashing.dart';
export 'utils.dart';
export 'utils/flutter_raw_assets.dart';


Flavour flavour = CustomFlavour();
var extraFontSize = 0.0;
var fontFamily = "NotoSans";

TextTheme textTheme(bool dark) => TextTheme(
      // app title
      titleLarge: TextStyle(
        fontSize: 32.0 + extraFontSize,
        fontWeight: FontWeight.w600,
        fontFamily: fontFamily,
        color: dark ? Colors.white : Colors.black,
      ),
      titleSmall: TextStyle(
        color: dark ? Colors.grey.shade400 : Colors.grey.shade500,
        fontSize: 14.0 + extraFontSize,
        fontWeight: FontWeight.w600,
        fontFamily: fontFamily,
      ),
      // list title sub text, bottom navigation text
      bodyMedium: TextStyle(
        fontSize: 14.0 + extraFontSize,
        fontFamily: fontFamily,
        color: dark ? Colors.white : Colors.black,
      ),
      bodyLarge: TextStyle(
        fontSize: 14.0 + extraFontSize,
        letterSpacing: 1.03,
        height: 1.2,
        fontFamily: fontFamily,
        color: dark ? Colors.white : Colors.black,
      ),
      // list tile main text, text fields text, text field hint
      titleMedium: TextStyle(
        fontSize: 16.0 + extraFontSize,
        fontFamily: fontFamily,
        color: dark ? Colors.white : Colors.black,
      ),
      bodySmall: TextStyle(
        color: dark ? Colors.grey.shade200 : Colors.grey.shade700,
        fontSize: 14.0 + extraFontSize,
        fontWeight: FontWeight.w600,
        fontFamily: fontFamily,
      ),
    );

var darkTheme = ThemeData.dark().copyWith(
  colorScheme: const ColorScheme.dark(
    secondary: Colors.blueAccent,
  ),
  textTheme: textTheme(true),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: Colors.grey.shade900,
    contentTextStyle: TextStyle(
      color: Colors.white,
      fontFamily: fontFamily,
      fontSize: 14.0 + extraFontSize,
    ),
  ),
);

var lightTheme = ThemeData(
  colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.blue).copyWith(
    brightness: Brightness.light,
    primary: Colors.black,
  ),
  textTheme: textTheme(false),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: Colors.grey.shade900,
    contentTextStyle: TextStyle(
      color: Colors.white,
      fontFamily: fontFamily,
      fontSize: 14.0 + extraFontSize,
    ),
  ),
);

mixin StoreAccess<T extends StatefulWidget> on State<T> {
  OlamStore get store => StoreKeeper.store as OlamStore;
}

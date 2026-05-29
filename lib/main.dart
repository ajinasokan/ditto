
import 'package:flutter/foundation.dart';

import 'package:flutter/services.dart';

import 'package:flutter_displaymode/flutter_displaymode.dart';

import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initDisplayMode();
  runApp(
    StoreKeeper(
      store: OlamStore(),
      child: const OlamApp(),
    ),
  );
}

void initDisplayMode() async {
  if (!kIsWeb && Platform.isAndroid) {
    try {
      var modes = await FlutterDisplayMode.supported;
      modes.sort((a, b) => (a.height * a.width * a.refreshRate)
          .compareTo(b.height * b.width * b.refreshRate));
      await FlutterDisplayMode.setPreferredMode(modes.last);
    } catch (e) {
      // ignore: avoid_print
      print(e);
    }
  }
}

class OlamApp extends StatefulWidget {
  const OlamApp({Key? key}) : super(key: key);

  @override
  OlamAppState createState() {
    return OlamAppState();
  }
}

class OlamAppState extends State<OlamApp> {
  @override
  void initState() {
    super.initState();
    LoadStore();
    Future.delayed(const Duration(seconds: 1), () => InitTTS());
  }

  @override
  Widget build(BuildContext context) {
    StoreKeeper.listen(context, to: [
      LoadStore,
      ToggleNightMode,
    ]);

    OlamStore store = StoreKeeper.store as OlamStore;

    ThemeData theme;
    if (store.nightMode) {
      SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      );
      theme = darkTheme;
    } else {
      SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
      );
      theme = lightTheme;
    }

    return NotifyOn(
      mutations: {
        LoadStore: (context, __) => LoadWords(context),
      },
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: flavour.title,
        theme: theme,
        home: const Splash(),
      ),
    );
  }
}

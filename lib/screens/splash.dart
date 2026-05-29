// ignore_for_file: library_private_types_in_public_api
import 'package:ditto/app.dart';


class Splash extends StatefulWidget {
  const Splash({Key? key}) : super(key: key);

  @override
  _SplashState createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  @override
  Widget build(BuildContext context) {
    return NotifyOn(
      mutations: {
        LoadWords: (_, __) async {
          Navigator.of(context)
              .pushReplacement(_NoTransitionRoute(builder: (_) => const Main()));
        }
      },
      child: Container(color: Theme.of(context).scaffoldBackgroundColor),
    );
  }
}

class _NoTransitionRoute extends CupertinoPageRoute {
  _NoTransitionRoute({required WidgetBuilder builder}) : super(builder: builder);

  @override
  Duration get transitionDuration => const Duration(milliseconds: 0);
}

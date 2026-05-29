import 'package:ditto/app.dart';

class ToggleNightMode extends Mutation<OlamStore> {
  final bool enabled;

  ToggleNightMode(this.enabled);

  @override
  void exec() {
    store.nightMode = enabled;
    later(() => SaveStore());
  }
}

class ToggleEasyPaste extends Mutation<OlamStore> {
  final bool enabled;

  ToggleEasyPaste(this.enabled);

  @override
  void exec() {
    store.easyPaste = enabled;
    later(() => SaveStore());
  }
}

class CheckClippedString extends Mutation<OlamStore> {
  final String clip;

  CheckClippedString(this.clip);

  @override
  void exec() {
    if (!store.easyPaste) return;

    var text = clip;
    if (isAlpha(text) &&
        text.isNotEmpty &&
        text.length < 15 &&
        (store.recent.isEmpty || text != store.recent[0].word) &&
        store.clippedString != text) {
      later(() => SetClippedString(clip));
    }
  }
}

class SetClippedString extends Mutation<OlamStore> {
  final String clip;

  SetClippedString(this.clip);

  @override
  void exec() {
    store.clippedString = clip;
    later(() => SaveStore());
  }
}

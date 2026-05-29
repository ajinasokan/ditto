// ignore_for_file: library_private_types_in_public_api
import 'package:ditto/app.dart';

class Main extends StatefulWidget {
  const Main({Key? key}) : super(key: key);

  @override
  _MainState createState() => _MainState();
}

class _MainState extends State<Main> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(MediaQuery.of(context).padding.top + 60),
        child: Container(
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
          child: Align(
            alignment: Alignment.center,
            child: Text(
              flavour.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 28),
            ),
          ),
        ),
      ),
      body: [
        () => const Search(),
        () => const Bookmarks(),
        () => const Index(),
        () => const Settings(),
      ][index](),
      bottomNavigationBar: Theme(
        data: Theme.of(context),
        child: BottomNavigationBar(
          currentIndex: index,
          onTap: (value) {
            index = value;
            setState(() {});
          },
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.search),
              label: flavour.searchTab,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.bookmark_border),
              label: flavour.bookmarkTab,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.list),
              label: flavour.wordIndexTab,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.settings),
              label: flavour.settingsTab,
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:ditto/app.dart';


class BookmarksItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onPress;
  final VoidCallback onDismiss;

  const BookmarksItem({Key? key, 
    required this.title,
    required this.subtitle,
    required this.onDismiss,
    required this.onPress,
  }) : super(key: key);

  Widget bullet() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.black54,
        shape: BoxShape.circle,
      ),
      height: 4.0,
      width: 4.0,
      margin: const EdgeInsets.symmetric(horizontal: 4.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(title),
      onDismissed: (_) {
        onDismiss();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(4.0)),
            color: Theme.of(context).cardColor,
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).primaryColor.withAlpha(20),
                offset: const Offset(0.0, 2.0),
                blurRadius: 3.0,
                spreadRadius: 0.0,
              )
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: ListTile(
              leading: const Icon(Icons.bookmark_border),
              title: Text(title),
              subtitle: Text(subtitle),
              onTap: onPress,
            ),
          ),
        ),
      ),
    );
  }
}

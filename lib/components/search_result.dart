import 'package:flutter/material.dart';

class SearchResult extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onPress;

  const SearchResult({Key? key, 
    required this.title,
    required this.subtitle,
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

import 'package:flutter/material.dart';

class SquareButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final EdgeInsets padding;

  const SquareButton({Key? key, 
    required this.icon,
    this.padding = EdgeInsets.zero,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
          ),
          padding: padding,
          child: Icon(icon),
        ),
      ),
    );
  }
}

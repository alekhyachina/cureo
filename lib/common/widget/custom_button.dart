import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final Color? color;
  const CustomButton({
    super.key,
    required this.text,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color.fromARGB(255, 0, 150, 136),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white, fontSize: 18.0, fontWeight: FontWeight.bold
        ),
      ),
    );
  }
}

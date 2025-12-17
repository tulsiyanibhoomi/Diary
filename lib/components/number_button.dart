import 'package:flutter/material.dart';

class NumberButton extends StatefulWidget {
  final String number;
  final void Function(String) onPressed;

  const NumberButton({super.key, required this.number, required this.onPressed});

  @override
  State<NumberButton> createState() => _NumberButtonState();
}

class _NumberButtonState extends State<NumberButton> {
  bool isTapped = false;

  void _handleTap() async {
    widget.onPressed(widget.number);
    setState(() => isTapped = true);
    await Future.delayed(const Duration(milliseconds:80));
    setState(() => isTapped = false);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        margin: const EdgeInsets.all(8),
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: isTapped ? Colors.grey.shade300 : Colors.grey.shade200,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          widget.number,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
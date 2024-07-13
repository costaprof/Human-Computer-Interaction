import 'package:flutter/material.dart';

class RezeptKartenButton extends StatefulWidget {
  final String initialLabel;
  final String confirmationLabel;
  final VoidCallback onPressed;
  bool isConfirmed = false;

  RezeptKartenButton({
    super.key,
    required this.initialLabel,
    required this.confirmationLabel,
    required this.onPressed,
    this.isConfirmed = false
  });

  @override
  State<RezeptKartenButton> createState() => _RezeptKartenButtonState();
}

class _RezeptKartenButtonState extends State<RezeptKartenButton> {
  bool isConfirmed = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    isConfirmed = widget.isConfirmed;
  }

  void _handlePressed() {
    widget.onPressed(); // callback
    setState(() {
      isConfirmed = !isConfirmed;
    });
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: _handlePressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(isConfirmed ? Icons.remove : Icons.add),
          const SizedBox(width: 8),
          Text(isConfirmed ? widget.confirmationLabel : widget.initialLabel),
        ],
      ),
    );
  }
}

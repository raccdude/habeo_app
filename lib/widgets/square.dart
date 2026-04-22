import 'package:flutter/material.dart';

class SquareWidget extends StatelessWidget {
  final String child;
  final Color color;
  final Widget? trailing;

  const SquareWidget({super.key, required this.child, required this.color, this.trailing});  // require/parameter of String to be passed through

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: double.infinity,  // NOTE: for "expanding" the container
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              child,
              style: TextStyle(
                fontSize: 16,
                decoration: color == Colors.grey.shade300 ? TextDecoration.lineThrough : TextDecoration.none,   // MUST REMOVE THE LINETHROUGH AND ONLY MAKE THE CONTAINER COLOR GREY
              ),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ]
        ],
      ),
    );
  }
}
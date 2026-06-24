import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;

class CustomTextField extends StatelessWidget {
  final String label;
  final String placeholder;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? prefix;
  final Widget? suffix;
  final VoidCallback? onTap;
  final bool enabled;
  final bool isArea;

  const CustomTextField({
    super.key,
    required this.label,
    required this.placeholder,
    required this.controller,
    this.focusNode,
    this.keyboardType,
    this.obscureText = false,
    this.prefix,
    this.suffix,
    this.onTap,
    this.enabled = true,
    this.isArea = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasFocus = focusNode?.hasFocus ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2B231E),
            fontFamily: 'Outfit',
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: enabled ? Colors.white : const Color(0xFFF5F0EC),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF7A00).withOpacity(0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: CupertinoTextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: keyboardType,
              obscureText: obscureText,
              enabled: enabled,
              maxLines: isArea ? 4 : 1,
              placeholder: placeholder,
              placeholderStyle: const TextStyle(
                color: Color(0xFF8C847E),
                fontSize: 14,
                fontFamily: 'Outfit',
              ),
              prefix: prefix,
              suffix: suffix,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
              decoration: BoxDecoration(
                color: enabled ? Colors.white : const Color(0xFFF5F0EC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: hasFocus
                      ? const Color(0xFFFF7A00)
                      : const Color(0xFFFF7A00).withOpacity(0.12),
                  width: hasFocus ? 1.5 : 1.0,
                ),
              ),
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF2B231E),
                fontFamily: 'Outfit',
              ),
            ),
          ),
        ),
      ],
    );
  }
}

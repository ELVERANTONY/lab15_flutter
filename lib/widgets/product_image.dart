import 'dart:convert';
import 'package:flutter/cupertino.dart';

class ProductImage extends StatelessWidget {
  final String? imageUrl;
  final IconData fallbackIcon;
  final double size;

  const ProductImage({
    super.key,
    this.imageUrl,
    required this.fallbackIcon,
    this.size = 160,
  });

  bool get _isDataUri =>
      imageUrl != null && imageUrl!.startsWith('data:');

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      if (_isDataUri) {
        try {
          final base64Str = imageUrl!.split(',').last;
          final bytes = base64Decode(base64Str);
          return ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.memory(
              bytes,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _buildFallback(),
            ),
          );
        } catch (_) {
          return _buildFallback();
        }
      } else {
        return ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.network(
            imageUrl!,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildFallback(),
            loadingBuilder: (_, child, progress) {
              if (progress == null) return child;
              return _buildFallback(showSpinner: true);
            },
          ),
        );
      }
    }
    return _buildFallback();
  }

  Widget _buildFallback({bool showSpinner = false}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF2E6),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF7A00).withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(fallbackIcon, size: size * 0.4, color: const Color(0xFFFF7A00)),
          if (showSpinner)
            const Positioned.fill(
              child: Center(child: CupertinoActivityIndicator()),
            ),
        ],
      ),
    );
  }
}

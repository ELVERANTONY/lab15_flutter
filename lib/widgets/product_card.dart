import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors, BoxShadow, BoxShape;
import '../models/producto.dart';

class ProductCard extends StatelessWidget {
  final Producto producto;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ProductCard({
    super.key,
    required this.producto,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final iconData = _getIconForCategoria(producto.categoria);
    final stockColor = producto.stock < 5
        ? const Color(0xFFFF4A4A)
        : producto.stock < 10
            ? const Color(0xFFFFB900)
            : const Color(0xFF34C759);

    final card = Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF7A00).withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            _buildLeadingImage(iconData),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombre,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2B231E),
                      fontFamily: 'Outfit',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '\$${producto.precio.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFFFF7A00),
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Outfit',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: stockColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Stock: ${producto.stock}',
                          style: TextStyle(
                            fontSize: 11,
                            color: stockColor,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Outfit',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              CupertinoIcons.chevron_forward,
              color: Color(0xFF91857D),
              size: 14,
            ),
          ],
        ),
      ),
    );

    final wrappedCard = CupertinoButton(
      padding: EdgeInsets.zero,
      borderRadius: BorderRadius.circular(20),
      onPressed: onTap,
      child: card,
    );

    if (onEdit != null || onDelete != null) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: CupertinoContextMenu(
          enableHapticFeedback: true,
          actions: [
            CupertinoContextMenuAction(
              trailingIcon: CupertinoIcons.eye,
              child: const Text('Ver Detalles',
                  style: TextStyle(fontFamily: 'Outfit')),
              onPressed: () {
                Navigator.pop(context);
                onTap();
              },
            ),
            if (onEdit != null)
              CupertinoContextMenuAction(
                trailingIcon: CupertinoIcons.pencil,
                child: const Text('Editar',
                    style: TextStyle(fontFamily: 'Outfit')),
                onPressed: () {
                  Navigator.pop(context);
                  onEdit!();
                },
              ),
            if (onDelete != null)
              CupertinoContextMenuAction(
                isDestructiveAction: true,
                trailingIcon: CupertinoIcons.trash,
                child: const Text('Eliminar',
                    style: TextStyle(fontFamily: 'Outfit')),
                onPressed: () {
                  Navigator.pop(context);
                  onDelete!();
                },
              ),
          ],
          child: wrappedCard,
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: wrappedCard,
    );
  }

  Widget _buildLeadingImage(IconData fallbackIcon) {
    final imagenUrl = producto.imagenUrl;
    if (imagenUrl != null && imagenUrl.startsWith('data:image')) {
      try {
        final bytes = base64Decode(imagenUrl.split(',')[1]);
        return ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Image.memory(
            bytes,
            width: 52,
            height: 52,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildFallbackIcon(fallbackIcon),
          ),
        );
      } catch (_) {
        return _buildFallbackIcon(fallbackIcon);
      }
    }
    return _buildFallbackIcon(fallbackIcon);
  }

  Widget _buildFallbackIcon(IconData iconData) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF2E6),
        shape: BoxShape.circle,
      ),
      child: Icon(iconData, color: const Color(0xFFFF7A00), size: 24),
    );
  }

  IconData _getIconForCategoria(String categoria) {
    switch (categoria.toLowerCase()) {
      case 'electrónica':
        return CupertinoIcons.device_laptop;
      case 'ropa':
        return CupertinoIcons.tag;
      case 'alimentos':
        return CupertinoIcons.cart;
      case 'hogar':
        return CupertinoIcons.house;
      case 'deportes':
        return CupertinoIcons.star;
      case 'libros':
        return CupertinoIcons.book;
      case 'juguetes':
        return CupertinoIcons.game_controller;
      default:
        return CupertinoIcons.bag;
    }
  }
}

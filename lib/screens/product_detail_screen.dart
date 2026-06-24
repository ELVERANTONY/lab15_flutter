import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors, BoxShadow;
import '../models/producto.dart';
import '../services/api_service.dart';
import '../widgets/product_image.dart';
import 'product_form_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Producto producto;

  const ProductDetailScreen({super.key, required this.producto});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final ApiService _api = ApiService();
  late Producto _producto;

  @override
  void initState() {
    super.initState();
    _producto = widget.producto;
  }

  IconData _iconForCategoria(String cat) {
    switch (cat.toLowerCase()) {
      case 'electrónica': return CupertinoIcons.device_laptop;
      case 'ropa': return CupertinoIcons.tag;
      case 'alimentos': return CupertinoIcons.cart;
      case 'hogar': return CupertinoIcons.house;
      case 'deportes': return CupertinoIcons.star;
      case 'libros': return CupertinoIcons.book;
      case 'juguetes': return CupertinoIcons.game_controller;
      default: return CupertinoIcons.bag;
    }
  }

  void _confirmDelete() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Eliminar Producto', style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold)),
        message: Text('¿Eliminar "${_producto.nombre}" permanentemente?', style: const TextStyle(fontFamily: 'Outfit')),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _api.deleteProducto(_producto.id!);
                if (!mounted) return;
                Navigator.pop(context);
              } catch (_) {}
            },
            child: const Text('Eliminar', style: TextStyle(fontFamily: 'Outfit')),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancelar', style: TextStyle(fontFamily: 'Outfit', color: Color(0xFFFF7A00))),
          onPressed: () => Navigator.pop(context),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stockColor = _producto.stock < 5
        ? const Color(0xFFFF4A4A)
        : _producto.stock < 10
            ? const Color(0xFFFFB900)
            : const Color(0xFF34C759);

    return CupertinoPageScaffold(
      backgroundColor: const Color(0xFFFFF9F5),
      navigationBar: CupertinoNavigationBar(
        backgroundColor: Colors.transparent,
        border: null,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: const Icon(CupertinoIcons.back, color: Color(0xFF2B231E)),
        ),
        middle: const Text('Detalle del Producto', style: TextStyle(color: Color(0xFF2B231E), fontWeight: FontWeight.bold, fontSize: 20, fontFamily: 'Outfit')),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _confirmDelete,
          child: const Icon(CupertinoIcons.trash, color: Color(0xFFFF4A4A), size: 22),
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              const SizedBox(height: 20),
              ProductImage(
                imageUrl: _producto.imagenUrl,
                fallbackIcon: _iconForCategoria(_producto.categoria),
                size: 160,
              ),
              const SizedBox(height: 24),
              Text(_producto.nombre, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF2B231E), fontFamily: 'Outfit'), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFFFF2E6), borderRadius: BorderRadius.circular(20)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(_iconForCategoria(_producto.categoria), color: const Color(0xFFFF7A00), size: 16),
                  const SizedBox(width: 6),
                  Text(_producto.categoria, style: const TextStyle(fontSize: 13, color: Color(0xFFFF7A00), fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
                ]),
              ),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  children: [
                    _buildInfoRow(CupertinoIcons.money_dollar, 'Precio', '\$${_producto.precio.toStringAsFixed(2)}', const Color(0xFF34C759)),
                    const SizedBox(height: 16),
                    _buildInfoRow(CupertinoIcons.tray, 'Stock', '${_producto.stock} unidades', stockColor),
                    const SizedBox(height: 16),
                    _buildInfoRow(CupertinoIcons.clock, 'Creado', _formatDate(_producto.createdAt), const Color(0xFF007AFF)),
                    const SizedBox(height: 16),
                    _buildInfoRow(CupertinoIcons.arrow_2_circlepath, 'Actualizado', _formatDate(_producto.updatedAt), const Color(0xFF8C847E)),
                    if (_producto.descripcion.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(color: const Color(0xFFFF7A00).withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Descripción', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2B231E), fontFamily: 'Outfit')),
                          const SizedBox(height: 8),
                          Text(_producto.descripcion, style: const TextStyle(fontSize: 14, color: Color(0xFF70655E), fontFamily: 'Outfit', height: 1.5)),
                        ]),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: SizedBox(
                  width: double.infinity, height: 56,
                  child: CupertinoButton(
                    padding: EdgeInsets.zero,
                    color: const Color(0xFFFF7A00),
                    borderRadius: BorderRadius.circular(16),
                    onPressed: () {
                      Navigator.push(context, CupertinoPageRoute(builder: (context) => ProductFormScreen(producto: _producto))).then((_) async {
                        try {
                          final updated = await _api.getProducto(_producto.id!);
                          if (mounted) setState(() => _producto = updated);
                        } catch (_) {}
                      });
                    },
                    child: const Text('Editar Producto', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Outfit')),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: const Color(0xFFFF7A00).withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 20)),
        const SizedBox(width: 14),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF8C847E), fontFamily: 'Outfit')),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color, fontFamily: 'Outfit')),
        ]),
      ]),
    );
  }

  String _formatDate(String isoDate) {
    try {
      final dt = DateTime.parse(isoDate);
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return isoDate;
    }
  }
}

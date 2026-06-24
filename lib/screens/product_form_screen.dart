import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors, BoxShadow, BoxShape;
import '../models/producto.dart';
import '../models/categoria.dart';
import '../services/api_service.dart';
import '../services/huggingface_service.dart';
import '../widgets/custom_text_field.dart';

class ProductFormScreen extends StatefulWidget {
  final Producto? producto;

  const ProductFormScreen({super.key, this.producto});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _precioController = TextEditingController();
  final _stockController = TextEditingController();
  final _imagenUrlController = TextEditingController();

  final _nombreFocus = FocusNode();
  final _descripcionFocus = FocusNode();
  final _precioFocus = FocusNode();
  final _stockFocus = FocusNode();

  final ApiService _api = ApiService();

  Uint8List? _generatedImageBytes;
  bool _isGenerating = false;

  String _selectedCategoria = 'Electrónica';
  bool _isSaving = false;
  bool get _isEditing => widget.producto != null;

  @override
  void initState() {
    super.initState();
    _nombreFocus.addListener(() => setState(() {}));
    _descripcionFocus.addListener(() => setState(() {}));
    _precioFocus.addListener(() => setState(() {}));
    _stockFocus.addListener(() => setState(() {}));

    if (_isEditing) {
      final p = widget.producto!;
      _nombreController.text = p.nombre;
      _descripcionController.text = p.descripcion;
      _precioController.text = p.precio.toString();
      _stockController.text = p.stock.toString();
      _imagenUrlController.text = p.imagenUrl ?? '';
      _selectedCategoria = p.categoria;
    }
  }

  @override
  void dispose() {
    _nombreFocus.dispose();
    _descripcionFocus.dispose();
    _precioFocus.dispose();
    _stockFocus.dispose();
    _nombreController.dispose();
    _descripcionController.dispose();
    _precioController.dispose();
    _stockController.dispose();
    _imagenUrlController.dispose();
    super.dispose();
  }

  void _showAlertDialog(String title, String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title, style: const TextStyle(fontFamily: 'Outfit')),
        content: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(message, style: const TextStyle(fontFamily: 'Outfit')),
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK', style: TextStyle(fontFamily: 'Outfit', color: Color(0xFFFF7A00))),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Future<void> _saveProduct() async {
    final nombre = _nombreController.text.trim();
    final descripcion = _descripcionController.text.trim();
    final precioStr = _precioController.text.trim();
    final stockStr = _stockController.text.trim();

    if (nombre.isEmpty) {
      _showAlertDialog('Campo requerido', 'El nombre del producto es obligatorio.');
      return;
    }
    if (descripcion.isEmpty) {
      _showAlertDialog('Campo requerido', 'La descripción es obligatoria.');
      return;
    }

    final precio = double.tryParse(precioStr);
    if (precio == null || precio < 0) {
      _showAlertDialog('Precio inválido', 'Ingresa un precio válido mayor o igual a 0.');
      return;
    }

    final stock = int.tryParse(stockStr);
    if (stock == null || stock < 0) {
      _showAlertDialog('Stock inválido', 'Ingresa un stock válido mayor o igual a 0.');
      return;
    }

    setState(() => _isSaving = true);

    final producto = Producto(
      id: widget.producto?.id,
      nombre: nombre,
      descripcion: descripcion,
      precio: precio,
      stock: stock,
      categoria: _selectedCategoria,
      imagenUrl: _imagenUrlController.text.trim().isEmpty ? null : _imagenUrlController.text.trim(),
    );

    try {
      if (_isEditing) {
        await _api.updateProducto(producto);
      } else {
        await _api.createProducto(producto);
      }

      if (!mounted) return;
      showCupertinoDialog(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: Text(_isEditing ? 'Producto Actualizado' : 'Producto Registrado', style: const TextStyle(fontFamily: 'Outfit')),
          content: const Padding(
            padding: EdgeInsets.only(top: 8.0),
            child: Text('Operación exitosa.', style: TextStyle(fontFamily: 'Outfit')),
          ),
          actions: [
            CupertinoDialogAction(
              child: const Text('OK', style: TextStyle(fontFamily: 'Outfit', color: Color(0xFFFF7A00))),
              onPressed: () { Navigator.pop(context); Navigator.pop(context); },
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _showAlertDialog('Error', 'No se pudo guardar: ${e.toString()}');
      setState(() => _isSaving = false);
    }
  }

  void _showCategoriaPicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 320,
        color: const Color(0xFFFFF9F5),
        child: Column(
          children: [
            Container(
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    child: const Text('Cancelar', style: TextStyle(color: Color(0xFF70655E), fontFamily: 'Outfit')),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(right: 16),
                    child: Text('Categoría', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, fontFamily: 'Outfit', color: Color(0xFF2B231E))),
                  ),
                  const SizedBox(width: 80),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: Categoria.nombres.length,
                itemBuilder: (context, index) {
                  final cat = Categoria.nombres[index];
                  final isSelected = cat == _selectedCategoria;
                  return Container(
                    color: isSelected ? const Color(0xFFFF7A00).withOpacity(0.08) : Colors.transparent,
                    child: CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      onPressed: () { setState(() => _selectedCategoria = cat); Navigator.pop(context); },
                      child: Row(children: [
                        Icon(_iconForCategoria(cat), color: const Color(0xFFFF7A00), size: 22),
                        const SizedBox(width: 14),
                        Text(cat, style: const TextStyle(fontFamily: 'Outfit', color: Color(0xFF2B231E), fontSize: 16)),
                        const Spacer(),
                        if (isSelected) const Icon(CupertinoIcons.check_mark, color: Color(0xFFFF7A00), size: 20),
                      ]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generateImage() async {
    final nombre = _nombreController.text.trim();
    final descripcion = _descripcionController.text.trim();
    final prompt = nombre.isNotEmpty ? nombre : descripcion.isNotEmpty ? descripcion : _selectedCategoria;

    setState(() => _isGenerating = true);
    try {
      final promptCompleto = "A professional studio photography of a $prompt, white background, high quality, product photography";
      final bytes = await HuggingFaceService.generateImage(promptCompleto);

      final base64Str = base64Encode(bytes);
      final dataUri = 'data:image/png;base64,$base64Str';

      setState(() {
        _generatedImageBytes = bytes;
        _imagenUrlController.text = dataUri;
        _isGenerating = false;
      });
    } catch (e) {
      setState(() => _isGenerating = false);
      _showAlertDialog('Error', 'No se pudo generar la imagen: $e');
    }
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

  @override
  Widget build(BuildContext context) {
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
        middle: Text(_isEditing ? 'Editar Producto' : 'Registrar Producto', style: const TextStyle(color: Color(0xFF2B231E), fontWeight: FontWeight.bold, fontSize: 20, fontFamily: 'Outfit')),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                Center(
                  child: Container(
                    width: 110, height: 110,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF2E6),
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: const Color(0xFFFF7A00).withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 6))],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(_iconForCategoria(_selectedCategoria), size: 48, color: const Color(0xFFFF7A00)),
                        if (!_isEditing) const Positioned(right: 26, top: 26, child: Icon(CupertinoIcons.add, size: 20, color: Color(0xFFFF7A00))),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                CustomTextField(label: 'Nombre del producto', placeholder: 'Ej. Laptop Pro X1', controller: _nombreController, focusNode: _nombreFocus),
                const SizedBox(height: 20),
                CustomTextField(label: 'Descripción', placeholder: 'Describe el producto...', controller: _descripcionController, focusNode: _descripcionFocus, isArea: true),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(child: CustomTextField(label: 'Precio', placeholder: '0.00', controller: _precioController, focusNode: _precioFocus, keyboardType: const TextInputType.numberWithOptions(decimal: true), prefix: const Padding(padding: EdgeInsets.only(left: 16), child: Text('\$', style: TextStyle(fontSize: 16, color: Color(0xFFFF7A00), fontWeight: FontWeight.bold, fontFamily: 'Outfit'))))),
                  const SizedBox(width: 16),
                  Expanded(child: CustomTextField(label: 'Stock', placeholder: '0', controller: _stockController, focusNode: _stockFocus, keyboardType: TextInputType.number, prefix: const Padding(padding: EdgeInsets.only(left: 16), child: Icon(CupertinoIcons.tray, color: Color(0xFFFF7A00), size: 20)))),
                ]),
                const SizedBox(height: 20),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Categoría', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2B231E), fontFamily: 'Outfit')),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _showCategoriaPicker,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFFF7A00).withOpacity(0.12)),
                      ),
                      child: Row(children: [
                        Icon(_iconForCategoria(_selectedCategoria), color: const Color(0xFFFF7A00), size: 20),
                        const SizedBox(width: 12),
                        Expanded(child: Text(_selectedCategoria, style: const TextStyle(fontSize: 15, color: Color(0xFF2B231E), fontFamily: 'Outfit'))),
                        const Icon(CupertinoIcons.chevron_down, color: Color(0xFF91857D), size: 14),
                      ]),
                    ),
                  ),
                ]),
                const SizedBox(height: 20),
                CustomTextField(label: 'URL de imagen (opcional)', placeholder: 'https://ejemplo.com/imagen.jpg', controller: _imagenUrlController),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: CupertinoButton(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    color: const Color(0xFF6C5CE7),
                    borderRadius: BorderRadius.circular(16),
                    onPressed: _isGenerating || _isSaving ? null : _generateImage,
                    child: _isGenerating
                        ? const CupertinoActivityIndicator(color: Colors.white)
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(CupertinoIcons.sparkles, color: Colors.white, size: 18),
                              SizedBox(width: 8),
                              Text('Generar imagen con IA', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
                            ],
                          ),
                  ),
                ),
                if (_generatedImageBytes != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF6C5CE7).withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            _generatedImageBytes!,
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 8),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            setState(() => _generatedImageBytes = null);
                            _imagenUrlController.clear();
                          },
                          child: const Text('Quitar imagen generada', style: TextStyle(color: Color(0xFFFF4A4A), fontSize: 12, fontFamily: 'Outfit')),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity, height: 56,
                  child: CupertinoButton(
                    padding: EdgeInsets.zero,
                    color: const Color(0xFFFF7A00),
                    borderRadius: BorderRadius.circular(16),
                    onPressed: _isSaving ? null : _saveProduct,
                    child: _isSaving
                        ? const CupertinoActivityIndicator(color: Colors.white)
                        : Text(_isEditing ? 'Actualizar Producto' : 'Guardar Producto', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Outfit')),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

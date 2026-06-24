import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors, BoxShadow;
import '../models/producto.dart';
import '../models/categoria.dart';
import '../services/api_service.dart';
import '../widgets/product_card.dart';
import '../widgets/empty_state.dart';
import 'product_form_screen.dart';
import 'product_detail_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  final ApiService _api = ApiService();

  List<Producto> _productos = [];
  bool _isLoading = true;
  String _selectedCategoria = 'Todas';
  String? _sortBy;

  List<String> get _categorias => ['Todas', ...Categoria.nombres];

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() => setState(() {}));
    _loadProductos();
  }

  @override
  void dispose() {
    _searchFocus.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProductos() async {
    setState(() => _isLoading = true);
    try {
      final results = await _api.getProductos(
        search: _searchController.text.isNotEmpty ? _searchController.text : null,
        categoria: _selectedCategoria != 'Todas' ? _selectedCategoria : null,
        sortBy: _sortBy == '' ? null : _sortBy,
      );
      if (!mounted) return;
      setState(() { _productos = results; _isLoading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() { _productos = []; _isLoading = false; });
    }
  }

  void _showDeleteConfirmation(Producto producto) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Eliminar Producto', style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold)),
        message: Text('¿Eliminar "${producto.nombre}" del inventario?', style: const TextStyle(fontFamily: 'Outfit')),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _api.deleteProducto(producto.id!);
                _loadProductos();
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
        middle: const Text('Inventario', style: TextStyle(color: Color(0xFF2B231E), fontWeight: FontWeight.bold, fontSize: 20, fontFamily: 'Outfit')),
      ),
      child: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 24.0, right: 24.0, top: 12.0, bottom: 4.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: const Color(0xFFFF7A00).withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: CupertinoTextField(
                      controller: _searchController,
                      focusNode: _searchFocus,
                      onChanged: (_) => _loadProductos(),
                      placeholder: 'Buscar producto...',
                      placeholderStyle: const TextStyle(color: Color(0xFF8C847E), fontSize: 14, fontFamily: 'Outfit'),
                      suffix: const Padding(padding: EdgeInsets.only(right: 16.0), child: Icon(CupertinoIcons.search, color: Color(0xFFFF7A00))),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _searchFocus.hasFocus ? const Color(0xFFFF7A00) : const Color(0xFFFF7A00).withOpacity(0.12),
                          width: _searchFocus.hasFocus ? 1.5 : 1.0,
                        ),
                      ),
                      style: const TextStyle(fontSize: 15, color: Color(0xFF2B231E), fontFamily: 'Outfit'),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 4.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: SizedBox(
                      height: 36,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _categorias.length,
                        itemBuilder: (context, index) {
                          final cat = _categorias[index];
                          final isSelected = cat == _selectedCategoria;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () { setState(() => _selectedCategoria = cat); _loadProductos(); },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFFFF7A00) : Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFFFF7A00).withOpacity(0.2)),
                                ),
                                child: Text(cat, style: TextStyle(fontFamily: 'Outfit', fontSize: 12, fontWeight: FontWeight.w600, color: isSelected ? Colors.white : const Color(0xFF2B231E))),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 4.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: CupertinoSegmentedControl<String>(
                      groupValue: _sortBy ?? 'reciente',
                      selectedColor: const Color(0xFFFF7A00),
                      unselectedColor: Colors.white,
                      borderColor: const Color(0xFFFF7A00).withOpacity(0.2),
                      children: const {
                        'reciente': Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('Reciente', style: TextStyle(fontFamily: 'Outfit', fontSize: 12, fontWeight: FontWeight.w600))),
                        'precio_desc': Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('Precio ↓', style: TextStyle(fontFamily: 'Outfit', fontSize: 12, fontWeight: FontWeight.w600))),
                        'nombre': Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('A-Z', style: TextStyle(fontFamily: 'Outfit', fontSize: 12, fontWeight: FontWeight.w600))),
                      },
                      onValueChanged: (String val) { setState(() => _sortBy = val == 'reciente' ? null : val); _loadProductos(); },
                    ),
                  ),
                ),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CupertinoActivityIndicator())
                      : _productos.isEmpty
                          ? EmptyState(
                              icon: CupertinoIcons.bag,
                              title: 'No hay productos',
                              subtitle: 'Agrega tu primer producto al inventario',
                              actionLabel: 'Agregar producto',
                              onAction: () {
                                Navigator.push(context, CupertinoPageRoute(builder: (context) => const ProductFormScreen())).then((_) => _loadProductos());
                              },
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 80.0),
                              itemCount: _productos.length,
                              physics: const BouncingScrollPhysics(),
                              itemBuilder: (context, index) {
                                final producto = _productos[index];
                                return ProductCard(
                                  producto: producto,
                                  onTap: () {
                                    Navigator.push(context, CupertinoPageRoute(builder: (context) => ProductDetailScreen(producto: producto))).then((_) => _loadProductos());
                                  },
                                  onEdit: () {
                                    Navigator.push(context, CupertinoPageRoute(builder: (context) => ProductFormScreen(producto: producto))).then((_) => _loadProductos());
                                  },
                                  onDelete: () => _showDeleteConfirmation(producto),
                                );
                              },
                            ),
                ),
              ],
            ),
            Positioned(
              bottom: 24, right: 24,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: const Color(0xFFFF7A00).withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: CupertinoButton(
                  padding: EdgeInsets.zero,
                  color: const Color(0xFFFF7A00),
                  borderRadius: BorderRadius.circular(16),
                  onPressed: () => Navigator.push(context, CupertinoPageRoute(builder: (context) => const ProductFormScreen())).then((_) => _loadProductos()),
                  child: const SizedBox(width: 56, height: 56, child: Icon(CupertinoIcons.add, color: Colors.white, size: 28)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

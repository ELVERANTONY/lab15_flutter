import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors, BoxShadow, BoxShape;
import '../services/auth_service.dart';
import '../services/api_service.dart';
import 'profile_screen.dart';
import 'product_form_screen.dart';
import 'product_list_screen.dart';
import 'faq_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _auth = AuthService();
  final ApiService _api = ApiService();

  int _totalCount = 0;
  int _lowStockCount = 0;
  double _totalValue = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMetrics();
  }

  Future<void> _loadMetrics() async {
    try {
      final metrics = await _api.getMetrics();
      if (!mounted) return;
      setState(() {
        _totalCount = (metrics['totalCount'] as num?)?.toInt() ?? 0;
        _lowStockCount = (metrics['lowStockCount'] as num?)?.toInt() ?? 0;
        _totalValue = (metrics['totalValue'] as num?)?.toDouble() ?? 0.0;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _showLogoutDialog() {
    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext context) {
        return CupertinoActionSheet(
          title: const Text('Cerrar Sesión', style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, fontSize: 18)),
          message: const Text('¿Estás seguro que deseas cerrar sesión?', style: TextStyle(fontFamily: 'Outfit', fontSize: 14)),
          actions: [
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () {
                Navigator.of(context).pop();
                _auth.signOut();
                Navigator.of(context).pushAndRemoveUntil(
                  CupertinoPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              },
              child: const Text('Cerrar Sesión', style: TextStyle(fontFamily: 'Outfit')),
            ),
          ],
          cancelButton: CupertinoActionSheetAction(
            child: const Text('Cancelar', style: TextStyle(fontFamily: 'Outfit', color: Color(0xFFFF7A00))),
            onPressed: () => Navigator.of(context).pop(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: const Color(0xFFFFF9F5),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hola, ${_auth.userName} 👋', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF2B231E), letterSpacing: -0.5, fontFamily: 'Outfit')),
                      const SizedBox(height: 6),
                      const Text('Panel de inventario', style: TextStyle(fontSize: 14, color: Color(0xFF70655E), fontFamily: 'Outfit')),
                    ],
                  ),
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFFFF2E6),
                      boxShadow: [BoxShadow(color: const Color(0xFFFF7A00).withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4))],
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(CupertinoIcons.person_fill, color: Color(0xFFFF7A00), size: 24),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (_isLoading)
                const Center(child: Padding(padding: EdgeInsets.all(20), child: CupertinoActivityIndicator()))
              else
                Row(
                  children: [
                    Expanded(child: _buildMetricCard(icon: CupertinoIcons.bag, label: 'Productos', value: '$_totalCount', color: const Color(0xFF007AFF), bgColor: const Color(0xFFE5F1FF))),
                    const SizedBox(width: 12),
                    Expanded(child: _buildMetricCard(icon: CupertinoIcons.exclamationmark_triangle, label: 'Stock bajo', value: '$_lowStockCount', color: const Color(0xFFFF4A4A), bgColor: const Color(0xFFFFECEC))),
                    const SizedBox(width: 12),
                    Expanded(child: _buildMetricCard(icon: CupertinoIcons.money_dollar, label: 'Valor total', value: '\$${_totalValue.toStringAsFixed(0)}', color: const Color(0xFF34C759), bgColor: const Color(0xFFE8F9ED))),
                  ],
                ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildMenuCard(icon: CupertinoIcons.person, iconColor: const Color(0xFFFF7A00), iconBgColor: const Color(0xFFFFF2E6), title: 'Mi Perfil', subtitle: 'Ver y editar tu información', onTap: () {
                      Navigator.push(context, CupertinoPageRoute(builder: (context) => const ProfileScreen())).then((_) => setState(() {}));
                    }),
                    const SizedBox(height: 16),
                    _buildMenuCard(icon: CupertinoIcons.plus_square, iconColor: const Color(0xFF34C759), iconBgColor: const Color(0xFFE8F9ED), title: 'Registrar Producto', subtitle: 'Agrega un nuevo producto al inventario', onTap: () {
                      Navigator.push(context, CupertinoPageRoute(builder: (context) => const ProductFormScreen())).then((_) => _loadMetrics());
                    }),
                    const SizedBox(height: 16),
                    _buildMenuCard(icon: CupertinoIcons.list_bullet, iconColor: const Color(0xFF007AFF), iconBgColor: const Color(0xFFE5F1FF), title: 'Listar Productos', subtitle: 'Ver todos los productos del inventario', onTap: () {
                      Navigator.push(context, CupertinoPageRoute(builder: (context) => const ProductListScreen())).then((_) => _loadMetrics());
                    }),
                    const SizedBox(height: 16),
                    _buildMenuCard(icon: CupertinoIcons.question_circle, iconColor: const Color(0xFFFFB900), iconBgColor: const Color(0xFFFFF9E6), title: 'Preguntas Frecuentes', subtitle: 'Resuelve tus dudas', onTap: () {
                      Navigator.push(context, CupertinoPageRoute(builder: (context) => const FaqScreen()));
                    }),
                    const SizedBox(height: 16),
                    _buildMenuCard(icon: CupertinoIcons.square_arrow_right, iconColor: const Color(0xFFFF4A4A), iconBgColor: const Color(0xFFFFECEC), title: 'Cerrar Sesión', subtitle: 'Salir de la aplicación', onTap: _showLogoutDialog),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard({required IconData icon, required String label, required String value, required Color color, required Color bgColor}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: color.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Column(children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: 18)),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color, fontFamily: 'Outfit')),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF70655E), fontFamily: 'Outfit'), textAlign: TextAlign.center),
      ]),
    );
  }

  Widget _buildMenuCard({required IconData icon, required Color iconColor, required Color iconBgColor, required String title, required String subtitle, required VoidCallback onTap}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: const Color(0xFFFF7A00).withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        borderRadius: BorderRadius.circular(20),
        onPressed: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(children: [
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: iconBgColor, borderRadius: BorderRadius.circular(16)), child: Icon(icon, color: iconColor, size: 24)),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2B231E), fontFamily: 'Outfit')),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF70655E), fontFamily: 'Outfit')),
            ])),
            const Icon(CupertinoIcons.chevron_forward, color: Color(0xFF91857D), size: 14),
          ]),
        ),
      ),
    );
  }
}

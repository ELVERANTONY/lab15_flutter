import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors, BoxShadow, BoxShape;
import '../services/auth_service.dart';
import '../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _auth = AuthService();
  final ApiService _api = ApiService();
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  bool _isSaving = false;
  String _userEmail = '';

  @override
  void initState() {
    super.initState();
    _nameController.text = _auth.userName;
    _userEmail = _auth.userEmail;
    _nameFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _nameController.dispose();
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

  Future<void> _saveChanges() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showAlertDialog('Campo obligatorio', 'El nombre no puede estar vacío.');
      return;
    }

    setState(() => _isSaving = true);
    try {
      await _auth.updateDisplayName(name);
      await _api.updateProfile(name);
      if (!mounted) return;
      showCupertinoDialog(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text('Perfil Actualizado', style: TextStyle(fontFamily: 'Outfit')),
          content: const Padding(
            padding: EdgeInsets.only(top: 8.0),
            child: Text('Nombre actualizado correctamente.', style: TextStyle(fontFamily: 'Outfit')),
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
      _showAlertDialog('Error', 'No se pudo actualizar el perfil.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: const Color(0xFFFFF9F5),
      child: Column(
        children: [
          Container(
            color: const Color(0xFFFF7A00),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => Navigator.pop(context),
                        child: const Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(CupertinoIcons.back, color: Colors.white, size: 26),
                          Text('Atrás', style: TextStyle(color: Colors.white, fontSize: 16, fontFamily: 'Outfit')),
                        ]),
                      ),
                    ),
                    const Text('Mi Perfil', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20, fontFamily: 'Outfit')),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: 60,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF7A00),
                          borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
                        ),
                      ),
                      Positioned(
                        top: -20,
                        child: Container(
                          width: 120, height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFFFF2E6),
                            border: Border.all(color: Colors.white, width: 4),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 15, offset: const Offset(0, 8))],
                          ),
                          child: const Icon(CupertinoIcons.person_fill, size: 56, color: Color(0xFFFF7A00)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 80),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Correo electrónico', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2B231E), fontFamily: 'Outfit')),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F0EC),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(_userEmail, style: const TextStyle(fontSize: 15, color: Color(0xFF8C847E), fontFamily: 'Outfit')),
                        ),
                        const SizedBox(height: 20),
                        const Text('Nombre', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2B231E), fontFamily: 'Outfit')),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [BoxShadow(color: const Color(0xFFFF7A00).withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
                          ),
                          child: CupertinoTextField(
                            controller: _nameController,
                            focusNode: _nameFocus,
                            placeholder: 'Tu nombre',
                            placeholderStyle: const TextStyle(color: Color(0xFF8C847E), fontSize: 14, fontFamily: 'Outfit'),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _nameFocus.hasFocus ? const Color(0xFFFF7A00) : const Color(0xFFFF7A00).withOpacity(0.12),
                                width: _nameFocus.hasFocus ? 1.5 : 1.0,
                              ),
                            ),
                            style: const TextStyle(fontSize: 15, color: Color(0xFF2B231E), fontFamily: 'Outfit'),
                          ),
                        ),
                        const SizedBox(height: 48),
                        SizedBox(
                          width: double.infinity, height: 56,
                          child: CupertinoButton(
                            padding: EdgeInsets.zero,
                            color: const Color(0xFFFF7A00),
                            borderRadius: BorderRadius.circular(16),
                            onPressed: _isSaving ? null : _saveChanges,
                            child: _isSaving
                                ? const CupertinoActivityIndicator(color: Colors.white)
                                : const Text('Guardar Cambios', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Outfit')),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

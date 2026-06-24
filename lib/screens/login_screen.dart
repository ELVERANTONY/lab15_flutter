import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/header_wave.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscureText = true;
  bool _rememberMe = false;
  bool _isLoading = false;

  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  final AuthService _auth = AuthService();
  final ApiService _api = ApiService();

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(() => setState(() {}));
    _passwordFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _emailController.dispose();
    _passwordController.dispose();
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
            child: const Text('OK',
                style: TextStyle(fontFamily: 'Outfit', color: Color(0xFFFF7A00))),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogin() async {
    setState(() => _isLoading = true);

    try {
      if (!ApiService.devMode) {
        final email = _emailController.text.trim();
        final password = _passwordController.text.trim();
        if (email.isEmpty || password.isEmpty) {
          _showAlertDialog('Campos vacíos', 'Ingresa tu correo y contraseña.');
          setState(() => _isLoading = false);
          return;
        }
        await _auth.signIn(email, password);
        await _api.registerUser(email, email.split('@').first);
      } else {
        await _api.registerUser('dev@local.dev', 'Desarrollador');
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        CupertinoPageRoute(builder: (context) => const HomeScreen()),
      );
    } on FirebaseAuthException catch (e) {
      String msg = 'Error al iniciar sesión';
      if (e.code == 'user-not-found') msg = 'No existe una cuenta con este correo.';
      else if (e.code == 'wrong-password') msg = 'Contraseña incorrecta.';
      else if (e.code == 'invalid-email') msg = 'Correo electrónico inválido.';
      else if (e.code == 'too-many-requests') msg = 'Demasiados intentos. Intenta más tarde.';
      else msg = e.message ?? msg;
      if (!mounted) return;
      _showAlertDialog('Error de inicio de sesión', msg);
    } catch (e) {
      if (!mounted) return;
      if (e is FormatException || e.toString().contains('Firebase')) {
        _showAlertDialog('Error de Firebase', 'Firebase no configurado. Usando modo desarrollo.');
        if (mounted) setState(() => _isLoading = false);
        return;
      }
      _showAlertDialog('Error', e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleRegister() async {
    setState(() => _isLoading = true);

    try {
      if (!ApiService.devMode) {
        final email = _emailController.text.trim();
        final password = _passwordController.text.trim();
        if (email.isEmpty || password.isEmpty) {
          _showAlertDialog('Campos vacíos', 'Ingresa correo y contraseña.');
          setState(() => _isLoading = false);
          return;
        }
        if (password.length < 6) {
          _showAlertDialog('Contraseña débil', 'Debe tener al menos 6 caracteres.');
          setState(() => _isLoading = false);
          return;
        }
        await _auth.register(email, password);
        await _api.registerUser(email, email.split('@').first);
      } else {
        await _api.registerUser('dev@local.dev', 'Desarrollador');
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        CupertinoPageRoute(builder: (context) => const HomeScreen()),
      );
    } on FirebaseAuthException catch (e) {
      String msg = 'Error al registrarse';
      if (e.code == 'email-already-in-use') msg = 'Este correo ya está registrado.';
      else if (e.code == 'invalid-email') msg = 'Correo electrónico inválido.';
      else if (e.code == 'weak-password') msg = 'La contraseña es muy débil.';
      else msg = e.message ?? msg;
      if (!mounted) return;
      _showAlertDialog('Error de registro', msg);
    } catch (e) {
      if (!mounted) return;
      _showAlertDialog('Error', e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: const Color(0xFFFFF9F5),
      child: SingleChildScrollView(
        child: Stack(
          children: [
            const HeaderWaveWidget(height: 280),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 90),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF2E6),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF7A00).withOpacity(0.15),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Icon(
                        CupertinoIcons.bag,
                        size: 56,
                        color: Color(0xFFFF7A00),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Gestor de Inventario',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2B231E),
                      letterSpacing: -0.5,
                      fontFamily: 'Outfit',
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Inicia sesión para continuar',
                    style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFF70655E),
                      fontFamily: 'Outfit',
                    ),
                  ),
                  const SizedBox(height: 40),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF7A00).withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: CupertinoTextField(
                      controller: _emailController,
                      focusNode: _emailFocus,
                      keyboardType: TextInputType.emailAddress,
                      placeholder: 'Correo electrónico',
                      placeholderStyle: const TextStyle(color: Color(0xFF8C847E), fontSize: 14, fontFamily: 'Outfit'),
                      prefix: const Padding(
                        padding: EdgeInsets.only(left: 16.0),
                        child: Icon(CupertinoIcons.person, color: Color(0xFFFF7A00), size: 22),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _emailFocus.hasFocus ? const Color(0xFFFF7A00) : const Color(0xFFFF7A00).withOpacity(0.12),
                          width: _emailFocus.hasFocus ? 1.5 : 1.0,
                        ),
                      ),
                      style: const TextStyle(fontFamily: 'Outfit', fontSize: 15, color: Color(0xFF2B231E)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF7A00).withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: CupertinoTextField(
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      obscureText: _obscureText,
                      placeholder: 'Contraseña',
                      placeholderStyle: const TextStyle(color: Color(0xFF8C847E), fontSize: 14, fontFamily: 'Outfit'),
                      prefix: const Padding(
                        padding: EdgeInsets.only(left: 16.0),
                        child: Icon(CupertinoIcons.lock, color: Color(0xFFFF7A00), size: 22),
                      ),
                      suffix: CupertinoButton(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        onPressed: () => setState(() => _obscureText = !_obscureText),
                        child: Icon(
                          _obscureText ? CupertinoIcons.eye : CupertinoIcons.eye_slash,
                          color: const Color(0xFFFF7A00), size: 22,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _passwordFocus.hasFocus ? const Color(0xFFFF7A00) : const Color(0xFFFF7A00).withOpacity(0.12),
                          width: _passwordFocus.hasFocus ? 1.5 : 1.0,
                        ),
                      ),
                      style: const TextStyle(fontFamily: 'Outfit', fontSize: 15, color: Color(0xFF2B231E)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => setState(() => _rememberMe = !_rememberMe),
                        child: Row(
                          children: [
                            CupertinoSwitch(
                              value: _rememberMe,
                              activeColor: const Color(0xFFFF7A00),
                              onChanged: (value) => setState(() => _rememberMe = value),
                            ),
                            const SizedBox(width: 8),
                            const Text('Recordarme', style: TextStyle(fontSize: 13, color: Color(0xFF70655E), fontFamily: 'Outfit')),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _showAlertDialog('Recuperar contraseña', 'Función no disponible en esta versión.'),
                        child: const Text('¿Olvidaste tu contraseña?', style: TextStyle(fontSize: 13, color: Color(0xFFFF7A00), fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity, height: 56,
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      color: const Color(0xFFFF7A00),
                      borderRadius: BorderRadius.circular(16),
                      onPressed: _isLoading ? null : _handleLogin,
                      child: _isLoading
                          ? const CupertinoActivityIndicator(color: Colors.white)
                          : const Text('Iniciar Sesión', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Outfit')),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity, height: 56,
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      borderRadius: BorderRadius.circular(16),
                      onPressed: _isLoading ? null : _handleRegister,
                      child: const Text('Crear cuenta nueva', style: TextStyle(color: Color(0xFFFF7A00), fontSize: 15, fontWeight: FontWeight.w600, fontFamily: 'Outfit')),
                    ),
                  ),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

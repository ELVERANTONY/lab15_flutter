import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import '../models/producto.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  static const String _baseUrl = 'http://localhost:3000/api';
  // false = Firebase Auth real, true = modo desarrollo con X-User-UID
  static bool devMode = false;
  static const String _devUid = 'dev-user-001';

  Future<String> _getToken() async {
    if (devMode) return _devUid;
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');
      final token = await user.getIdToken();
      if (token == null) throw Exception('No se pudo obtener el token');
      return token;
    } catch (_) {
      devMode = true;
      return _devUid;
    }
  }

  Future<Map<String, String>> get _authHeaders async {
    final token = await _getToken();
    if (devMode) {
      return {
        'Content-Type': 'application/json',
        'X-User-UID': token,
      };
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Registrar usuario en backend tras Firebase Auth
  Future<void> registerUser(String email, String nombre) async {
    final headers = await _authHeaders;
    final resp = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: headers,
      body: jsonEncode({'email': email, 'nombre': nombre}),
    );
    final data = jsonDecode(resp.body);
    if (!data['success']) throw Exception(data['error']);
  }

  // Obtener perfil del usuario
  Future<Map<String, dynamic>> getProfile() async {
    final headers = await _authHeaders;
    final resp = await http.get(
      Uri.parse('$_baseUrl/auth/profile'),
      headers: headers,
    );
    final data = jsonDecode(resp.body);
    if (!data['success']) throw Exception(data['error']);
    return data['data'];
  }

  // Actualizar perfil
  Future<void> updateProfile(String nombre) async {
    final headers = await _authHeaders;
    final resp = await http.put(
      Uri.parse('$_baseUrl/auth/profile'),
      headers: headers,
      body: jsonEncode({'nombre': nombre}),
    );
    final data = jsonDecode(resp.body);
    if (!data['success']) throw Exception(data['error']);
  }

  // Obtener métricas del dashboard
  Future<Map<String, dynamic>> getMetrics() async {
    final headers = await _authHeaders;
    final resp = await http.get(
      Uri.parse('$_baseUrl/productos/metrics'),
      headers: headers,
    );
    final data = jsonDecode(resp.body);
    if (!data['success']) throw Exception(data['error']);
    return data['data'];
  }

  // Listar productos
  Future<List<Producto>> getProductos({
    String? search,
    String? categoria,
    String? sortBy,
  }) async {
    final queryParams = <String, String>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (categoria != null && categoria.isNotEmpty && categoria != 'Todas') {
      queryParams['categoria'] = categoria;
    }
    if (sortBy != null) queryParams['sortBy'] = sortBy;

    final uri = Uri.parse('$_baseUrl/productos')
        .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);
    final headers = await _authHeaders;
    final resp = await http.get(uri, headers: headers);
    final data = jsonDecode(resp.body);
    if (!data['success']) throw Exception(data['error']);

    return (data['data'] as List).map((json) {
      return Producto(
        id: json['id'] as int,
        nombre: json['nombre'] as String,
        descripcion: json['descripcion'] as String? ?? '',
        precio: double.parse(json['precio'].toString()),
        stock: json['stock'] as int,
        categoria: json['categoria'] as String? ?? 'Otros',
        imagenUrl: json['imagen_url'] as String?,
        createdAt: json['created_at'] as String?,
        updatedAt: json['updated_at'] as String?,
      );
    }).toList();
  }

  // Obtener producto por ID
  Future<Producto> getProducto(int id) async {
    final headers = await _authHeaders;
    final resp = await http.get(
      Uri.parse('$_baseUrl/productos/$id'),
      headers: headers,
    );
    final data = jsonDecode(resp.body);
    if (!data['success']) throw Exception(data['error']);

    final json = data['data'];
    return Producto(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String? ?? '',
      precio: double.parse(json['precio'].toString()),
      stock: json['stock'] as int,
      categoria: json['categoria'] as String? ?? 'Otros',
      imagenUrl: json['imagen_url'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  // Crear producto
  Future<Producto> createProducto(Producto p) async {
    final headers = await _authHeaders;
    final resp = await http.post(
      Uri.parse('$_baseUrl/productos'),
      headers: headers,
      body: jsonEncode({
        'nombre': p.nombre,
        'descripcion': p.descripcion,
        'precio': p.precio,
        'stock': p.stock,
        'categoria': p.categoria,
        'imagenUrl': p.imagenUrl,
      }),
    );
    final data = jsonDecode(resp.body);
    if (!data['success']) throw Exception(data['error'] ?? 'Error al crear');

    final json = data['data'];
    return Producto(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String? ?? '',
      precio: double.parse(json['precio'].toString()),
      stock: json['stock'] as int,
      categoria: json['categoria'] as String? ?? 'Otros',
      imagenUrl: json['imagen_url'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  // Actualizar producto
  Future<Producto> updateProducto(Producto p) async {
    final headers = await _authHeaders;
    final resp = await http.put(
      Uri.parse('$_baseUrl/productos/${p.id}'),
      headers: headers,
      body: jsonEncode({
        'nombre': p.nombre,
        'descripcion': p.descripcion,
        'precio': p.precio,
        'stock': p.stock,
        'categoria': p.categoria,
        'imagenUrl': p.imagenUrl,
      }),
    );
    final data = jsonDecode(resp.body);
    if (!data['success']) throw Exception(data['error'] ?? 'Error al actualizar');

    final json = data['data'];
    return Producto(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String? ?? '',
      precio: double.parse(json['precio'].toString()),
      stock: json['stock'] as int,
      categoria: json['categoria'] as String? ?? 'Otros',
      imagenUrl: json['imagen_url'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  // Eliminar producto
  Future<void> deleteProducto(int id) async {
    final headers = await _authHeaders;
    final resp = await http.delete(
      Uri.parse('$_baseUrl/productos/$id'),
      headers: headers,
    );
    final data = jsonDecode(resp.body);
    if (!data['success']) throw Exception(data['error']);
  }

  // Modo desarrollo sin Firebase: enviar UID manual
  static Future<Map<String, String>> devHeaders(String uid) async {
    return {'Content-Type': 'application/json', 'X-User-UID': uid};
  }
}

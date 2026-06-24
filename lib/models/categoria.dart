class Categoria {
  final int? id;
  final String nombre;
  final String icono;

  const Categoria({
    this.id,
    required this.nombre,
    required this.icono,
  });

  static const List<Categoria> categoriasPredeterminadas = [
    Categoria(nombre: 'Electrónica', icono: 'device_laptop'),
    Categoria(nombre: 'Ropa', icono: 'tag'),
    Categoria(nombre: 'Alimentos', icono: 'cart'),
    Categoria(nombre: 'Hogar', icono: 'house'),
    Categoria(nombre: 'Deportes', icono: 'star'),
    Categoria(nombre: 'Libros', icono: 'book'),
    Categoria(nombre: 'Juguetes', icono: 'game_controller'),
    Categoria(nombre: 'Otros', icono: 'bag'),
  ];

  static List<String> get nombres =>
      categoriasPredeterminadas.map((c) => c.nombre).toList();
}

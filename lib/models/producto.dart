/// Modelo de datos que representa un registro de la tabla `productos`.
class Producto {
  /// Identificador único autoincremental.
  /// Es `null` cuando el producto aún no se ha guardado en la base de datos.
  final int? id;
  final String nombre;
  final String descripcion;
  final double precio;
  final int cantidad;

  const Producto({
    this.id,
    required this.nombre,
    this.descripcion = '',
    required this.precio,
    required this.cantidad,
  });

  /// Convierte el objeto en un mapa para insertarlo o actualizarlo en SQLite.
  /// Si el producto es nuevo (`id == null`) no se envía el identificador,
  /// para que SQLite lo genere automáticamente (AUTOINCREMENT).
  Map<String, dynamic> toMap() {
    final mapa = <String, dynamic>{
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'cantidad': cantidad,
    };
    if (id != null) {
      mapa['id'] = id;
    }
    return mapa;
  }

  /// Crea un [Producto] a partir de un registro (fila) obtenido de SQLite.
  factory Producto.fromMap(Map<String, dynamic> mapa) {
    return Producto(
      id: mapa['id'] as int?,
      nombre: mapa['nombre'] as String,
      descripcion: (mapa['descripcion'] as String?) ?? '',
      // SQLite puede devolver un REAL como int (p. ej. 4 en lugar de 4.0),
      // por eso se convierte mediante num.
      precio: (mapa['precio'] as num).toDouble(),
      cantidad: mapa['cantidad'] as int,
    );
  }

  /// Devuelve una copia del producto reemplazando solo los valores indicados.
  /// Se utiliza, por ejemplo, al editar un producto existente.
  Producto copyWith({
    int? id,
    String? nombre,
    String? descripcion,
    double? precio,
    int? cantidad,
  }) {
    return Producto(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      precio: precio ?? this.precio,
      cantidad: cantidad ?? this.cantidad,
    );
  }

  @override
  String toString() {
    return 'Producto(id: $id, nombre: $nombre, descripcion: $descripcion, '
        'precio: $precio, cantidad: $cantidad)';
  }
}

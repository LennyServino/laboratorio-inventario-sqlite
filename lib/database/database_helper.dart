import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/producto.dart';

/// Excepción propia que se lanza cuando falla una operación de base de datos.
class BaseDatosException implements Exception {
  final String mensaje;
  final Object? error;

  const BaseDatosException(this.mensaje, [this.error]);

  @override
  String toString() => 'BaseDatosException: $mensaje (${error ?? ''})';
}

/// Administrador de la base de datos local SQLite.
///
/// Implementa el patrón Singleton: existe una única instancia de esta clase
/// y, por lo tanto, una única conexión a la base de datos en toda la app.
class DatabaseHelper {
  static const String nombreBaseDatos = 'inventario.db';
  static const int versionBaseDatos = 1;
  static const String tablaProductos = 'productos';

  // Constructor privado: impide crear instancias desde fuera de la clase.
  DatabaseHelper._privado();

  /// Única instancia de la clase (Singleton).
  static final DatabaseHelper instancia = DatabaseHelper._privado();

  /// Conexión a la base de datos; se abre solo la primera vez que se necesita.
  static Database? _database;

  /// Getter que devuelve la conexión, abriéndola si aún no existe.
  Future<Database> get database async {
    _database ??= await _abrirBaseDatos();
    return _database!;
  }

  /// Obtiene la ruta de bases de datos del dispositivo, construye la ruta
  /// completa del archivo inventario.db y abre (o crea) la base de datos.
  Future<Database> _abrirBaseDatos() async {
    final rutaBases = await getDatabasesPath();
    final rutaCompleta = join(rutaBases, nombreBaseDatos);

    return openDatabase(
      rutaCompleta,
      version: versionBaseDatos,
      onCreate: _crearTablas,
    );
  }

  /// Se ejecuta automáticamente solo cuando el archivo inventario.db no existe
  /// (primer arranque de la aplicación). Crea la tabla productos.
  Future<void> _crearTablas(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tablaProductos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        descripcion TEXT,
        precio REAL NOT NULL CHECK (precio >= 0),
        cantidad INTEGER NOT NULL CHECK (cantidad >= 0)
      )
    ''');
  }

  // ---------------------------------------------------------------------------
  // OPERACIONES CRUD
  // ---------------------------------------------------------------------------

  /// CREATE: inserta un producto nuevo y devuelve el id generado por SQLite.
  ///
  /// No se envía el id: toMap() lo omite cuando es null y aquí se elimina
  /// por seguridad, para que SQLite lo asigne con AUTOINCREMENT.
  Future<int> insertarProducto(Producto producto) async {
    try {
      final db = await database;
      final datos = producto.toMap()..remove('id');
      return await db.insert(tablaProductos, datos);
    } catch (e) {
      throw BaseDatosException('No se pudo guardar el producto.', e);
    }
  }

  /// READ: devuelve todos los productos ordenados alfabéticamente por nombre.
  Future<List<Producto>> obtenerProductos() async {
    try {
      final db = await database;
      final filas = await db.query(
        tablaProductos,
        orderBy: 'nombre COLLATE NOCASE ASC',
      );
      return filas.map(Producto.fromMap).toList();
    } catch (e) {
      throw BaseDatosException('No se pudieron cargar los productos.', e);
    }
  }

  /// UPDATE: actualiza el producto identificado por su id.
  /// Devuelve la cantidad de filas afectadas (1 si se actualizó, 0 si no existía).
  Future<int> actualizarProducto(Producto producto) async {
    if (producto.id == null) {
      throw const BaseDatosException(
        'No se puede actualizar un producto sin identificador.',
      );
    }
    try {
      final db = await database;
      return await db.update(
        tablaProductos,
        producto.toMap(),
        where: 'id = ?',
        whereArgs: [producto.id],
      );
    } catch (e) {
      throw BaseDatosException('No se pudo actualizar el producto.', e);
    }
  }

  /// DELETE: elimina únicamente el producto con el id indicado.
  /// Devuelve la cantidad de filas afectadas (1 si se eliminó, 0 si no existía).
  Future<int> eliminarProducto(int id) async {
    try {
      final db = await database;
      return await db.delete(tablaProductos, where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      throw BaseDatosException('No se pudo eliminar el producto.', e);
    }
  }
}

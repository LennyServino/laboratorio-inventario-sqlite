import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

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
}

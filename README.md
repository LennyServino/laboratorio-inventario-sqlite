# Laboratorio: Aplicación móvil Inventario con base de datos local SQLite

| | |
|---|---|
| **Laboratorio** | E5_A1 – Laboratorio App con base de datos local |
| **Estudiante** | Lenny Alexander Servino Henriquez |
| **Carné** | 29-3819-2021 |
| **Asignatura** | Técnicas de Calidad de Software |
| **Tecnología** | Flutter, Dart y SQLite |
| **Plataforma** | Android |

---

## 1. Objetivo del proyecto

Desarrollar una aplicación móvil denominada **Inventario**, utilizando Flutter y SQLite como sistema de almacenamiento local. El proyecto aplica buenas prácticas de programación, organización del código por responsabilidades, validación de datos, manejo de errores, pruebas funcionales y documentación técnica.

## 2. Descripción de la aplicación

**Inventario** permite administrar productos mediante operaciones CRUD (crear, consultar, actualizar y eliminar). La información se guarda en una base de datos SQLite local (`inventario.db`), por lo que los registros permanecen disponibles aunque la aplicación se cierre completamente y se vuelva a abrir.

Cada producto (entidad `Producto`) contiene:

| Campo | Tipo | Descripción |
|---|---|---|
| `id` | INTEGER | Identificador único autoincremental |
| `nombre` | TEXT | Nombre del producto (obligatorio) |
| `descripcion` | TEXT | Descripción del producto (opcional) |
| `precio` | REAL | Precio del producto (≥ 0) |
| `cantidad` | INTEGER | Cantidad disponible (≥ 0) |

**Funcionalidades principales:**

- Creación automática de la base de datos `inventario.db` y de la tabla `productos` en el primer arranque.
- Listado de productos en tarjetas, ordenado alfabéticamente por nombre.
- Mensaje «No hay productos registrados» cuando la lista está vacía.
- Indicador de carga mientras se consultan los datos y pantalla de error con opción de reintentar.
- Formulario único para registrar y editar productos (botón **Guardar** o **Actualizar** según el caso).
- Validación de campos con mensajes debajo de cada campo.
- Eliminación con diálogo de confirmación (Cancelar / Eliminar).
- Mensajes de confirmación mediante SnackBar: «Producto guardado», «Producto actualizado» y «Producto eliminado».
- Mensajes de error comprensibles cuando falla una operación de base de datos.
- Si la descripción está vacía, el listado muestra «Sin descripción».

## 3. Tecnologías utilizadas

| Tecnología | Versión utilizada | Referencia de la guía |
|---|---|---|
| Flutter (canal stable) | 3.47.0 | 3.44.8 |
| Dart | 3.13.0 | 3.12.2 |
| sqflite | ^2.4.6 | ^2.4.6 |
| path | ^1.9.1 | ^1.9.1 |
| Base de datos | SQLite | SQLite |
| Plataforma | Android (emulador) | Android o iOS |
| IDE | Visual Studio Code | Android Studio o VS Code |
| Control de versiones | Git y GitHub | Git y GitHub |

> Se utilizó una versión estable de Flutter/Dart más reciente que la versión de referencia; el proyecto es compatible y `flutter analyze` no reporta problemas.

## 4. Requisitos para ejecutar el proyecto

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (canal stable, 3.44.8 o superior).
- Android Studio con Android SDK instalado (para las herramientas de Android y el emulador).
- Un emulador Android configurado o un dispositivo Android físico con la depuración USB activada.
- Visual Studio Code con las extensiones **Flutter** y **Dart** (o Android Studio).
- Git.

Verificar el entorno con:

```bash
flutter doctor
```

> La aplicación está configurada solo para Android. No se ejecuta en Windows ni Web, ya que `sqflite` requiere configuración adicional en esas plataformas.

## 5. Instrucciones de instalación

1. Clonar el repositorio:

   ```bash
   git clone https://github.com/LennyServino/laboratorio-inventario-sqlite.git
   cd laboratorio-inventario-sqlite
   ```

2. Descargar las dependencias:

   ```bash
   flutter pub get
   ```

3. (Opcional) Verificar que el código no tenga problemas:

   ```bash
   flutter analyze
   ```

## 6. Instrucciones para ejecutar la aplicación

1. Iniciar un emulador Android o conectar un dispositivo físico.
2. Verificar que el dispositivo sea reconocido:

   ```bash
   flutter devices
   ```

3. Ejecutar la aplicación:

   ```bash
   flutter run
   ```

   En Visual Studio Code también se puede seleccionar el dispositivo en la barra inferior y presionar **F5**.

4. Ejecutar las pruebas automatizadas:

   ```bash
   flutter test
   ```

## 7. Estructura de carpetas

```text
laboratorio-inventario-sqlite/
├── android/                              # Proyecto nativo Android
├── lib/
│   ├── main.dart                         # Configuración e inicio de la aplicación
│   ├── models/
│   │   └── producto.dart                 # Modelo Producto: toMap, fromMap y copyWith
│   ├── database/
│   │   └── database_helper.dart          # Singleton, creación de la BD y operaciones CRUD
│   ├── screens/
│   │   ├── lista_productos_screen.dart   # Visualización y administración del listado
│   │   └── formulario_producto_screen.dart # Registro y actualización de productos
│   ├── widgets/
│   │   └── producto_card.dart            # Tarjeta reutilizable de producto
│   └── utils/
│       └── validadores.dart              # Reglas y mensajes de validación
├── test/
│   ├── widget_test.dart                  # Pruebas del widget ProductoCard
│   └── validadores_test.dart             # Pruebas unitarias de las validaciones
├── docs/
│   ├── matriz_pruebas.md                 # Matriz de pruebas funcionales P01–P16
│   └── evidencias/                       # Capturas E1–E9
├── .gitignore
├── analysis_options.yaml
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

**Separación de responsabilidades:** la interfaz (`screens/` y `widgets/`) no contiene sentencias SQL; solo invoca los métodos de `DatabaseHelper`. Las validaciones están en `utils/validadores.dart` para poder reutilizarlas y probarlas de forma independiente.

## 8. Base de datos y operaciones CRUD implementadas

### Creación de la base de datos

`DatabaseHelper` implementa el patrón **Singleton** (`DatabaseHelper.instancia`), por lo que toda la aplicación comparte una única conexión. La ruta se obtiene con `getDatabasesPath()`, se construye con `join()` y la base se abre con `openDatabase()`. La tabla se crea en `onCreate`, que solo se ejecuta cuando `inventario.db` aún no existe:

```sql
CREATE TABLE productos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre TEXT NOT NULL,
  descripcion TEXT,
  precio REAL NOT NULL CHECK (precio >= 0),
  cantidad INTEGER NOT NULL CHECK (cantidad >= 0)
)
```

### Operaciones

| Operación | Método | Descripción |
|---|---|---|
| **Create** | `insertarProducto(Producto producto)` | Convierte el producto con `toMap()`, lo inserta sin enviar el `id` (lo genera SQLite) y devuelve el identificador generado. |
| **Read** | `obtenerProductos()` | Consulta todos los registros ordenados alfabéticamente por nombre (`nombre COLLATE NOCASE ASC`), los convierte con `Producto.fromMap()` y devuelve una lista. |
| **Update** | `actualizarProducto(Producto producto)` | Actualiza el registro identificado por su `id` usando `where: 'id = ?'` y `whereArgs`. Devuelve la cantidad de filas afectadas. |
| **Delete** | `eliminarProducto(int id)` | Elimina únicamente el registro con el `id` indicado usando `where: 'id = ?'` y `whereArgs`. Devuelve la cantidad de filas afectadas. |

### Buenas prácticas aplicadas

- **Consultas parametrizadas:** se usan `where` y `whereArgs`; nunca se concatenan valores del usuario en sentencias SQL, lo que previene la inyección SQL.
- **Manejo de errores:** cada operación está dentro de `try/catch` y, ante un fallo, lanza una `BaseDatosException` con un mensaje comprensible que la interfaz muestra al usuario.
- **Verificación de `mounted`:** después de cada operación asíncrona se comprueba `mounted` antes de usar el `context` de la pantalla.
- **Doble validación:** el formulario valida los datos antes de guardar y, además, las restricciones `NOT NULL` y `CHECK` de la tabla impiden almacenar valores inválidos.

### Validaciones del formulario

| Campo | Condición | Mensaje |
|---|---|---|
| Nombre | No puede estar vacío | El nombre es obligatorio. |
| Precio | Debe ser numérico | Ingrese un precio numérico. |
| Precio | Debe ser mayor o igual a cero | El precio no puede ser negativo. |
| Cantidad | Debe ser un número entero | Ingrese una cantidad entera válida. |
| Cantidad | Debe ser mayor o igual a cero | La cantidad no puede ser negativa. |
| Descripción | Puede estar vacía | Se muestra «Sin descripción» en el listado. |

## 9. Matriz de pruebas

La matriz con las 16 pruebas funcionales (P01–P16), sus resultados obtenidos, estado y observaciones se encuentra en:

📄 **[docs/matriz_pruebas.md](docs/matriz_pruebas.md)**

Resumen: **16 de 16 pruebas aprobadas**. Además, `flutter analyze` no reporta problemas y las 11 pruebas automatizadas (`flutter test`) pasan correctamente.

## 10. Evidencias

Las capturas de ejecución real de la aplicación se encuentran en **[docs/evidencias/](docs/evidencias/)**:

| Código | Evidencia | Archivos |
|---|---|---|
| E1 | Base de datos funcionando | [E1_base_datos.png](docs/evidencias/E1_base_datos.png) · [E1_codigo_tabla.png](docs/evidencias/E1_codigo_tabla.png) |
| E2 | Registro de productos | [E2_registro_formulario.png](docs/evidencias/E2_registro_formulario.png) · [E2_registro.png](docs/evidencias/E2_registro.png) |
| E3 | Consulta de productos | [E3_consulta.png](docs/evidencias/E3_consulta.png) |
| E4 | Actualización | [E4_actualizacion_antes.png](docs/evidencias/E4_actualizacion_antes.png) · [E4_actualizacion_despues.png](docs/evidencias/E4_actualizacion_despues.png) |
| E5 | Eliminación | [E5_eliminacion.png](docs/evidencias/E5_eliminacion.png) · [E5_eliminacion_despues.png](docs/evidencias/E5_eliminacion_despues.png) |
| E6 | Validaciones | [E6_validaciones.png](docs/evidencias/E6_validaciones.png) · [E6_validaciones_2.png](docs/evidencias/E6_validaciones_2.png) · [E6_descripcion_vacia.png](docs/evidencias/E6_descripcion_vacia.png) |
| E7 | Persistencia | [E7_persistencia_antes.png](docs/evidencias/E7_persistencia_antes.png) · [E7_persistencia_recientes.png](docs/evidencias/E7_persistencia_recientes.png) · [E7_persistencia.png](docs/evidencias/E7_persistencia.png) |
| E8 | Matriz de pruebas | [E8_matriz_pruebas.png](docs/evidencias/E8_matriz_pruebas.png) · [E8_matriz_pruebas_2.png](docs/evidencias/E8_matriz_pruebas_2.png) |
| E9 | Análisis estático y pruebas automatizadas (adicional) | [E9_analyze_test.png](docs/evidencias/E9_analyze_test.png) |

Fecha de realización de las pruebas y evidencias: **01/12/2026**.

## 11. Conclusiones

- **SQLite resultó ser una solución adecuada para almacenar datos localmente** en una aplicación móvil: no requiere servidor ni conexión a Internet, y la prueba de persistencia demostró que los productos se conservan después de cerrar completamente la aplicación y volver a abrirla.
- **Separar el código por responsabilidades facilitó el desarrollo y el mantenimiento,** al mantener el modelo, el acceso a datos, las pantallas, los widgets y las validaciones en carpetas distintas, cada parte se pudo construir, revisar y probar por separado, y la interfaz quedó libre de sentencias SQL.
- **Las consultas parametrizadas con `whereArgs` y el uso de `try/catch` aportan seguridad y robustez:** evitan la inyección SQL y permiten mostrar al usuario mensajes claros en lugar de que la aplicación falle ante un error de base de datos.
- **Validar los datos en dos niveles aumenta la calidad de la información.** Las validaciones del formulario guían al usuario con mensajes específicos y las restricciones `NOT NULL` y `CHECK` de la tabla actúan como una segunda barrera contra datos incorrectos.
- **La matriz de pruebas funcionales permitió verificar de forma ordenada cada requisito.** Ejecutar los 16 casos y respaldarlos con evidencias demostró que la aplicación cumple lo solicitado, y las pruebas automatizadas complementaron la verificación de las validaciones y del componente `ProductoCard`.
- **Registrar el avance con commits descriptivos en Git y GitHub** permitió llevar un historial claro del desarrollo progresivo del proyecto, desde la configuración inicial hasta la documentación de las pruebas.

Por lo que podemos concluir que la implementacion de todas estas herramientas y tecnicas son de gran utilidad para desarrolla aplicaciones móviles de gran nivel, para diferentes entornos y escalables.

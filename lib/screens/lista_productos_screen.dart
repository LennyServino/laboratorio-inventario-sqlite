import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/producto.dart';
import '../widgets/producto_card.dart';
import 'formulario_producto_screen.dart';

/// Pantalla principal: muestra el listado de productos almacenados en SQLite
/// y permite registrar, editar y eliminar productos.
class ListaProductosScreen extends StatefulWidget {
  const ListaProductosScreen({super.key});

  @override
  State<ListaProductosScreen> createState() => _ListaProductosScreenState();
}

class _ListaProductosScreenState extends State<ListaProductosScreen> {
  final DatabaseHelper _db = DatabaseHelper.instancia;

  List<Producto> _productos = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Consultar los productos al iniciar la pantalla.
    _cargarProductos();
  }

  /// Consulta los productos en la base de datos y actualiza el estado.
  Future<void> _cargarProductos() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final productos = await _db.obtenerProductos();
      if (!mounted) return;
      setState(() {
        _productos = productos;
        _cargando = false;
      });
    } on BaseDatosException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.mensaje;
        _cargando = false;
      });
    }
  }

  /// Abre el formulario. Si [producto] es null se registra uno nuevo;
  /// si no, se edita el producto recibido.
  Future<void> _abrirFormulario([Producto? producto]) async {
    // El formulario devuelve el mensaje de éxito al cerrarse,
    // o null si el usuario regresó sin guardar.
    final mensaje = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioProductoScreen(producto: producto),
      ),
    );
    if (mensaje == null) return;

    await _cargarProductos();
    if (!mounted) return;
    _mostrarMensaje(mensaje);
  }

  /// Muestra el diálogo de confirmación y, si el usuario acepta,
  /// elimina el producto.
  Future<void> _confirmarEliminacion(Producto producto) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (contextoDialogo) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text('¿Desea eliminar «${producto.nombre}»?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contextoDialogo, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(contextoDialogo, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    // Si cancela (o cierra el diálogo tocando fuera), no se elimina nada.
    if (confirmado != true) return;

    try {
      await _db.eliminarProducto(producto.id!);
      await _cargarProductos();
      if (!mounted) return;
      _mostrarMensaje('Producto eliminado');
    } on BaseDatosException catch (e) {
      if (!mounted) return;
      _mostrarMensaje(e.mensaje, esError: true);
    }
  }

  void _mostrarMensaje(String mensaje, {bool esError = false}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: esError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventario')),
      body: _construirContenido(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(),
        tooltip: 'Registrar producto',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _construirContenido() {
    // Indicador de carga mientras se consultan los datos.
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    // Manejo visual de errores.
    if (_error != null) {
      return _MensajeCentrado(
        icono: Icons.error_outline,
        colorIcono: Theme.of(context).colorScheme.error,
        texto: _error!,
        accion: FilledButton.icon(
          onPressed: _cargarProductos,
          icon: const Icon(Icons.refresh),
          label: const Text('Reintentar'),
        ),
      );
    }

    // Mensaje de lista vacía.
    if (_productos.isEmpty) {
      return const _MensajeCentrado(
        icono: Icons.inventory_2_outlined,
        texto: 'No hay productos registrados',
      );
    }

    // Listado de productos mediante tarjetas.
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 88),
      itemCount: _productos.length,
      itemBuilder: (context, indice) {
        final producto = _productos[indice];
        return ProductoCard(
          producto: producto,
          onEditar: () => _abrirFormulario(producto),
          onEliminar: () => _confirmarEliminacion(producto),
        );
      },
    );
  }
}

/// Mensaje centrado con un icono, usado para los estados vacío y de error.
class _MensajeCentrado extends StatelessWidget {
  final IconData icono;
  final Color? colorIcono;
  final String texto;
  final Widget? accion;

  const _MensajeCentrado({
    required this.icono,
    required this.texto,
    this.colorIcono,
    this.accion,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 64, color: colorIcono ?? Colors.grey),
            const SizedBox(height: 16),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (accion != null) ...[
              const SizedBox(height: 16),
              accion!,
            ],
          ],
        ),
      ),
    );
  }
}

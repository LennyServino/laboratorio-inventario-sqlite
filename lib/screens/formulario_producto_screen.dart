import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/producto.dart';
import '../utils/validadores.dart';

/// Formulario para registrar un producto nuevo o editar uno existente.
///
/// Si recibe un [producto] funciona en modo edición (botón "Actualizar");
/// si no, funciona en modo registro (botón "Guardar").
class FormularioProductoScreen extends StatefulWidget {
  final Producto? producto;

  const FormularioProductoScreen({super.key, this.producto});

  @override
  State<FormularioProductoScreen> createState() =>
      _FormularioProductoScreenState();
}

class _FormularioProductoScreenState extends State<FormularioProductoScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _db = DatabaseHelper.instancia;

  late final TextEditingController _nombreCtrl;
  late final TextEditingController _descripcionCtrl;
  late final TextEditingController _precioCtrl;
  late final TextEditingController _cantidadCtrl;

  bool _guardando = false;

  bool get _esEdicion => widget.producto != null;

  @override
  void initState() {
    super.initState();
    // En modo edición los campos se llenan con los datos actuales.
    final p = widget.producto;
    _nombreCtrl = TextEditingController(text: p?.nombre ?? '');
    _descripcionCtrl = TextEditingController(text: p?.descripcion ?? '');
    _precioCtrl = TextEditingController(text: p?.precio.toString() ?? '');
    _cantidadCtrl = TextEditingController(text: p?.cantidad.toString() ?? '');
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _descripcionCtrl.dispose();
    _precioCtrl.dispose();
    _cantidadCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    // Ejecuta los validadores de todos los campos. Si alguno falla,
    // se muestran los mensajes bajo cada campo y NO se guarda nada.
    if (!_formKey.currentState!.validate()) return;

    // En este punto los valores ya fueron validados, por eso se usa "!".
    final datos = Producto(
      nombre: _nombreCtrl.text.trim(),
      descripcion: _descripcionCtrl.text.trim(),
      precio: Validadores.convertirPrecio(_precioCtrl.text)!,
      cantidad: Validadores.convertirCantidad(_cantidadCtrl.text)!,
    );

    setState(() => _guardando = true);
    try {
      final String mensaje;
      if (_esEdicion) {
        // copyWith conserva el id del producto original.
        await _db.actualizarProducto(
          widget.producto!.copyWith(
            nombre: datos.nombre,
            descripcion: datos.descripcion,
            precio: datos.precio,
            cantidad: datos.cantidad,
          ),
        );
        mensaje = 'Producto actualizado';
      } else {
        await _db.insertarProducto(datos);
        mensaje = 'Producto guardado';
      }
      if (!mounted) return;
      Navigator.pop(context, mensaje);
    } on BaseDatosException catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      _mostrarError(e.mensaje);
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar producto' : 'Nuevo producto'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              validator: Validadores.validarNombre,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descripcionCtrl,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _precioCtrl,
              decoration: const InputDecoration(
                labelText: 'Precio',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              textInputAction: TextInputAction.next,
              validator: Validadores.validarPrecio,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cantidadCtrl,
              decoration: const InputDecoration(
                labelText: 'Cantidad',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              textInputAction: TextInputAction.done,
              validator: Validadores.validarCantidad,
              onFieldSubmitted: (_) => _guardar(),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _guardando ? null : _guardar,
              icon: _guardando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(_esEdicion ? Icons.save_as : Icons.save),
              label: Text(_esEdicion ? 'Actualizar' : 'Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}

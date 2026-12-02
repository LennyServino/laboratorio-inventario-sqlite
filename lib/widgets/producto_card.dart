import 'package:flutter/material.dart';

import '../models/producto.dart';

/// Tarjeta reutilizable que muestra la información de un [Producto]
/// y ofrece los botones para editarlo o eliminarlo.
///
/// No accede a la base de datos: solo avisa a la pantalla que la contiene
/// mediante los callbacks [onEditar] y [onEliminar].
class ProductoCard extends StatelessWidget {
  final Producto producto;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  const ProductoCard({
    super.key,
    required this.producto,
    required this.onEditar,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final sinDescripcion = producto.descripcion.trim().isEmpty;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(producto.nombre, style: tema.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    sinDescripcion ? 'Sin descripción' : producto.descripcion,
                    style: tema.textTheme.bodyMedium?.copyWith(
                      fontStyle:
                          sinDescripcion ? FontStyle.italic : FontStyle.normal,
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 16,
                    children: [
                      Text(
                        'Precio: \$${producto.precio.toStringAsFixed(2)}',
                        style: tema.textTheme.bodyMedium,
                      ),
                      Text(
                        'Cantidad: ${producto.cantidad}',
                        style: tema.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Editar',
              onPressed: onEditar,
            ),
            IconButton(
              icon: Icon(Icons.delete, color: tema.colorScheme.error),
              tooltip: 'Eliminar',
              onPressed: onEliminar,
            ),
          ],
        ),
      ),
    );
  }
}

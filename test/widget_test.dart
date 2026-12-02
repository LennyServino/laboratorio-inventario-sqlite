import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:inventario_sqlite/models/producto.dart';
import 'package:inventario_sqlite/widgets/producto_card.dart';

Widget _envolver(Widget hijo) => MaterialApp(home: Scaffold(body: hijo));

void main() {
  testWidgets('ProductoCard muestra los cuatro datos del producto',
      (tester) async {
    const producto = Producto(
      id: 1,
      nombre: 'Cuaderno',
      descripcion: 'Rayado',
      precio: 3.5,
      cantidad: 25,
    );

    await tester.pumpWidget(_envolver(
      ProductoCard(producto: producto, onEditar: () {}, onEliminar: () {}),
    ));

    expect(find.text('Cuaderno'), findsOneWidget);
    expect(find.text('Rayado'), findsOneWidget);
    expect(find.text('Precio: \$3.50'), findsOneWidget);
    expect(find.text('Cantidad: 25'), findsOneWidget);
  });

  testWidgets('ProductoCard muestra "Sin descripción" si está vacía',
      (tester) async {
    const producto = Producto(id: 2, nombre: 'Lápiz', precio: 0.5, cantidad: 100);

    await tester.pumpWidget(_envolver(
      ProductoCard(producto: producto, onEditar: () {}, onEliminar: () {}),
    ));

    expect(find.text('Sin descripción'), findsOneWidget);
  });

  testWidgets('ProductoCard ejecuta las acciones de editar y eliminar',
      (tester) async {
    var editado = false;
    var eliminado = false;
    const producto = Producto(id: 3, nombre: 'Regla', precio: 1.2, cantidad: 15);

    await tester.pumpWidget(_envolver(
      ProductoCard(
        producto: producto,
        onEditar: () => editado = true,
        onEliminar: () => eliminado = true,
      ),
    ));

    await tester.tap(find.byTooltip('Editar'));
    await tester.tap(find.byTooltip('Eliminar'));

    expect(editado, isTrue);
    expect(eliminado, isTrue);
  });
}

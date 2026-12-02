import 'package:flutter/material.dart';

import 'screens/lista_productos_screen.dart';

void main() {
  runApp(const InventarioApp());
}

/// Configuración general de la aplicación: título, tema y pantalla inicial.
class InventarioApp extends StatelessWidget {
  const InventarioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventario',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const ListaProductosScreen(),
    );
  }
}

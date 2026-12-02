import 'package:flutter_test/flutter_test.dart';

import 'package:inventario_sqlite/utils/validadores.dart';

void main() {
  group('Nombre', () {
    test('vacío o solo espacios -> "El nombre es obligatorio." (P08)', () {
      expect(Validadores.validarNombre(''), Validadores.nombreObligatorio);
      expect(Validadores.validarNombre('   '), Validadores.nombreObligatorio);
      expect(Validadores.validarNombre(null), Validadores.nombreObligatorio);
    });

    test('con texto es válido', () {
      expect(Validadores.validarNombre('Cuaderno'), isNull);
    });
  });

  group('Precio', () {
    test('no numérico -> "Ingrese un precio numérico." (P09)', () {
      expect(Validadores.validarPrecio('abc'), Validadores.precioNoNumerico);
      expect(Validadores.validarPrecio(''), Validadores.precioNoNumerico);
      expect(Validadores.validarPrecio('NaN'), Validadores.precioNoNumerico);
    });

    test('negativo -> "El precio no puede ser negativo." (P10)', () {
      expect(Validadores.validarPrecio('-5'), Validadores.precioNegativo);
    });

    test('cero, decimales con punto o coma son válidos', () {
      expect(Validadores.validarPrecio('0'), isNull);
      expect(Validadores.validarPrecio('3.50'), isNull);
      expect(Validadores.validarPrecio('3,50'), isNull);
      expect(Validadores.convertirPrecio('3,50'), 3.5);
    });
  });

  group('Cantidad', () {
    test('decimal -> "Ingrese una cantidad entera válida." (P11)', () {
      expect(Validadores.validarCantidad('2.5'), Validadores.cantidadNoEntera);
      expect(Validadores.validarCantidad('abc'), Validadores.cantidadNoEntera);
      expect(Validadores.validarCantidad(''), Validadores.cantidadNoEntera);
    });

    test('negativa -> "La cantidad no puede ser negativa." (P11)', () {
      expect(Validadores.validarCantidad('-1'), Validadores.cantidadNegativa);
    });

    test('cero o entero positivo es válido', () {
      expect(Validadores.validarCantidad('0'), isNull);
      expect(Validadores.validarCantidad('25'), isNull);
    });
  });
}

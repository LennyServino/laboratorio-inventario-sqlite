/// Reglas de validación del formulario de productos (sección 9).
///
/// Cada función recibe el texto del campo y devuelve:
/// - `null` si el valor es válido.
/// - Un mensaje de error si el valor es inválido (se muestra bajo el campo).
///
/// Están separadas de la pantalla para poder reutilizarlas y probarlas.
class Validadores {
  Validadores._();

  static const String nombreObligatorio = 'El nombre es obligatorio.';
  static const String precioNoNumerico = 'Ingrese un precio numérico.';
  static const String precioNegativo = 'El precio no puede ser negativo.';
  static const String cantidadNoEntera = 'Ingrese una cantidad entera válida.';
  static const String cantidadNegativa = 'La cantidad no puede ser negativa.';

  /// Nombre: no puede estar vacío ni contener solo espacios.
  static String? validarNombre(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return nombreObligatorio;
    }
    return null;
  }

  /// Precio: debe ser numerico y mayor o igual a cero.
  static String? validarPrecio(String? valor) {
    final precio = convertirPrecio(valor);
    if (precio == null) {
      return precioNoNumerico;
    }
    if (precio < 0) {
      return precioNegativo;
    }
    return null;
  }

  /// Cantidad: debe ser un numero entero y mayor o igual a cero.
  static String? validarCantidad(String? valor) {
    final cantidad = convertirCantidad(valor);
    if (cantidad == null) {
      return cantidadNoEntera;
    }
    if (cantidad < 0) {
      return cantidadNegativa;
    }
    return null;
  }

  /// Convierte el texto del precio a numero. Acepta coma o punto decimal
  /// Devuelve null si no es un numero válido.
  static double? convertirPrecio(String? valor) {
    if (valor == null) return null;
    final texto = valor.trim().replaceAll(',', '.');
    final precio = double.tryParse(texto);
    // double.tryParse acepta "NaN" e "Infinity"; no son precios validos.
    if (precio == null || !precio.isFinite) return null;
    return precio;
  }

  /// Convierte el texto de la cantidad a entero.
  /// Devuelve null si no es un entero
  static int? convertirCantidad(String? valor) {
    if (valor == null) return null;
    return int.tryParse(valor.trim());
  }
}

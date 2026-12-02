# Matriz de pruebas funcionales – Inventario (Flutter + SQLite)

| Dato | Valor |
|---|---|
| **Estudiante** | Lenny Alexander Servino Henriquez |
| **Asignatura** | Técnicas de Calidad de Software |
| **Fecha de ejecución** | 01/12/2026 |
| **Plataforma** | Emulador Android |
| **Versión de Flutter / Dart** | Flutter 3.47.0 / Dart 3.13.0 |

## 1. Casos de prueba

| ID | Prueba | Datos de entrada | Resultado esperado |
|---|---|---|---|
| P01 | Consultar con BD vacía | Ninguno | Mensaje «No hay productos registrados». |
| P02 | Crear registro | Cuaderno, Rayado, 3.50, 25 | SnackBar «Producto guardado» y producto visible. |
| P03 | Consultar registros | Producto registrado | Se muestran los cuatro datos del producto. |
| P04 | Crear varios registros | Lápiz (0.50, 100), Borrador (0.75, 40), Regla (1.20, 15) | Cuatro productos ordenados alfabéticamente. |
| P05 | Actualizar registro | Cuaderno: precio 4.00, cantidad 20 | Se actualizan los datos correctamente. |
| P06 | Eliminar registro | Eliminar Regla y confirmar | Desaparece de la lista y aparece el SnackBar correspondiente. |
| P07 | Eliminar y cancelar | Eliminar Lápiz y cancelar | El producto permanece almacenado. |
| P08 | Nombre vacío | Nombre vacío | Mensaje «El nombre es obligatorio». |
| P09 | Precio no numérico | Precio: abc | Mensaje «Ingrese un precio numérico». |
| P10 | Precio negativo | Precio: -5 | Mensaje «El precio no puede ser negativo». |
| P11 | Cantidad inválida | Cantidad: 2.5 y -1 | Mensajes de validación; no se guarda. |
| P12 | Descripción vacía | Descripción vacía | Se guarda y muestra «Sin descripción». |
| P13 | Cerrar aplicación | Cerrar desde aplicaciones recientes | La aplicación se cierra completamente. |
| P14 | Volver a abrir | Abrir nuevamente | Se recuperan los productos almacenados. |
| P15 | Confirmar persistencia | Comparar antes y después del reinicio | Los datos coinciden, considerando edición y eliminación. |
| P16 | Vaciar lista y reabrir | Eliminar todos, cerrar y abrir | Se muestra el mensaje de lista vacía. |

## 2. Resultados obtenidos

| ID | Resultado obtenido | Estado | Observaciones | Evidencia |
|---|---|---|---|---|
| P01 | Al abrir la aplicación por primera vez se muestra el AppBar «Inventario», un ícono y el mensaje «No hay productos registrados». | Aprobada | La base de datos `inventario.db` y la tabla `productos` se crean automáticamente en `onCreate` durante el primer arranque. | [App](evidencias/E1_base_datos.png) · [Código](evidencias/E1_codigo_tabla.png) |
| P02 | Se completó el formulario con Cuaderno / Rayado / 3.50 / 25. Al presionar «Guardar» se regresó al listado, se mostró el SnackBar «Producto guardado» y el producto apareció en la lista. | Aprobada | — | [Formulario](evidencias/E2_registro_formulario.png) · [Resultado](evidencias/E2_registro.png) |
| P03 | La tarjeta del producto muestra nombre (Cuaderno), descripción (Rayado), precio ($3.50) y cantidad (25). | Aprobada | Los cuatro datos se visualizan en el widget `ProductoCard`. | [E2](evidencias/E2_registro.png) |
| P04 | Se registraron Lapiz (0.50, 100), Borrador (0.75, 40) y Regla (1.20, 15). El listado muestra cuatro productos en orden alfabético: Borrador, Cuaderno, Lapiz, Regla. | Aprobada | El nombre se registró como «Lapiz» (sin tilde). Los productos sin descripción muestran «Sin descripción». | [E3](evidencias/E3_consulta.png) |
| P05 | Al editar Cuaderno el formulario se abrió con los datos actuales (3.5 / 25) y el botón «Actualizar». Tras cambiar a 4.00 / 20 se mostró el SnackBar «Producto actualizado» y el listado refleja Precio $4.00 y Cantidad 20. | Aprobada | Se actualizó únicamente el registro de Cuaderno; los demás productos no cambiaron. | [Antes](evidencias/E4_actualizacion_antes.png) · [Después](evidencias/E4_actualizacion_despues.png) |
| P06 | Al presionar eliminar en Regla se mostró el diálogo «¿Desea eliminar «Regla»?». Al confirmar, Regla desapareció del listado y se mostró el SnackBar «Producto eliminado». | Aprobada | — | [Diálogo](evidencias/E5_eliminacion.png) · [Después](evidencias/E5_eliminacion_despues.png) |
| P07 | Al presionar eliminar en Lapiz y seleccionar «Cancelar», el diálogo se cerró y Lapiz permaneció en el listado. | Aprobada | No se tomó captura específica de esta acción. Lapiz continúa visible en las capturas posteriores. | [E5 después](evidencias/E5_eliminacion_despues.png) |
| P08 | Con el nombre vacío, al presionar «Guardar» se mostró bajo el campo el mensaje «El nombre es obligatorio.» y no se guardó el producto. | Aprobada | — | [E6](evidencias/E6_validaciones.png) |
| P09 | Con precio «abc» se mostró el mensaje «Ingrese un precio numérico.» y no se guardó el producto. | Aprobada | — | [E6](evidencias/E6_validaciones.png) |
| P10 | Con precio «-5» se mostró el mensaje «El precio no puede ser negativo.» y no se guardó el producto. | Aprobada | — | [E6 (2)](evidencias/E6_validaciones_2.png) |
| P11 | Con cantidad «2.5» se mostró «Ingrese una cantidad entera válida.» y con «-1» se mostró «La cantidad no puede ser negativa.». En ambos casos no se guardó el producto. | Aprobada | — | [2.5](evidencias/E6_validaciones.png) · [-1](evidencias/E6_validaciones_2.png) |
| P12 | Se registró Tijeras (2.00, 10) con la descripción vacía. Se mostró «Producto guardado» y la tarjeta muestra «Sin descripción». | Aprobada | — | [E6 descripción vacía](evidencias/E6_descripcion_vacia.png) |
| P13 | Se cerró la aplicación desde la vista de aplicaciones recientes; la vista quedó con el mensaje «No recent items», confirmando que la app se cerró completamente. | Aprobada | — | [Recientes](evidencias/E7_persistencia_recientes.png) |
| P14 | Al abrir nuevamente la aplicación desde su ícono se cargó el listado con los productos almacenados. | Aprobada | No se desinstaló la aplicación ni se borraron sus datos. | [E7](evidencias/E7_persistencia.png) |
| P15 | Los productos después de reabrir coinciden exactamente con los registrados antes del cierre (ver sección 3), incluyendo la edición de Cuaderno y la eliminación de Regla. | Aprobada | — | [Antes](evidencias/E7_persistencia_antes.png) · [Después](evidencias/E7_persistencia.png) |
| P16 | Se eliminaron todos los productos confirmando cada eliminación. Se cerró la aplicación desde aplicaciones recientes y al abrirla nuevamente se mostró el mensaje «No hay productos registrados». | Aprobada | No se tomó captura específica de esta prueba. El estado de lista vacía es el mismo mostrado en la evidencia E1. | [Lista vacía (E1)](evidencias/E1_base_datos.png) |

> **Estado:** Aprobada / Fallida. Cuando una prueba falle se documenta el comportamiento observado y, si se identifica, la causa del problema.

## 3. Comparación de persistencia (P15)

| Producto | Descripción | Precio | Cantidad | Antes de cerrar | Después de reabrir |
|---|---|---|---|---|---|
| Borrador | Sin descripción | $0.75 | 40 | ✅ | ✅ |
| Cuaderno | Rayado | $4.00 | 20 | ✅ | ✅ |
| Lapiz | Sin descripción | $0.50 | 100 | ✅ | ✅ |
| Tijeras | Sin descripción | $2.00 | 10 | ✅ | ✅ |
| Regla | — | — | — | ❌ (eliminada en P06) | ❌ (no reaparece) |

Cuaderno conserva los datos editados en P05 (4.00 / 20) y Regla, eliminada en P06, no reaparece tras el reinicio.

## 4. Pruebas automatizadas complementarias

Además de las pruebas funcionales manuales se incluyen pruebas automatizadas en la carpeta `test/`:

| Archivo | Qué verifica |
|---|---|
| `test/validadores_test.dart` | Reglas y mensajes de validación de nombre, precio y cantidad (P08–P11). |
| `test/widget_test.dart` | `ProductoCard` muestra los cuatro datos, el texto «Sin descripción» y ejecuta las acciones de editar y eliminar. |

```bash
flutter test
```

Resultado obtenido: `00:01 +11: All tests passed!` — [captura](evidencias/E9_analyze_test.png)

## 5. Análisis estático

```bash
flutter analyze
```

Resultado obtenido: `No issues found! (ran in 0.9s)` — [captura](evidencias/E9_analyze_test.png)

## 6. Evidencias

| Código | Evidencia | Archivos |
|---|---|---|
| E1 | Base de datos funcionando | [E1_base_datos.png](evidencias/E1_base_datos.png) · [E1_codigo_tabla.png](evidencias/E1_codigo_tabla.png) |
| E2 | Registro de productos | [E2_registro_formulario.png](evidencias/E2_registro_formulario.png) · [E2_registro.png](evidencias/E2_registro.png) |
| E3 | Consulta de productos | [E3_consulta.png](evidencias/E3_consulta.png) |
| E4 | Actualización (antes / después) | [E4_actualizacion_antes.png](evidencias/E4_actualizacion_antes.png) · [E4_actualizacion_despues.png](evidencias/E4_actualizacion_despues.png) |
| E5 | Eliminación | [E5_eliminacion.png](evidencias/E5_eliminacion.png) · [E5_eliminacion_despues.png](evidencias/E5_eliminacion_despues.png) |
| E6 | Validaciones | [E6_validaciones.png](evidencias/E6_validaciones.png) · [E6_validaciones_2.png](evidencias/E6_validaciones_2.png) · [E6_descripcion_vacia.png](evidencias/E6_descripcion_vacia.png) |
| E7 | Persistencia | [E7_persistencia_antes.png](evidencias/E7_persistencia_antes.png) · [E7_persistencia_recientes.png](evidencias/E7_persistencia_recientes.png) · [E7_persistencia.png](evidencias/E7_persistencia.png) |
| E8 | Matriz de pruebas | [E8_matriz_pruebas.png](evidencias/E8_matriz_pruebas.png) · [E8_matriz_pruebas_2.png](evidencias/E8_matriz_pruebas_2.png) |
| E9 | Análisis estático y pruebas automatizadas (adicional) | [E9_analyze_test.png](evidencias/E9_analyze_test.png) |

/// Campos reutilizados por los formularios de administración.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';

/// Campo de texto con etiqueta. Si es obligatorio, no deja guardar vacío.
Widget campoTexto(BuildContext context, TextEditingController controlador, String etiqueta,
    {bool obligatorio = false, int lineas = 1, TextInputType? teclado, bool oculto = false,
    String? Function(String)? validar}) {
  return Padding(padding: const EdgeInsets.only(bottom: 16), child: TextFormField(
    controller: controlador,
    maxLines: oculto ? 1 : lineas,
    minLines: 1,
    obscureText: oculto,
    keyboardType: teclado,
    decoration: InputDecoration(labelText: obligatorio ? '$etiqueta *' : etiqueta,
      border: const OutlineInputBorder()),
    validator: (valor) {
      final texto = (valor ?? '').trim();
      if (obligatorio && texto.isEmpty) return tr(context, 'campoObligatorio');
      return validar == null ? null : validar(texto);
    },
  ));
}

/// Desplegable de una lista de referencias. La opción «—» deja el campo vacío.
Widget selectorReferencia(BuildContext context, String etiqueta, List<Referencia> opciones, int? valor,
    ValueChanged<int?>? alCambiar, {bool obligatorio = false}) {
  // Si el valor actual no está en la lista, se muestra vacío en lugar de fallar.
  final existe = valor != null && opciones.any((o) => o.id == valor);
  return Padding(padding: const EdgeInsets.only(bottom: 16), child: DropdownButtonFormField<int?>(
    initialValue: existe ? valor : null,
    isExpanded: true,
    decoration: InputDecoration(labelText: obligatorio ? '$etiqueta *' : etiqueta,
      border: const OutlineInputBorder()),
    items: [
      if (!obligatorio) const DropdownMenuItem<int?>(value: null, child: Text('—')),
      for (final o in opciones) DropdownMenuItem<int?>(value: o.id, child: Text(o.nombre, overflow: TextOverflow.ellipsis)),
    ],
    onChanged: alCambiar,
    validator: (v) => obligatorio && v == null ? tr(context, 'campoObligatorio') : null,
  ));
}

/// Texto o null si está vacío.
String? textoONull(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

/// Número decimal (acepta coma o punto) o null si está vacío.
double? decimalONull(TextEditingController c) =>
    c.text.trim().isEmpty ? null : double.tryParse(c.text.trim().replaceAll(',', '.'));

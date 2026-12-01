/// Utilidades compartidas para leer valores opcionales y listas JSON.
library;

import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/data/mappers/conversor_referencia.dart';

/// Devuelve null si la referencia no viene en la respuesta.
Referencia? referenciaOpcional(dynamic json) =>
    json == null ? null : ConversorReferencia.desdeJson(json as Map<String, dynamic>);

/// Delega cada elemento al conversor recibido. Una lista ausente queda vacía.
List<T> listaDesdeJson<T>(dynamic json, T Function(Map<String, dynamic>) convertir) {
  if (json == null) return [];
  return [for (final elemento in json as List) convertir(elemento as Map<String, dynamic>)];
}

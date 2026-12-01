/// Presenta los medios de contacto.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/contacto.dart';
import 'package:connectant_ribera/ui/navigation/enlaces_contacto.dart';

/// Genera las filas de teléfono, correo y web, delegando su apertura.
List<Widget> listaContactos(List<Contacto> contactos) => [
  for (final contacto in contactos)
    ListTile(contentPadding: EdgeInsets.zero,
      leading: Icon(_icono(contacto.tipo)), title: Text(contacto.valor),
      onTap: () => abrirContacto(contacto.tipo, contacto.valor)),
];

/// Selecciona un icono según el tipo de contacto recibido de la API.
IconData _icono(String tipo) {
  if (tipo == 'telèfon') return Icons.phone;
  if (tipo == 'correu') return Icons.mail;
  return Icons.language;
}

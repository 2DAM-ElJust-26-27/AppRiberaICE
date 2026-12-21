/// Ayudas comunes de las pantallas de administración: ejecutar una acción con avisos
/// y confirmar un borrado.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/errors/error_repositorio.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';

/// Ejecuta la acción. Si va bien, muestra [exito] (si hay) y devuelve true.
/// Si la API dice que la sesión ha caducado, cierra la sesión (la pantalla protegida
/// pasa a pedir el inicio de sesión). Cualquier otro error se muestra abajo.
Future<bool> ejecutarAccion(BuildContext context, GestorSesion sesion, Future<void> Function() accion,
    {String? exito}) async {
  final avisos = ScaffoldMessenger.of(context);
  try {
    await accion();
    if (exito != null) avisos.showSnackBar(SnackBar(content: Text(exito)));
    return true;
  } on ErrorRepositorio catch (e) {
    if (e.sesionCaducada) sesion.salir();
    avisos.showSnackBar(SnackBar(content: Text(e.mensaje)));
    return false;
  }
}

/// Pregunta antes de borrar. Devuelve true si el usuario confirma.
/// [aviso] explica qué más se borra con el registro (opcional).
Future<bool> confirmarBorrado(BuildContext context, String nombre, {String? aviso}) async {
  final respuesta = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
    title: Text(tr(context, 'borrarTitulo')),
    content: Text([tr(context, 'borrarPregunta', {'nombre': nombre}), if (aviso != null) aviso].join('\n\n')),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context, false), child: Text(tr(context, 'cancelar'))),
      FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(tr(context, 'borrar'))),
    ],
  ));
  return respuesta ?? false;
}

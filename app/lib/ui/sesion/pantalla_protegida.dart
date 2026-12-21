/// Protege una pantalla por rol:
/// - sin sesión, muestra el inicio de sesión (y al entrar, la pantalla pedida);
/// - con un rol que no toca, muestra «No tens permís»;
/// - con un rol permitido, construye el contenido.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/rol.dart';
import 'package:connectant_ribera/domain/entities/sesion.dart';
import 'package:connectant_ribera/domain/entities/usuario.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/screens/cuenta/pantalla_login.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';

class PantallaProtegida extends StatelessWidget {
  final GestorSesion sesion;
  final Set<Rol> roles;
  final Widget Function(BuildContext context, Usuario usuario) construir;
  const PantallaProtegida({super.key, required this.sesion, required this.roles, required this.construir});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Sesion?>(
    valueListenable: sesion.actual,
    builder: (context, actual, _) {
      if (actual == null) return PantallaLogin(sesion: sesion);
      if (!roles.contains(actual.usuario.rol)) return const _SinPermiso();
      return construir(context, actual.usuario);
    },
  );
}

class _SinPermiso extends StatelessWidget {
  const _SinPermiso();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, 'sinPermisoTitulo'))),
    body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(
      mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.lock_outline, size: 56, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(height: 16),
        Text(tr(context, 'sinPermiso'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 17)),
      ]))),
  );
}

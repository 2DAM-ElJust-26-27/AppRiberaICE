/// «El meu compte»: sin sesión pide entrar; con sesión muestra quién eres, el panel
/// de administración (solo administradores), el cambio de contraseña y «Tancar la sessió».
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/sesion.dart';
import 'package:connectant_ribera/domain/entities/usuario.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/screens/cuenta/pantalla_login.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/widgets/admin/acciones_admin.dart';
import 'package:connectant_ribera/ui/widgets/admin/campos_formulario.dart';

class PantallaCuenta extends StatelessWidget {
  final GestorSesion sesion;
  /// Abre el panel de administración (la navegación lo protege por rol).
  final void Function(BuildContext) abrirPanel;
  const PantallaCuenta({super.key, required this.sesion, required this.abrirPanel});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Sesion?>(
    valueListenable: sesion.actual,
    builder: (context, actual, _) =>
      actual == null ? PantallaLogin(sesion: sesion) : _cuenta(context, actual.usuario),
  );

  Widget _cuenta(BuildContext context, Usuario u) {
    final esquema = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'miCuenta'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(child: ListTile(
          leading: CircleAvatar(backgroundColor: esquema.primary,
            child: Icon(Icons.person, color: esquema.onPrimary)),
          title: Text(u.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text([u.correo, tr(context, 'rol_${u.rol.codigo}'),
            if (u.municipio != null) u.municipio!.nombre,
            if (u.entidad != null) u.entidad!.nombre].join('\n')),
          isThreeLine: true,
        )),
        const SizedBox(height: 8),
        if (u.rol.esAdmin) Card(child: ListTile(
          leading: const Icon(Icons.admin_panel_settings_outlined),
          title: Text(tr(context, 'panelAdmin')),
          subtitle: Text(tr(context, 'panelAdminDetalle')),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => abrirPanel(context),
        )) else Card(child: ListTile(
          leading: const Icon(Icons.work_outline),
          title: Text(tr(context, 'buscadorTitulo')),
          subtitle: Text(tr(context, 'buscadorDetalle')),
        )),
        Card(child: ListTile(
          leading: const Icon(Icons.password),
          title: Text(tr(context, 'cambiarContrasena')),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _cambiarContrasena(context),
        )),
        const SizedBox(height: 16),
        OutlinedButton.icon(onPressed: sesion.salir, icon: const Icon(Icons.logout),
          label: Text(tr(context, 'cerrarSesion'))),
      ]),
    );
  }

  Future<void> _cambiarContrasena(BuildContext context) async {
    // El diálogo devuelve (actual, nueva) o null si se cancela.
    final contrasenas = await showDialog<(String, String)>(context: context,
      builder: (context) => const _DialogoContrasena());
    if (contrasenas == null || !context.mounted) return;
    await ejecutarAccion(context, sesion, () => sesion.cambiarContrasena(contrasenas.$1, contrasenas.$2),
      exito: tr(context, 'contrasenaCambiada'));
  }
}

/// Diálogo con sus propios campos: los controladores se liberan cuando el diálogo
/// ha desaparecido del todo (si se liberan antes, Flutter falla al cerrarlo).
class _DialogoContrasena extends StatefulWidget {
  const _DialogoContrasena();
  @override
  State<_DialogoContrasena> createState() => _DialogoContrasenaState();
}

class _DialogoContrasenaState extends State<_DialogoContrasena> {
  final _formulario = GlobalKey<FormState>();
  final _actual = TextEditingController();
  final _nueva = TextEditingController();
  final _repetida = TextEditingController();

  @override
  void dispose() {
    _actual.dispose();
    _nueva.dispose();
    _repetida.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(tr(context, 'cambiarContrasena')),
    // Con el teclado abierto y los mensajes de error, el diálogo puede no caber: se desplaza.
    scrollable: true,
    content: Form(key: _formulario, child: Column(mainAxisSize: MainAxisSize.min, children: [
      campoTexto(context, _actual, tr(context, 'contrasenaActual'), obligatorio: true, oculto: true),
      campoTexto(context, _nueva, tr(context, 'contrasenaNueva'), obligatorio: true, oculto: true,
        validar: (t) => t.length < 8 ? tr(context, 'contrasenaCorta') : null),
      campoTexto(context, _repetida, tr(context, 'repetirContrasena'), obligatorio: true, oculto: true,
        validar: (t) => t != _nueva.text ? tr(context, 'contrasenasDistintas') : null),
    ])),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(tr(context, 'cancelar'))),
      FilledButton(onPressed: () {
        if (_formulario.currentState!.validate()) Navigator.pop(context, (_actual.text, _nueva.text));
      }, child: Text(tr(context, 'guardar'))),
    ],
  );
}

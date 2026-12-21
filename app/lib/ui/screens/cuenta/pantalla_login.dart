/// Inicio de sesión. La usan la pantalla de cuenta y las pantallas protegidas: al entrar,
/// la sesión cambia y la pantalla que la contiene se reconstruye sola.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/errors/error_repositorio.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/navigation/abrir_pantalla.dart';
import 'package:connectant_ribera/ui/screens/cuenta/pantalla_registro.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/widgets/admin/campos_formulario.dart';

class PantallaLogin extends StatefulWidget {
  final GestorSesion sesion;
  const PantallaLogin({super.key, required this.sesion});
  @override
  State<PantallaLogin> createState() => _PantallaLoginState();
}

class _PantallaLoginState extends State<PantallaLogin> {
  final _formulario = GlobalKey<FormState>();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  bool _enviando = false;
  String? _error;

  @override
  void dispose() {
    _correo.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() {
      _enviando = true;
      _error = null;
    });
    try {
      await widget.sesion.entrar(_correo.text, _contrasena.text);
    } on ErrorRepositorio catch (e) {
      if (mounted) setState(() => _error = e.sinConexion ? tr(context, 'errorConexion') : e.mensaje);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, 'iniciarSesion'))),
    body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Form(key: _formulario, child: AutofillGroup(child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Icon(Icons.account_circle_outlined, size: 64, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(height: 8),
          Text(tr(context, 'loginExplicacion'), textAlign: TextAlign.center),
          const SizedBox(height: 24),
          campoTexto(context, _correo, tr(context, 'correo'), obligatorio: true,
            teclado: TextInputType.emailAddress),
          campoTexto(context, _contrasena, tr(context, 'contrasena'), obligatorio: true, oculto: true),
          if (_error != null) Padding(padding: const EdgeInsets.only(bottom: 16),
            child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
          FilledButton(onPressed: _enviando ? null : _entrar,
            child: _enviando ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(tr(context, 'entrar'))),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => abrirPantalla(context, PantallaRegistro(sesion: widget.sesion)),
            child: Text(tr(context, 'crearCuenta'))),
        ]))),
    ))),
  );
}

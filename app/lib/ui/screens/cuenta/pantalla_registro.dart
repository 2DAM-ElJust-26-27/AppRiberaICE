/// Registro de una persona que busca empleo (rol «Buscador d'ocupació»).
/// Los administradores no se registran: los crea el administrador de la plataforma.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/errors/error_repositorio.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/widgets/admin/campos_formulario.dart';

class PantallaRegistro extends StatefulWidget {
  final GestorSesion sesion;
  const PantallaRegistro({super.key, required this.sesion});
  @override
  State<PantallaRegistro> createState() => _PantallaRegistroState();
}

class _PantallaRegistroState extends State<PantallaRegistro> {
  final _formulario = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  final _repetida = TextEditingController();
  bool _enviando = false;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _contrasena.dispose();
    _repetida.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() {
      _enviando = true;
      _error = null;
    });
    try {
      await widget.sesion.registrarse(_nombre.text, _correo.text, _contrasena.text);
      // Con la sesión iniciada, volvemos a la pantalla anterior (que ya muestra la cuenta)
      if (mounted) Navigator.pop(context);
    } on ErrorRepositorio catch (e) {
      if (mounted) setState(() => _error = e.sinConexion ? tr(context, 'errorConexion') : e.mensaje);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, 'crearCuenta'))),
    body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Form(key: _formulario, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(tr(context, 'registroExplicacion')),
        const SizedBox(height: 24),
        campoTexto(context, _nombre, tr(context, 'nombre'), obligatorio: true),
        campoTexto(context, _correo, tr(context, 'correo'), obligatorio: true, teclado: TextInputType.emailAddress),
        campoTexto(context, _contrasena, tr(context, 'contrasena'), obligatorio: true, oculto: true,
          validar: (t) => t.length < 8 ? tr(context, 'contrasenaCorta') : null),
        campoTexto(context, _repetida, tr(context, 'repetirContrasena'), obligatorio: true, oculto: true,
          validar: (t) => t != _contrasena.text ? tr(context, 'contrasenasDistintas') : null),
        if (_error != null) Padding(padding: const EdgeInsets.only(bottom: 16),
          child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
        FilledButton(onPressed: _enviando ? null : _registrar, child: Text(tr(context, 'crearCuenta'))),
      ])),
    ))),
  );
}

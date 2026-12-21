/// Crear o modificar un usuario y su rol. El municipio solo se pide para el administrador
/// de ayuntamiento y la entidad solo para el de entidad.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/catalogos.dart';
import 'package:connectant_ribera/domain/entities/datos_admin.dart';
import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/domain/entities/rol.dart';
import 'package:connectant_ribera/domain/entities/usuario.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_admin.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/widgets/admin/acciones_admin.dart';
import 'package:connectant_ribera/ui/widgets/admin/campos_formulario.dart';
import 'package:connectant_ribera/ui/widgets/common/indicador_carga.dart';
import 'package:connectant_ribera/ui/widgets/common/mensaje_error.dart';

class FormularioUsuario extends StatefulWidget {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  /// null = usuario nuevo.
  final Usuario? usuario;
  /// El administrador editándose a sí mismo: no puede cambiar su rol ni desactivarse.
  final bool esYo;
  const FormularioUsuario({super.key, required this.sesion, required this.repositorio, this.usuario,
    this.esYo = false});
  @override
  State<FormularioUsuario> createState() => _FormularioUsuarioState();
}

class _FormularioUsuarioState extends State<FormularioUsuario> {
  final _formulario = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.usuario?.nombre);
  late final _correo = TextEditingController(text: widget.usuario?.correo);
  final _contrasena = TextEditingController();
  late Rol _rol = widget.usuario?.rol ?? Rol.adminAyuntamiento;
  late int? _municipio = widget.usuario?.municipio?.id;
  late int? _entidad = widget.usuario?.entidad?.id;
  late bool _activo = widget.usuario?.activo ?? true;
  bool _guardando = false;

  late final Future<(Catalogos, List<Referencia>)> _listas = () async {
    final resultados = await Future.wait<Object>([
      widget.repositorio.obtenerCatalogos(), widget.repositorio.obtenerTodasEntidades()]);
    return (resultados[0] as Catalogos, resultados[1] as List<Referencia>);
  }();

  bool get _nuevo => widget.usuario == null;

  @override
  void dispose() {
    for (final c in [_nombre, _correo, _contrasena]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) return;
    final datos = DatosUsuario(nombre: _nombre.text.trim(), correo: _correo.text.trim(),
      contrasena: _contrasena.text.isEmpty ? null : _contrasena.text, rol: _rol,
      municipio: _rol == Rol.adminAyuntamiento ? _municipio : null,
      entidad: _rol == Rol.adminEntidad ? _entidad : null, activo: _activo);
    setState(() => _guardando = true);
    final usuario = widget.usuario;
    final ok = await ejecutarAccion(context, widget.sesion, () async {
      if (usuario == null) {
        await widget.repositorio.crearUsuario(datos);
      } else {
        await widget.repositorio.modificarUsuario(usuario.id, datos);
      }
    }, exito: tr(context, 'guardado'));
    if (!mounted) return;
    setState(() => _guardando = false);
    if (ok) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, _nuevo ? 'nuevoUsuario' : 'editarUsuario'))),
    body: FutureBuilder<(Catalogos, List<Referencia>)>(future: _listas, builder: (context, snapshot) {
      if (snapshot.hasError) return MensajeError(snapshot.error);
      if (!snapshot.hasData) return const IndicadorCarga();
      final (catalogos, entidades) = snapshot.data!;
      return Form(key: _formulario, child: ListView(padding: const EdgeInsets.all(16), children: [
        campoTexto(context, _nombre, tr(context, 'nombre'), obligatorio: true),
        campoTexto(context, _correo, tr(context, 'correo'), obligatorio: true, teclado: TextInputType.emailAddress),
        campoTexto(context, _contrasena, tr(context, _nuevo ? 'contrasena' : 'contrasenaNuevaOpcional'),
          obligatorio: _nuevo, oculto: true,
          validar: (t) => t.isNotEmpty && t.length < 8 ? tr(context, 'contrasenaCorta') : null),
        Padding(padding: const EdgeInsets.only(bottom: 16), child: DropdownButtonFormField<Rol>(
          initialValue: _rol,
          isExpanded: true,
          decoration: InputDecoration(labelText: tr(context, 'rol'), border: const OutlineInputBorder()),
          items: [for (final r in Rol.values)
            DropdownMenuItem(value: r, child: Text(tr(context, 'rol_${r.codigo}')))],
          // El rol decide qué otros campos se ven: hace falta reconstruir.
          onChanged: widget.esYo ? null : (r) => setState(() => _rol = r ?? _rol),
        )),
        if (_rol == Rol.adminAyuntamiento)
          selectorReferencia(context, tr(context, 'municipio'), catalogos.municipios, _municipio,
            (v) => _municipio = v, obligatorio: true),
        if (_rol == Rol.adminEntidad)
          selectorReferencia(context, tr(context, 'entidad'), entidades, _entidad,
            (v) => _entidad = v, obligatorio: true),
        SwitchListTile(
          title: Text(tr(context, 'cuentaActiva')),
          value: _activo,
          onChanged: widget.esYo ? null : (v) => setState(() => _activo = v),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: _guardando ? null : _guardar, icon: const Icon(Icons.save),
          label: Text(tr(context, 'guardar'))),
      ]));
    }),
  );
}

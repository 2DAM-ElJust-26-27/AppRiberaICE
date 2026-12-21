/// Crear o modificar una entidad.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/catalogos.dart';
import 'package:connectant_ribera/domain/entities/datos_admin.dart';
import 'package:connectant_ribera/domain/entities/entidad.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_admin.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/widgets/admin/acciones_admin.dart';
import 'package:connectant_ribera/ui/widgets/admin/campos_formulario.dart';
import 'package:connectant_ribera/ui/widgets/common/carga_datos.dart';

class FormularioEntidad extends StatefulWidget {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  /// null = entidad nueva.
  final Entidad? entidad;
  /// Abre «Serveis que presta» (solo al editar).
  final VoidCallback? abrirPrestaciones;
  const FormularioEntidad({super.key, required this.sesion, required this.repositorio, this.entidad,
    this.abrirPrestaciones});
  @override
  State<FormularioEntidad> createState() => _FormularioEntidadState();
}

class _FormularioEntidadState extends State<FormularioEntidad> {
  final _formulario = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.entidad?.nombre);
  late final _sector = TextEditingController(text: widget.entidad?.sector);
  late final _direccion = TextEditingController(text: widget.entidad?.direccion);
  late final _codigoPostal = TextEditingController(text: widget.entidad?.codigoPostal);
  late int? _formaJuridica = widget.entidad?.formaJuridica?.id;
  late int? _municipio = widget.entidad?.municipio?.id;
  late final Future<Catalogos> _catalogos = widget.repositorio.obtenerCatalogos();
  late bool _activo = widget.entidad?.activo ?? true;
  bool _guardando = false;

  /// Activar o desactivar se guarda al momento (no hace falta pulsar «Guardar»).
  Future<void> _activar(bool activo) async {
    final entidad = widget.entidad;
    if (entidad == null) return;
    final ok = await ejecutarAccion(context, widget.sesion, () => widget.repositorio.activarEntidad(entidad.id, activo));
    if (ok && mounted) setState(() => _activo = activo);
  }

  @override
  void dispose() {
    for (final c in [_nombre, _sector, _direccion, _codigoPostal]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) return;
    final datos = DatosEntidad(nombre: _nombre.text.trim(), formaJuridica: _formaJuridica,
      sector: textoONull(_sector), direccion: textoONull(_direccion), municipio: _municipio,
      codigoPostal: textoONull(_codigoPostal));
    setState(() => _guardando = true);
    final entidad = widget.entidad;
    final ok = await ejecutarAccion(context, widget.sesion, () async {
      if (entidad == null) {
        await widget.repositorio.crearEntidad(datos);
      } else {
        await widget.repositorio.modificarEntidad(entidad.id, datos);
      }
    }, exito: tr(context, 'guardado'));
    if (!mounted) return;
    setState(() => _guardando = false);
    if (ok) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, widget.entidad == null ? 'nuevaEntidad' : 'editarEntidad'))),
    body: cargaDatos(_catalogos, (catalogos) => Form(key: _formulario, child: ListView(
      padding: const EdgeInsets.all(16), children: [
        campoTexto(context, _nombre, tr(context, 'nombre'), obligatorio: true),
        selectorReferencia(context, tr(context, 'formaJuridica'), catalogos.formasJuridicas, _formaJuridica,
          (v) => _formaJuridica = v),
        campoTexto(context, _sector, tr(context, 'sector')),
        selectorReferencia(context, tr(context, 'municipio'), catalogos.municipios, _municipio,
          (v) => _municipio = v),
        campoTexto(context, _direccion, tr(context, 'direccion')),
        campoTexto(context, _codigoPostal, tr(context, 'codigoPostal'), teclado: TextInputType.number),
        if (widget.entidad != null) SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(tr(context, 'visibleConsulta')),
          subtitle: Text(tr(context, 'visibleConsultaDetalle')),
          value: _activo,
          onChanged: _activar,
        ),
        const SizedBox(height: 8),
        FilledButton.icon(onPressed: _guardando ? null : _guardar, icon: const Icon(Icons.save),
          label: Text(tr(context, 'guardar'))),
        if (widget.abrirPrestaciones != null) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(onPressed: widget.abrirPrestaciones, icon: const Icon(Icons.volunteer_activism),
            label: Text(tr(context, 'serviciosPrestados'))),
        ],
      ]))),
  );
}

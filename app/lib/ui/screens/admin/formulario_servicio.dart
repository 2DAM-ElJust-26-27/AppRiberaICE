/// Crear o modificar un servicio: datos y colectivos a los que va dirigido.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/catalogos.dart';
import 'package:connectant_ribera/domain/entities/datos_admin.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_admin.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/widgets/admin/acciones_admin.dart';
import 'package:connectant_ribera/ui/widgets/admin/campos_formulario.dart';
import 'package:connectant_ribera/ui/widgets/common/carga_datos.dart';

class FormularioServicio extends StatefulWidget {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  /// null = servicio nuevo. Si hay id, se carga la ficha completa.
  final int? id;
  const FormularioServicio({super.key, required this.sesion, required this.repositorio, this.id});
  @override
  State<FormularioServicio> createState() => _FormularioServicioState();
}

class _FormularioServicioState extends State<FormularioServicio> {
  final _formulario = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _descripcion = TextEditingController();
  final _viaAcceso = TextEditingController();
  final _cobertura = TextEditingController();
  final _observaciones = TextEditingController();
  final Set<int> _colectivos = {};
  bool _guardando = false;

  /// Catálogos y, si se edita, el servicio. Al llegar, rellena los campos una sola vez.
  late final Future<Catalogos> _datos = () async {
    final catalogos = await widget.repositorio.obtenerCatalogos();
    final id = widget.id;
    if (id != null) _rellenar(await widget.repositorio.obtenerServicio(id));
    return catalogos;
  }();

  void _rellenar(Servicio s) {
    _nombre.text = s.nombre;
    _descripcion.text = s.descripcion ?? '';
    _viaAcceso.text = s.viaAcceso ?? '';
    _cobertura.text = s.cobertura ?? '';
    _observaciones.text = s.observaciones ?? '';
    _colectivos.addAll(s.colectivos.map((c) => c.id));
  }

  @override
  void dispose() {
    for (final c in [_nombre, _descripcion, _viaAcceso, _cobertura, _observaciones]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) return;
    final datos = DatosServicio(nombre: _nombre.text.trim(), descripcion: textoONull(_descripcion),
      viaAcceso: textoONull(_viaAcceso), cobertura: textoONull(_cobertura),
      observaciones: textoONull(_observaciones), colectivos: _colectivos.toList());
    setState(() => _guardando = true);
    final id = widget.id;
    final ok = await ejecutarAccion(context, widget.sesion, () async {
      if (id == null) {
        await widget.repositorio.crearServicio(datos);
      } else {
        await widget.repositorio.modificarServicio(id, datos);
      }
    }, exito: tr(context, 'guardado'));
    if (!mounted) return;
    setState(() => _guardando = false);
    if (ok) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, widget.id == null ? 'nuevoServicio' : 'editarServicio'))),
    body: cargaDatos(_datos, (catalogos) => Form(key: _formulario, child: ListView(
      padding: const EdgeInsets.all(16), children: [
        campoTexto(context, _nombre, tr(context, 'nombre'), obligatorio: true),
        campoTexto(context, _descripcion, tr(context, 'descripcion'), lineas: 4),
        campoTexto(context, _viaAcceso, tr(context, 'viaAcceso'), lineas: 2),
        campoTexto(context, _cobertura, tr(context, 'cobertura'), lineas: 2),
        campoTexto(context, _observaciones, tr(context, 'observaciones'), lineas: 2),
        Text(tr(context, 'paraQuien'), style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final c in catalogos.colectivos) FilterChip(
            label: Text(c.nombre),
            selected: _colectivos.contains(c.id),
            onSelected: (marcado) => setState(() {
              if (marcado) {
                _colectivos.add(c.id);
              } else {
                _colectivos.remove(c.id);
              }
            }),
          ),
        ]),
        const SizedBox(height: 24),
        FilledButton.icon(onPressed: _guardando ? null : _guardar, icon: const Icon(Icons.save),
          label: Text(tr(context, 'guardar'))),
      ]))),
  );
}

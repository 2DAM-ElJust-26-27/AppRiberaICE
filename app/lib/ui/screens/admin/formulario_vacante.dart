/// Crear o modificar una vacante. El ayuntamiento publica siempre en su municipio;
/// la entidad elige el municipio o uno de sus centros (y entonces se toma su municipio).
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/catalogos.dart';
import 'package:connectant_ribera/domain/entities/datos_admin.dart';
import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/domain/entities/rol.dart';
import 'package:connectant_ribera/domain/entities/usuario.dart';
import 'package:connectant_ribera/domain/entities/vacante.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_admin.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/widgets/admin/acciones_admin.dart';
import 'package:connectant_ribera/ui/widgets/admin/campos_formulario.dart';
import 'package:connectant_ribera/ui/widgets/common/indicador_carga.dart';
import 'package:connectant_ribera/ui/widgets/common/mensaje_error.dart';

class FormularioVacante extends StatefulWidget {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  final Usuario usuario;
  /// null = vacante nueva.
  final Vacante? vacante;
  const FormularioVacante({super.key, required this.sesion, required this.repositorio, required this.usuario,
    this.vacante});
  @override
  State<FormularioVacante> createState() => _FormularioVacanteState();
}

class _FormularioVacanteState extends State<FormularioVacante> {
  final _formulario = GlobalKey<FormState>();
  late final _titulo = TextEditingController(text: widget.vacante?.titulo);
  late final _descripcion = TextEditingController(text: widget.vacante?.descripcion);
  late final _contacto = TextEditingController(text: widget.vacante?.contacto);
  late final _plazas = TextEditingController(text: widget.vacante?.plazas?.toString());
  late int? _categoria = widget.vacante?.categoria.id;
  late int? _municipio = widget.vacante?.municipio.id ?? widget.usuario.municipio?.id;
  late int? _centro = widget.vacante?.centro?.id;
  late String? _fechaLimite = widget.vacante?.fechaLimite;
  bool _guardando = false;

  bool get _ayuntamiento => widget.usuario.rol == Rol.adminAyuntamiento;

  /// Catálogos y los centros que puede elegir (los que gestiona el usuario).
  late final Future<(Catalogos, List<Referencia>)> _listas = () async {
    final catalogos = await widget.repositorio.obtenerCatalogos();
    final centros = await widget.repositorio.obtenerCentros();
    return (catalogos, [for (final c in centros) Referencia(c.id, c.nombre)]);
  }();

  @override
  void dispose() {
    for (final c in [_titulo, _descripcion, _contacto, _plazas]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final actual = _fechaLimite == null ? null : DateTime.tryParse(_fechaLimite!);
    final elegida = await showDatePicker(context: context, firstDate: hoy,
      lastDate: DateTime(hoy.year + 2), initialDate: actual != null && actual.isAfter(hoy) ? actual : hoy);
    if (elegida != null) {
      setState(() => _fechaLimite = '${elegida.year.toString().padLeft(4, '0')}-'
        '${elegida.month.toString().padLeft(2, '0')}-${elegida.day.toString().padLeft(2, '0')}');
    }
  }

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) return;
    final datos = DatosVacante(titulo: _titulo.text.trim(), descripcion: textoONull(_descripcion),
      categoria: _categoria!, municipio: _ayuntamiento ? null : _municipio, centro: _centro,
      plazas: int.tryParse(_plazas.text.trim()), contacto: textoONull(_contacto), fechaLimite: _fechaLimite);
    setState(() => _guardando = true);
    final vacante = widget.vacante;
    final ok = await ejecutarAccion(context, widget.sesion, () async {
      if (vacante == null) {
        await widget.repositorio.crearVacante(datos);
      } else {
        await widget.repositorio.modificarVacante(vacante.id, datos);
      }
    }, exito: tr(context, 'guardado'));
    if (!mounted) return;
    setState(() => _guardando = false);
    if (ok) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, widget.vacante == null ? 'nuevaVacante' : 'editarVacante'))),
    body: FutureBuilder<(Catalogos, List<Referencia>)>(future: _listas, builder: (context, snapshot) {
      if (snapshot.hasError) return MensajeError(snapshot.error);
      if (!snapshot.hasData) return const IndicadorCarga();
      final (catalogos, centros) = snapshot.data!;
      return Form(key: _formulario, child: ListView(padding: const EdgeInsets.all(16), children: [
        campoTexto(context, _titulo, tr(context, 'tituloVacante'), obligatorio: true),
        selectorReferencia(context, tr(context, 'puestoTrabajo'), catalogos.categoriasEmpleo, _categoria,
          (v) => _categoria = v, obligatorio: true),
        // El ayuntamiento lo ve pero no lo cambia; para la entidad es opcional si elige un centro.
        selectorReferencia(context, tr(context, 'municipio'), catalogos.municipios, _municipio,
          _ayuntamiento ? null : (v) => _municipio = v),
        selectorReferencia(context, tr(context, 'centroOpcional'), centros, _centro, (v) => _centro = v),
        campoTexto(context, _descripcion, tr(context, 'descripcion'), lineas: 4),
        campoTexto(context, _plazas, tr(context, 'plazas'), teclado: TextInputType.number,
          validar: (t) => t.isNotEmpty && (int.tryParse(t) ?? 0) <= 0 ? tr(context, 'numeroInvalido') : null),
        campoTexto(context, _contacto, tr(context, 'contactoVacante')),
        Padding(padding: const EdgeInsets.only(bottom: 16), child: OutlinedButton.icon(
          onPressed: _elegirFecha, icon: const Icon(Icons.event),
          label: Text(_fechaLimite == null ? tr(context, 'sinFechaLimite')
            : tr(context, 'hasta', {'fecha': _fechaLimite!})))),
        if (_fechaLimite != null) Align(alignment: Alignment.centerLeft, child: TextButton(
          onPressed: () => setState(() => _fechaLimite = null), child: Text(tr(context, 'quitarFecha')))),
        FilledButton.icon(onPressed: _guardando ? null : _guardar, icon: const Icon(Icons.save),
          label: Text(tr(context, 'guardar'))),
      ]));
    }),
  );
}

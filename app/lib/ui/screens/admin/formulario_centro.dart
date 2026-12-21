/// Crear o modificar un centro. El administrador de ayuntamiento no puede cambiar el municipio;
/// el de entidad crea los centros con su entidad como titular.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/catalogos.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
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

class FormularioCentro extends StatefulWidget {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  final Usuario usuario;
  /// null = centro nuevo.
  final Centro? centro;
  const FormularioCentro({super.key, required this.sesion, required this.repositorio, required this.usuario,
    this.centro});
  @override
  State<FormularioCentro> createState() => _FormularioCentroState();
}

class _FormularioCentroState extends State<FormularioCentro> {
  final _formulario = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.centro?.nombre);
  late final _direccion = TextEditingController(text: widget.centro?.direccion);
  late final _codigoPostal = TextEditingController(text: widget.centro?.codigoPostal);
  late final _latitud = TextEditingController(text: widget.centro?.latitud?.toString());
  late final _longitud = TextEditingController(text: widget.centro?.longitud?.toString());
  late int? _tipo = widget.centro?.tipo?.id;
  late int? _municipio = widget.centro?.municipio?.id ?? widget.usuario.municipio?.id;
  late int? _titular = widget.centro?.titular?.id
      ?? (widget.usuario.rol == Rol.adminEntidad ? widget.usuario.entidad?.id : null);
  late int? _gestor = widget.centro?.gestor?.id;
  bool _guardando = false;

  // Catálogos y entidades para los desplegables, en una sola espera.
  late final Future<(Catalogos, List<Referencia>)> _listas = () async {
    final resultados = await Future.wait<Object>([
      widget.repositorio.obtenerCatalogos(), widget.repositorio.obtenerTodasEntidades()]);
    return (resultados[0] as Catalogos, resultados[1] as List<Referencia>);
  }();

  @override
  void dispose() {
    for (final c in [_nombre, _direccion, _codigoPostal, _latitud, _longitud]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validarDecimal(String texto, double minimo, double maximo) {
    if (texto.isEmpty) return null;
    final valor = double.tryParse(texto.replaceAll(',', '.'));
    if (valor == null || valor < minimo || valor > maximo) return tr(context, 'numeroInvalido');
    return null;
  }

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) return;
    final latitud = decimalONull(_latitud);
    final longitud = decimalONull(_longitud);
    if ((latitud == null) != (longitud == null)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr(context, 'puntoIncompleto'))));
      return;
    }
    final datos = DatosCentro(nombre: _nombre.text.trim(), tipo: _tipo, titular: _titular, gestor: _gestor,
      direccion: textoONull(_direccion), municipio: _municipio, codigoPostal: textoONull(_codigoPostal),
      latitud: latitud, longitud: longitud);
    setState(() => _guardando = true);
    final centro = widget.centro;
    final ok = await ejecutarAccion(context, widget.sesion, () async {
      if (centro == null) {
        await widget.repositorio.crearCentro(datos);
      } else {
        await widget.repositorio.modificarCentro(centro.id, datos);
      }
    }, exito: tr(context, 'guardado'));
    if (!mounted) return;
    setState(() => _guardando = false);
    if (ok) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final ayuntamiento = widget.usuario.rol == Rol.adminAyuntamiento;
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, widget.centro == null ? 'nuevoCentro' : 'editarCentro'))),
      body: FutureBuilder<(Catalogos, List<Referencia>)>(future: _listas, builder: (context, snapshot) {
        if (snapshot.hasError) return MensajeError(snapshot.error);
        if (!snapshot.hasData) return const IndicadorCarga();
        final (catalogos, entidades) = snapshot.data!;
        return Form(key: _formulario, child: ListView(padding: const EdgeInsets.all(16), children: [
          campoTexto(context, _nombre, tr(context, 'nombre'), obligatorio: true),
          selectorReferencia(context, tr(context, 'tipoCentro'), catalogos.tiposCentro, _tipo,
            (v) => _tipo = v),
          // El ayuntamiento siempre trabaja en su municipio: el campo se ve pero no se puede cambiar.
          selectorReferencia(context, tr(context, 'municipio'), catalogos.municipios, _municipio,
            ayuntamiento ? null : (v) => _municipio = v),
          campoTexto(context, _direccion, tr(context, 'direccion')),
          campoTexto(context, _codigoPostal, tr(context, 'codigoPostal'), teclado: TextInputType.number),
          selectorReferencia(context, tr(context, 'titular'), entidades, _titular, (v) => _titular = v),
          selectorReferencia(context, tr(context, 'gestor'), entidades, _gestor, (v) => _gestor = v),
          Text(tr(context, 'puntoMapa'), style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: campoTexto(context, _latitud, tr(context, 'latitud'),
              teclado: const TextInputType.numberWithOptions(decimal: true, signed: true),
              validar: (t) => _validarDecimal(t, -90, 90))),
            const SizedBox(width: 12),
            Expanded(child: campoTexto(context, _longitud, tr(context, 'longitud'),
              teclado: const TextInputType.numberWithOptions(decimal: true, signed: true),
              validar: (t) => _validarDecimal(t, -180, 180))),
          ]),
          const SizedBox(height: 8),
          FilledButton.icon(onPressed: _guardando ? null : _guardar, icon: const Icon(Icons.save),
            label: Text(tr(context, 'guardar'))),
        ]));
      }),
    );
  }
}

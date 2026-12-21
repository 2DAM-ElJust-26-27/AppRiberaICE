/// Servicios que presta una entidad y en qué centros. Plataforma: cualquier entidad;
/// administrador de entidad: solo la suya (la API lo comprueba).
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/prestacion_admin.dart';
import 'package:connectant_ribera/domain/entities/referencia.dart';
import 'package:connectant_ribera/domain/entities/rol.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_admin.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/sesion/pantalla_protegida.dart';
import 'package:connectant_ribera/ui/sesion/permisos.dart';
import 'package:connectant_ribera/ui/widgets/admin/acciones_admin.dart';
import 'package:connectant_ribera/ui/widgets/common/indicador_carga.dart';
import 'package:connectant_ribera/ui/widgets/common/mensaje_error.dart';

class AdminPrestaciones extends StatelessWidget {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  final int entidad;
  const AdminPrestaciones({super.key, required this.sesion, required this.repositorio, required this.entidad});

  @override
  Widget build(BuildContext context) => PantallaProtegida(sesion: sesion, roles: rolesPrestaciones,
    construir: (context, usuario) {
      // Un administrador de entidad solo entra en la suya
      if (usuario.rol == Rol.adminEntidad && usuario.entidad?.id != entidad) {
        return Scaffold(appBar: AppBar(), body: Center(child: Text(tr(context, 'sinPermiso'))));
      }
      return _Contenido(sesion: sesion, repositorio: repositorio, entidad: entidad);
    });
}

class _Contenido extends StatefulWidget {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  final int entidad;
  const _Contenido({required this.sesion, required this.repositorio, required this.entidad});
  @override
  State<_Contenido> createState() => _ContenidoState();
}

class _ContenidoState extends State<_Contenido> {
  late Future<List<PrestacionAdmin>> _prestaciones = widget.repositorio.obtenerPrestaciones(widget.entidad);
  // Para elegir: todos los servicios y todos los centros
  late final Future<List<Referencia>> _servicios = widget.repositorio.obtenerServiciosActivos()
      .then((lista) => [for (final s in lista) Referencia(s.id, s.nombre)]);
  late final Future<List<Referencia>> _centros = widget.repositorio.obtenerTodosCentros();

  void _recargar() => setState(() {
      _prestaciones = widget.repositorio.obtenerPrestaciones(widget.entidad);
    });

  /// Elige centros en un diálogo con casillas. Devuelve null si se cancela.
  Future<Set<int>?> _elegirCentros(Set<int> marcados) async {
    final centros = await _centros;
    if (!mounted) return null;
    final seleccion = {...marcados};
    return showDialog<Set<int>>(context: context, builder: (context) => StatefulBuilder(
      builder: (context, actualizar) => AlertDialog(
        title: Text(tr(context, 'dondeSePresta')),
        content: SizedBox(width: 420, child: ListView(shrinkWrap: true, children: [
          for (final c in centros) CheckboxListTile(
            title: Text(c.nombre),
            value: seleccion.contains(c.id),
            onChanged: (v) => actualizar(() {
              if (v == true) {
                seleccion.add(c.id);
              } else {
                seleccion.remove(c.id);
              }
            }),
          ),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(tr(context, 'cancelar'))),
          FilledButton(onPressed: () => Navigator.pop(context, seleccion), child: Text(tr(context, 'guardar'))),
        ],
      )));
  }

  Future<void> _anadir() async {
    final servicios = await _servicios;
    if (!mounted) return;
    final servicio = await showDialog<Referencia>(context: context, builder: (context) => SimpleDialog(
      title: Text(tr(context, 'queServicio')),
      children: [for (final s in servicios)
        SimpleDialogOption(onPressed: () => Navigator.pop(context, s), child: Text(s.nombre))],
    ));
    if (servicio == null) return;
    final centros = await _elegirCentros({});
    if (centros == null || !mounted) return;
    final ok = await ejecutarAccion(context, widget.sesion,
      () => widget.repositorio.crearPrestacion(widget.entidad, servicio.id, centros.toList()),
      exito: tr(context, 'guardado'));
    if (ok) _recargar();
  }

  Future<void> _cambiarCentros(PrestacionAdmin p) async {
    final centros = await _elegirCentros(p.centros.map((c) => c.id).toSet());
    if (centros == null || !mounted) return;
    final ok = await ejecutarAccion(context, widget.sesion,
      () => widget.repositorio.cambiarCentrosPrestacion(p.id, centros.toList()), exito: tr(context, 'guardado'));
    if (ok) _recargar();
  }

  Future<void> _borrar(PrestacionAdmin p) async {
    if (!await confirmarBorrado(context, p.servicio.nombre) || !mounted) return;
    final ok = await ejecutarAccion(context, widget.sesion, () => widget.repositorio.borrarPrestacion(p.id),
      exito: tr(context, 'borrado'));
    if (ok) _recargar();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, 'serviciosPrestados'))),
    floatingActionButton: FloatingActionButton.extended(onPressed: _anadir, icon: const Icon(Icons.add),
      label: Text(tr(context, 'anadirServicio'))),
    body: FutureBuilder<List<PrestacionAdmin>>(future: _prestaciones, builder: (context, snapshot) {
      if (snapshot.hasError) return MensajeError(snapshot.error);
      if (!snapshot.hasData) return const IndicadorCarga();
      final lista = snapshot.data!;
      if (lista.isEmpty) return Center(child: Text(tr(context, 'listaVacia')));
      return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 96), children: [
        for (final p in lista) Card(child: ListTile(
          leading: const Icon(Icons.volunteer_activism),
          title: Text(p.servicio.nombre),
          subtitle: Text(p.centros.isEmpty ? tr(context, 'sinCentros') : p.centros.map((c) => c.nombre).join(' · ')),
          onTap: () => _cambiarCentros(p),
          trailing: IconButton(tooltip: tr(context, 'borrar'), icon: const Icon(Icons.delete_outline),
            onPressed: () => _borrar(p)),
        )),
      ]);
    }),
  );
}

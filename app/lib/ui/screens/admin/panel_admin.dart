/// Panel de administración: las opciones dependen del rol.
///   Plataforma: centros, entidades, servicios y usuarios.
///   Ayuntamiento: los centros y las vacantes de su municipio.
///   Entidad: su entidad, sus centros, los servicios que presta y sus vacantes.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/rol.dart';
import 'package:connectant_ribera/domain/entities/usuario.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/sesion/pantalla_protegida.dart';
import 'package:connectant_ribera/ui/sesion/permisos.dart';

class PanelAdmin extends StatelessWidget {
  final GestorSesion sesion;
  final void Function(BuildContext) abrirCentros;
  final void Function(BuildContext) abrirEntidades;
  final void Function(BuildContext) abrirServicios;
  final void Function(BuildContext) abrirUsuarios;
  final void Function(BuildContext, int entidad) abrirPrestaciones;
  final void Function(BuildContext) abrirMiEntidad;
  final void Function(BuildContext) abrirVacantes;
  const PanelAdmin({super.key, required this.sesion, required this.abrirCentros, required this.abrirEntidades,
    required this.abrirServicios, required this.abrirUsuarios, required this.abrirPrestaciones,
    required this.abrirMiEntidad, required this.abrirVacantes});

  @override
  Widget build(BuildContext context) => PantallaProtegida(sesion: sesion, roles: rolesPanel,
    construir: (context, usuario) => Scaffold(
      appBar: AppBar(title: Text(tr(context, 'panelAdmin'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(_ambito(context, usuario), style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 12),
        for (final opcion in _opciones(context, usuario)) Card(child: ListTile(
          leading: Icon(opcion.icono, size: 30),
          title: Text(opcion.titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(opcion.detalle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => opcion.abrir(context),
        )),
      ]),
    ));

  String _ambito(BuildContext context, Usuario u) => switch (u.rol) {
    Rol.adminAyuntamiento => tr(context, 'ambitoMunicipio', {'nombre': u.municipio?.nombre ?? ''}),
    Rol.adminEntidad => tr(context, 'ambitoEntidad', {'nombre': u.entidad?.nombre ?? ''}),
    _ => tr(context, 'ambitoPlataforma'),
  };

  List<_Opcion> _opciones(BuildContext context, Usuario u) {
    final centros = _Opcion(Icons.location_city, tr(context, 'centros'), tr(context, 'opcionCentros'), abrirCentros);
    final vacantes = _Opcion(Icons.work_outline, tr(context, 'vacantes'), tr(context, 'opcionVacantes'), abrirVacantes);
    switch (u.rol) {
      case Rol.adminPlataforma:
        return [
          centros,
          _Opcion(Icons.apartment, tr(context, 'entidades'), tr(context, 'opcionEntidades'), abrirEntidades),
          _Opcion(Icons.volunteer_activism, tr(context, 'servicios'), tr(context, 'opcionServicios'), abrirServicios),
          vacantes,
          _Opcion(Icons.manage_accounts, tr(context, 'usuarios'), tr(context, 'opcionUsuarios'), abrirUsuarios),
        ];
      case Rol.adminAyuntamiento:
        return [centros, vacantes];
      case Rol.adminEntidad:
        final entidad = u.entidad!.id;
        return [
          _Opcion(Icons.apartment, tr(context, 'miEntidad'), tr(context, 'opcionMiEntidad'), abrirMiEntidad),
          centros,
          _Opcion(Icons.volunteer_activism, tr(context, 'serviciosPrestados'), tr(context, 'opcionPrestaciones'),
            (context) => abrirPrestaciones(context, entidad)),
          vacantes,
        ];
      case Rol.buscadorOcupacion:
        return const [];
    }
  }
}

class _Opcion {
  final IconData icono;
  final String titulo;
  final String detalle;
  final void Function(BuildContext) abrir;
  const _Opcion(this.icono, this.titulo, this.detalle, this.abrir);
}

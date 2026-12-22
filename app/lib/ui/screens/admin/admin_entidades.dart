/// Entidades. Plataforma: todas (crear, editar, borrar). Entidad: solo la suya (editar).
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/entidad.dart';
import 'package:connectant_ribera/domain/entities/rol.dart';
import 'package:connectant_ribera/domain/entities/usuario.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_admin.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/navigation/abrir_pantalla.dart';
import 'package:connectant_ribera/ui/screens/admin/formulario_entidad.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/sesion/pantalla_protegida.dart';
import 'package:connectant_ribera/ui/sesion/permisos.dart';
import 'package:connectant_ribera/ui/widgets/admin/acciones_admin.dart';
import 'package:connectant_ribera/ui/widgets/admin/lista_admin.dart';

class AdminEntidades extends StatelessWidget {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  /// Abre los servicios que presta una entidad.
  final void Function(BuildContext, int entidad) abrirPrestaciones;
  const AdminEntidades({super.key, required this.sesion, required this.repositorio, required this.abrirPrestaciones});

  @override
  Widget build(BuildContext context) => PantallaProtegida(sesion: sesion, roles: rolesEntidades,
    construir: (context, usuario) => _Contenido(sesion: sesion, repositorio: repositorio, usuario: usuario,
      abrirPrestaciones: abrirPrestaciones));
}

class _Contenido extends StatefulWidget {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  final Usuario usuario;
  final void Function(BuildContext, int entidad) abrirPrestaciones;
  const _Contenido({required this.sesion, required this.repositorio, required this.usuario,
    required this.abrirPrestaciones});
  @override
  State<_Contenido> createState() => _ContenidoState();
}

class _ContenidoState extends State<_Contenido> {
  late Future<List<Entidad>> _entidades = widget.repositorio.obtenerEntidades();
  bool get _plataforma => widget.usuario.rol == Rol.adminPlataforma;

  Future<void> _recargar() async {
    setState(() {
      _entidades = widget.repositorio.obtenerEntidades();
    });
    await _entidades.catchError((Object _) => <Entidad>[]);
  }

  Future<void> _abrirFormulario(Entidad? entidad) async {
    final guardado = await Navigator.push<bool>(context, RutaPantalla(builder: (context) => FormularioEntidad(
      sesion: widget.sesion, repositorio: widget.repositorio, entidad: entidad,
      abrirPrestaciones: entidad == null ? null : () => widget.abrirPrestaciones(context, entidad.id))));
    if (guardado == true) _recargar();
  }

  Future<void> _borrar(Entidad entidad) async {
    if (!await confirmarBorrado(context, entidad.nombre) || !mounted) return;
    final ok = await ejecutarAccion(context, widget.sesion, () => widget.repositorio.borrarEntidad(entidad.id),
      exito: tr(context, 'borrado'));
    if (ok) _recargar();
  }

  Future<void> _activar(Entidad entidad, bool activo) async {
    final ok = await ejecutarAccion(context, widget.sesion, () => widget.repositorio.activarEntidad(entidad.id, activo));
    if (ok) _recargar();
  }

  @override
  Widget build(BuildContext context) => ListaAdmin<Entidad>(
    titulo: tr(context, _plataforma ? 'entidades' : 'miEntidad'),
    elementos: _entidades,
    icono: Icons.apartment,
    nombre: (e) => e.nombre,
    detalle: (e) => [if (e.municipio != null) e.municipio!.nombre, if (e.sector != null) e.sector!].join(' · '),
    alCrear: _plataforma ? () => _abrirFormulario(null) : null,
    alAbrir: _abrirFormulario,
    alBorrar: _plataforma ? _borrar : null,
    alRecargar: _recargar,
    activo: (e) => e.activo,
    alCambiarActivo: _activar,
  );
}

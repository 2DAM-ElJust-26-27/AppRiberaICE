/// Catálogo de servicios. Solo el administrador de la plataforma.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_admin.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/navigation/abrir_pantalla.dart';
import 'package:connectant_ribera/ui/screens/admin/formulario_servicio.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/sesion/pantalla_protegida.dart';
import 'package:connectant_ribera/ui/sesion/permisos.dart';
import 'package:connectant_ribera/ui/widgets/admin/acciones_admin.dart';
import 'package:connectant_ribera/ui/widgets/admin/lista_admin.dart';

class AdminServicios extends StatelessWidget {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  const AdminServicios({super.key, required this.sesion, required this.repositorio});

  @override
  Widget build(BuildContext context) => PantallaProtegida(sesion: sesion, roles: rolesServicios,
    construir: (context, usuario) => _Contenido(sesion: sesion, repositorio: repositorio));
}

class _Contenido extends StatefulWidget {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  const _Contenido({required this.sesion, required this.repositorio});
  @override
  State<_Contenido> createState() => _ContenidoState();
}

class _ContenidoState extends State<_Contenido> {
  late Future<List<Servicio>> _servicios = widget.repositorio.obtenerServicios();

  Future<void> _recargar() async {
    setState(() {
      _servicios = widget.repositorio.obtenerServicios();
    });
    await _servicios.catchError((Object _) => <Servicio>[]);
  }

  Future<void> _abrirFormulario(Servicio? servicio) async {
    final guardado = await Navigator.push<bool>(context, RutaPantalla(builder: (context) =>
      FormularioServicio(sesion: widget.sesion, repositorio: widget.repositorio, id: servicio?.id)));
    if (guardado == true) _recargar();
  }

  Future<void> _borrar(Servicio servicio) async {
    if (!await confirmarBorrado(context, servicio.nombre) || !mounted) return;
    final ok = await ejecutarAccion(context, widget.sesion, () => widget.repositorio.borrarServicio(servicio.id),
      exito: tr(context, 'borrado'));
    if (ok) _recargar();
  }

  Future<void> _activar(Servicio servicio, bool activo) async {
    final ok = await ejecutarAccion(context, widget.sesion,
      () => widget.repositorio.activarServicio(servicio.id, activo));
    if (ok) _recargar();
  }

  @override
  Widget build(BuildContext context) => ListaAdmin<Servicio>(
    titulo: tr(context, 'servicios'),
    elementos: _servicios,
    icono: Icons.volunteer_activism,
    nombre: (s) => s.nombre,
    detalle: (s) => s.colectivos.map((c) => c.nombre).join(' · '),
    alCrear: () => _abrirFormulario(null),
    alAbrir: _abrirFormulario,
    alBorrar: _borrar,
    alRecargar: _recargar,
    activo: (s) => s.activo,
    alCambiarActivo: _activar,
  );
}

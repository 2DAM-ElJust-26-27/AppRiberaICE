/// Vacantes de empleo. Ayuntamiento: las suyas; entidad: las de su entidad; plataforma: todas.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/usuario.dart';
import 'package:connectant_ribera/domain/entities/vacante.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_admin.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/navigation/abrir_pantalla.dart';
import 'package:connectant_ribera/ui/screens/admin/formulario_vacante.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/sesion/pantalla_protegida.dart';
import 'package:connectant_ribera/ui/sesion/permisos.dart';
import 'package:connectant_ribera/ui/widgets/admin/acciones_admin.dart';
import 'package:connectant_ribera/ui/widgets/admin/lista_admin.dart';

class AdminVacantes extends StatelessWidget {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  const AdminVacantes({super.key, required this.sesion, required this.repositorio});

  @override
  Widget build(BuildContext context) => PantallaProtegida(sesion: sesion, roles: rolesVacantes,
    construir: (context, usuario) => _Contenido(sesion: sesion, repositorio: repositorio, usuario: usuario));
}

class _Contenido extends StatefulWidget {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  final Usuario usuario;
  const _Contenido({required this.sesion, required this.repositorio, required this.usuario});
  @override
  State<_Contenido> createState() => _ContenidoState();
}

class _ContenidoState extends State<_Contenido> {
  late Future<List<Vacante>> _vacantes = widget.repositorio.obtenerVacantesAdmin();

  Future<void> _recargar() async {
    setState(() {
      _vacantes = widget.repositorio.obtenerVacantesAdmin();
    });
    await _vacantes.catchError((Object _) => <Vacante>[]);
  }

  Future<void> _abrirFormulario(Vacante? vacante) async {
    final guardado = await Navigator.push<bool>(context, RutaPantalla(builder: (context) => FormularioVacante(
      sesion: widget.sesion, repositorio: widget.repositorio, usuario: widget.usuario, vacante: vacante)));
    if (guardado == true) _recargar();
  }

  Future<void> _activar(Vacante vacante, bool activo) async {
    final ok = await ejecutarAccion(context, widget.sesion, () => widget.repositorio.activarVacante(vacante.id, activo));
    if (ok) _recargar();
  }

  Future<void> _borrar(Vacante vacante) async {
    if (!await confirmarBorrado(context, vacante.titulo) || !mounted) return;
    final ok = await ejecutarAccion(context, widget.sesion, () => widget.repositorio.borrarVacante(vacante.id),
      exito: tr(context, 'borrado'));
    if (ok) _recargar();
  }

  @override
  Widget build(BuildContext context) => ListaAdmin<Vacante>(
    titulo: tr(context, 'vacantes'),
    elementos: _vacantes,
    icono: Icons.work_outline,
    nombre: (v) => v.titulo,
    detalle: (v) => [v.categoria.nombre, v.municipio.nombre,
      if (v.fechaLimite != null) tr(context, 'hasta', {'fecha': v.fechaLimite!})].join(' · '),
    alCrear: () => _abrirFormulario(null),
    alAbrir: _abrirFormulario,
    alBorrar: _borrar,
    alRecargar: _recargar,
    activo: (v) => v.activo,
    alCambiarActivo: _activar,
  );
}

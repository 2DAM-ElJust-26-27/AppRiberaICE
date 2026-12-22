/// Usuarios y roles. Solo el administrador de la plataforma.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/usuario.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_admin.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/navigation/abrir_pantalla.dart';
import 'package:connectant_ribera/ui/screens/admin/formulario_usuario.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/sesion/pantalla_protegida.dart';
import 'package:connectant_ribera/ui/sesion/permisos.dart';
import 'package:connectant_ribera/ui/widgets/admin/acciones_admin.dart';
import 'package:connectant_ribera/ui/widgets/admin/lista_admin.dart';

class AdminUsuarios extends StatelessWidget {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  const AdminUsuarios({super.key, required this.sesion, required this.repositorio});

  @override
  Widget build(BuildContext context) => PantallaProtegida(sesion: sesion, roles: rolesUsuarios,
    construir: (context, usuario) => _Contenido(sesion: sesion, repositorio: repositorio, yo: usuario));
}

class _Contenido extends StatefulWidget {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  final Usuario yo;
  const _Contenido({required this.sesion, required this.repositorio, required this.yo});
  @override
  State<_Contenido> createState() => _ContenidoState();
}

class _ContenidoState extends State<_Contenido> {
  late Future<List<Usuario>> _usuarios = widget.repositorio.obtenerUsuarios();

  Future<void> _recargar() async {
    setState(() {
      _usuarios = widget.repositorio.obtenerUsuarios();
    });
    await _usuarios.catchError((Object _) => <Usuario>[]);
  }

  Future<void> _abrirFormulario(Usuario? usuario) async {
    final guardado = await Navigator.push<bool>(context, RutaPantalla(builder: (context) => FormularioUsuario(
      sesion: widget.sesion, repositorio: widget.repositorio, usuario: usuario,
      esYo: usuario != null && usuario.id == widget.yo.id)));
    if (guardado == true) _recargar();
  }

  Future<void> _borrar(Usuario usuario) async {
    if (usuario.id == widget.yo.id) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr(context, 'noBorrarseASiMismo'))));
      return;
    }
    if (!await confirmarBorrado(context, usuario.nombre) || !mounted) return;
    final ok = await ejecutarAccion(context, widget.sesion, () => widget.repositorio.borrarUsuario(usuario.id),
      exito: tr(context, 'borrado'));
    if (ok) _recargar();
  }

  String _detalle(BuildContext context, Usuario u) => [
    u.correo,
    tr(context, 'rol_${u.rol.codigo}'),
    if (u.municipio != null) u.municipio!.nombre,
    if (u.entidad != null) u.entidad!.nombre,
    if (!u.activo) tr(context, 'desactivado'),
  ].join(' · ');

  @override
  Widget build(BuildContext context) => ListaAdmin<Usuario>(
    titulo: tr(context, 'usuarios'),
    elementos: _usuarios,
    icono: Icons.person_outline,
    nombre: (u) => u.nombre,
    detalle: (u) => _detalle(context, u),
    alCrear: () => _abrirFormulario(null),
    alAbrir: _abrirFormulario,
    alBorrar: _borrar,
    alRecargar: _recargar,
  );
}

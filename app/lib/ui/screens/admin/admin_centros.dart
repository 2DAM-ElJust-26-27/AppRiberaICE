/// Centros que puede gestionar el usuario (la API solo devuelve los de su ámbito).
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/centro.dart';
import 'package:connectant_ribera/domain/entities/rol.dart';
import 'package:connectant_ribera/domain/entities/usuario.dart';
import 'package:connectant_ribera/domain/repositories/repositorio_admin.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/navigation/abrir_pantalla.dart';
import 'package:connectant_ribera/ui/screens/admin/formulario_centro.dart';
import 'package:connectant_ribera/ui/sesion/gestor_sesion.dart';
import 'package:connectant_ribera/ui/sesion/pantalla_protegida.dart';
import 'package:connectant_ribera/ui/sesion/permisos.dart';
import 'package:connectant_ribera/ui/widgets/admin/acciones_admin.dart';
import 'package:connectant_ribera/ui/widgets/admin/lista_admin.dart';

class AdminCentros extends StatelessWidget {
  final GestorSesion sesion;
  final RepositorioAdmin repositorio;
  const AdminCentros({super.key, required this.sesion, required this.repositorio});

  @override
  Widget build(BuildContext context) => PantallaProtegida(sesion: sesion, roles: rolesCentros,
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
  late Future<List<Centro>> _centros = widget.repositorio.obtenerCentros();

  Future<void> _recargar() async {
    setState(() {
      _centros = widget.repositorio.obtenerCentros();
    });
    await _centros.catchError((Object _) => <Centro>[]);
  }

  Future<void> _abrirFormulario(Centro? centro) async {
    final guardado = await Navigator.push<bool>(context, RutaPantalla(builder: (context) => FormularioCentro(
      sesion: widget.sesion, repositorio: widget.repositorio, usuario: widget.usuario, centro: centro)));
    if (guardado == true) _recargar();
  }

  Future<void> _borrar(Centro centro) async {
    if (!await confirmarBorrado(context, centro.nombre, aviso: tr(context, 'borrarCentroAviso')) || !mounted) return;
    final ok = await ejecutarAccion(context, widget.sesion, () => widget.repositorio.borrarCentro(centro.id),
      exito: tr(context, 'borrado'));
    if (ok) _recargar();
  }

  Future<void> _activar(Centro centro, bool activo) async {
    final ok = await ejecutarAccion(context, widget.sesion, () => widget.repositorio.activarCentro(centro.id, activo));
    if (ok) _recargar();
  }

  /// Una entidad que solo gestiona el centro no lo puede borrar (es del titular).
  bool _puedeBorrar(Centro c) => widget.usuario.rol != Rol.adminEntidad
      || c.titular?.id == widget.usuario.entidad?.id;

  @override
  Widget build(BuildContext context) => ListaAdmin<Centro>(
    titulo: tr(context, 'centros'),
    elementos: _centros,
    icono: Icons.location_city,
    nombre: (c) => c.nombre,
    detalle: (c) => [if (c.municipio != null) c.municipio!.nombre, if (c.tipo != null) c.tipo!.nombre].join(' · '),
    alCrear: () => _abrirFormulario(null),
    alAbrir: _abrirFormulario,
    alBorrar: (c) => _puedeBorrar(c) ? _borrar(c) : ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(tr(context, 'soloTitularBorra')))),
    alRecargar: _recargar,
    activo: (c) => c.activo,
    alCambiarActivo: _activar,
  );
}

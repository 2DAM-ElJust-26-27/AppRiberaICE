/// Representa los datos de la ficha de servicio; delega la navegación.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/servicio.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/acciones_ficha.dart';
import 'package:connectant_ribera/ui/widgets/common/dato.dart';
import 'package:connectant_ribera/ui/widgets/common/enlace.dart';
import 'package:connectant_ribera/ui/widgets/common/seccion.dart';
import 'package:connectant_ribera/ui/widgets/common/lista_contactos.dart';
import 'package:connectant_ribera/ui/widgets/common/lista_horarios.dart';
import 'package:connectant_ribera/ui/widgets/fichas/cabecera_ficha.dart';

class ContenidoServicio extends StatelessWidget {
  final Servicio servicio;
  final void Function(BuildContext, int) abrirCentro;
  final void Function(BuildContext, int) abrirEntidad;
  const ContenidoServicio({super.key, required this.servicio, required this.abrirCentro, required this.abrirEntidad});

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
      CabeceraFicha(nombre: servicio.nombre),
      if (servicio.descripcion != null) Padding(padding: const EdgeInsets.only(top: 8),
        child: Text(servicio.descripcion!, style: const TextStyle(fontSize: 16))),
      AccionesFicha(contactos: servicio.contactos),
      Seccion(tr(context, 'paraQuien'), [Padding(padding: const EdgeInsets.only(top: 4), child: Wrap(
        spacing: 8, runSpacing: 4, children: [
        for (final colectivo in servicio.colectivos) Chip(label: Text(colectivo.nombre, softWrap: true, maxLines: 3))]))]),
      dato(tr(context, 'viaAcceso'), servicio.viaAcceso),
      dato(tr(context, 'cobertura'), servicio.cobertura),
      dato(tr(context, 'observaciones'), servicio.observaciones),
      const SizedBox(height: 8),
      Seccion(tr(context, 'contactos'), listaContactos(servicio.contactos)),
      Seccion(tr(context, 'horarios'), listaHorarios(servicio.horarios)),
      // Prestación: quién realiza el servicio y dónde, si se conoce el centro.
      Seccion(tr(context, 'prestaciones'), [for (final prestacion in servicio.prestaciones) ...[
        enlace(prestacion.entidad.nombre, () => abrirEntidad(context, prestacion.entidad.id)),
        for (final centro in prestacion.centros) Padding(padding: const EdgeInsets.only(left: 16),
          child: enlace(centro.nombre, () => abrirCentro(context, centro.id))),
      ]]),
  ]);
}

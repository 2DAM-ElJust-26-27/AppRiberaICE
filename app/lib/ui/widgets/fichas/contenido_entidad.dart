/// Representa los datos de la ficha de entidad; delega la navegación.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/entidad.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/acciones_ficha.dart';
import 'package:connectant_ribera/ui/widgets/common/dato.dart';
import 'package:connectant_ribera/ui/widgets/common/enlace.dart';
import 'package:connectant_ribera/ui/widgets/common/seccion.dart';
import 'package:connectant_ribera/ui/widgets/common/lista_contactos.dart';
import 'package:connectant_ribera/ui/widgets/common/lista_horarios.dart';
import 'package:connectant_ribera/ui/widgets/fichas/cabecera_ficha.dart';

class ContenidoEntidad extends StatelessWidget {
  final Entidad entidad;
  final void Function(BuildContext, int) abrirCentro;
  final void Function(BuildContext, int) abrirServicio;
  const ContenidoEntidad({super.key, required this.entidad, required this.abrirCentro, required this.abrirServicio});

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
      CabeceraFicha(nombre: entidad.nombre, etiqueta: entidad.formaJuridica?.nombre,
        direccion: [entidad.direccion, entidad.municipio?.nombre].whereType<String>().join(' · ')),
      dato(tr(context, 'sector'), entidad.sector),
      AccionesFicha(contactos: entidad.contactos),
      Seccion(tr(context, 'contactos'), listaContactos(entidad.contactos)),
      Seccion(tr(context, 'horarios'), listaHorarios(entidad.horarios)),
      Seccion(tr(context, 'serviciosEntidad'), [for (final servicio in entidad.servicios)
        enlace(servicio.nombre, () => abrirServicio(context, servicio.id))]),
      Seccion(tr(context, 'centros'), [for (final centro in entidad.centros)
        enlace(centro.nombre, () => abrirCentro(context, centro.id))]),
  ]);
}

/// Representa los datos de la ficha de entidad; delega la navegación.
library;

import 'package:flutter/material.dart';
import 'package:connectant_ribera/domain/entities/entidad.dart';
import 'package:connectant_ribera/ui/l10n/textos.dart';
import 'package:connectant_ribera/ui/widgets/common/dato.dart';
import 'package:connectant_ribera/ui/widgets/common/enlace.dart';
import 'package:connectant_ribera/ui/widgets/common/seccion.dart';
import 'package:connectant_ribera/ui/widgets/common/lista_contactos.dart';
import 'package:connectant_ribera/ui/widgets/common/lista_horarios.dart';

class ContenidoEntidad extends StatelessWidget {
  final Entidad entidad;
  final void Function(BuildContext, int) abrirCentro;
  final void Function(BuildContext, int) abrirServicio;
  const ContenidoEntidad({super.key, required this.entidad, required this.abrirCentro, required this.abrirServicio});

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
      Text(entidad.nombre, style: Theme.of(context).textTheme.headlineSmall),
      dato(tr(context, 'formaJuridica'), entidad.formaJuridica?.nombre),
      dato(tr(context, 'sector'), entidad.sector),
      dato(tr(context, 'direccion'), entidad.direccion),
      dato(tr(context, 'municipio'), entidad.municipio?.nombre),
      Seccion(tr(context, 'contactos'), listaContactos(entidad.contactos)),
      Seccion(tr(context, 'horarios'), listaHorarios(entidad.horarios)),
      Seccion(tr(context, 'serviciosEntidad'), [for (final servicio in entidad.servicios)
        enlace(servicio.nombre, () => abrirServicio(context, servicio.id))]),
      Seccion(tr(context, 'centros'), [for (final centro in entidad.centros)
        enlace(centro.nombre, () => abrirCentro(context, centro.id))]),
  ]);
}
